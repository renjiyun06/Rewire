Class {
	#name : 'RwSharedFiles',
	#superclass : 'Object',
	#instVars : [
		'lock',
		'vmSession',
		'root',
		'files',
		'uploads'
	],
	#category : 'Rewire-Web',
	#package : 'Rewire-Web'
}

{ #category : 'accessing' }
RwSharedFiles class >> current [
    "Only serialize the singleton swap with the relay. Disk I/O has its own lock."
    ^ Rewire relay sessionCritical: [ | store |
        store := self propertyAt: #current ifAbsent: [ nil ].
        (store isNil or: [ store active not ]) ifTrue: [
            store := self new.
            self propertyAt: #current put: store ].
        store ]
]

{ #category : 'initialization' }
RwSharedFiles >> initialize [
    super initialize.
    lock := Mutex new.
    vmSession := Smalltalk session.
    root := Smalltalk imageDirectory / 'shared-files'.
    uploads := Dictionary new
]

{ #category : 'testing' }
RwSharedFiles >> active [
    ^ vmSession == Smalltalk session
]

{ #category : 'limits' }
RwSharedFiles >> maxFileSize [
    ^ 2 * 1024 * 1024 * 1024
]

{ #category : 'limits' }
RwSharedFiles >> capacity [
    ^ 10 * 1024 * 1024 * 1024
]

{ #category : 'limits' }
RwSharedFiles >> chunkSize [
    ^ 768 * 1024
]

{ #category : 'testing' }
RwSharedFiles >> validId: id [
    ^ id isString and: [ id size = 32 and: [
        id allSatisfy: [ :c | '0123456789abcdef' includes: c ] ] ]
]

{ #category : 'testing' }
RwSharedFiles >> validName: name [
    "Display metadata only. Never use names from clients as filesystem paths."
    ^ name isString and: [ (name size between: 1 and: 255) and: [
        name trimBoth notEmpty and: [ (#('.' '..') includes: name) not and: [
        name noneSatisfy: [ :c | | n |
            n := c asInteger.
            ('/\' includes: c) or: [ n < 32 or: [ (n between: 127 and: 159) or: [
                (n between: 8232 and: 8238) or: [ n between: 8294 and: 8297 ] ] ] ] ] ] ] ] ]
]

{ #category : 'storage' }
RwSharedFiles >> loadIndex [
    "A completed directory is authoritative across restarts. Pending uploads are
    local to a VM session. Never expose a part or restore an in-image index."
    | restored |
    files ifNotNil: [ ^ self ].
    root ensureCreateDirectory.
    root isSymlink ifTrue: [ self error: 'Invalid shared-files directory' ].
    restored := Dictionary new.
    root directories do: [ :dir | | id |
        id := dir basename.
        dir isSymlink ifFalse: [
            ((id endsWith: '.part') and: [ self validId: (id allButLast: 5) ])
                ifTrue: [ self removeDirectory: dir ].
            (self validId: id) ifTrue: [ | meta blob entry |
                meta := dir / 'metadata.json'.
                blob := dir / 'data'.
                (meta isFile and: [ meta isSymlink not and: [ meta size < 8192 and: [
                    blob isFile and: [ blob isSymlink not ] ] ] ]) ifTrue: [
                    entry := [ STONJSON fromString: meta contents ] on: Error do: [ :e | nil ].
                    (entry isDictionary and: [ (entry at: 'id' ifAbsent: [nil]) = id and: [
                        (self validName: (entry at: 'name' ifAbsent: [nil])) and: [
                        (entry at: 'size' ifAbsent: [nil]) = blob size and: [
                        (entry at: 'created' ifAbsent: [nil]) isInteger ] ] ] ])
                        ifTrue: [ restored at: id put: entry ] ] ] ] ].
    files := restored
]

{ #category : 'storage' }
RwSharedFiles >> removeDirectory: dir [
    "Remove only files managed by this service."
    (dir / 'data') ensureDelete.
    (dir / 'metadata.json') ensureDelete.
    dir ensureDelete
]

{ #category : 'storage' }
RwSharedFiles >> discard: id [
    (uploads includesKey: id) ifFalse: [ ^ self ].
    self removeDirectory: root / (id, '.part').
    uploads removeKey: id
]

{ #category : 'storage' }
RwSharedFiles >> expire [
    | cutoff |
    cutoff := DateAndTime now asUnixTime - 3600.
    uploads keys do: [ :id |
        ((uploads at: id) at: 'touched') < cutoff ifTrue: [ self discard: id ] ]
]

{ #category : 'storage' }
RwSharedFiles >> used [
    ^ files values inject: 0 into: [ :sum :entry | sum + (entry at: 'size') ]
]

{ #category : 'storage' }
RwSharedFiles >> metadata: id [
    (self validId: id) ifFalse: [ ^ nil ].
    ^ lock critical: [
        self loadIndex.
        (files at: id ifAbsent: [ ^ nil ]) copy ]
]

{ #category : 'storage' }
RwSharedFiles >> pageMatching: query after: cursor [
    "Bound the JSON returned by rewire_eval even for long names. Completed
    entries are immutable. An ID cursor survives deletion of earlier rows."
    | entries remaining page |
    query isString ifFalse: [ self error: '请用文件名中的文字查找。' ].
    (cursor isNil or: [ self validId: cursor ]) ifFalse: [ self error: '共享文件分页编号无效。' ].
    entries := lock critical: [ self loadIndex. files values asArray ].
    query ifNotEmpty: [
        entries := entries select: [ :entry |
            (entry at: 'name') includesSubstring: query caseSensitive: false ] ].
    remaining := cursor
        ifNil: [ entries ]
        ifNotNil: [ entries select: [ :entry | (entry at: 'id') > cursor ] ].
    remaining sort: [ :a :b | (a at: 'id') < (b at: 'id') ].
    page := remaining first: (remaining size min: 32).
    ^ { 'files' -> (page collect: [ :entry |
            { 'id' -> (entry at: 'id'). 'name' -> (entry at: 'name').
              'size' -> (entry at: 'size'). 'created' -> (entry at: 'created') } asDictionary ]).
        'total' -> entries size.
        'next' -> (page size < remaining size ifTrue: [ page last at: 'id' ] ifFalse: [ nil ])
    } asDictionary
]

{ #category : 'requests' }
RwSharedFiles >> begin: data server: server [
    | name size id dir reserved |
    name := data at: 'name' ifAbsent: [nil].
    size := data at: 'size' ifAbsent: [nil].
    ((self validName: name) and: [ size isInteger and: [ size >= 0 ] ])
        ifFalse: [ ^ server reply: nil status: 400 ].
    size > self maxFileSize ifTrue: [ ^ server reply: nil status: 413 ].
    reserved := uploads values inject: self used into: [ :sum :entry | sum + (entry at: 'size') ].
    (reserved + size > self capacity or: [ files size + uploads size >= 2000 ])
        ifTrue: [ ^ server reply: nil status: 507 ].
    id := (RwWebSodium uniqueInstance token first: 32) asLowercase.
    dir := root / (id, '.part').
    (dir exists or: [ (root / id) exists ]) ifTrue: [ ^ server reply: nil status: 409 ].
    dir createDirectory.
    (dir / 'data') binaryWriteStreamDo: [ :out | out flush ].
    uploads at: id put: { 'id' -> id. 'name' -> name. 'size' -> size.
        'touched' -> DateAndTime now asUnixTime } asDictionary.
    ^ server reply: { 'id' -> id. 'chunk' -> self chunkSize } asDictionary status: 200
]

{ #category : 'requests' }
RwSharedFiles >> append: bytes id: id offset: offset server: server [
    | entry path next |
    entry := uploads at: id ifAbsent: [ ^ server reply: nil status: 404 ].
    (entry at: 'touched') < (DateAndTime now asUnixTime - 3600) ifTrue: [
        self discard: id. ^ server reply: nil status: 404 ].
    path := root / (id, '.part') / 'data'.
    next := offset + bytes size.
    next > (entry at: 'size') ifTrue: [ ^ server reply: nil status: 413 ].
    "Accept one identical retransmission after a lost response, never a gap or overwrite."
    path size = offset
        ifTrue: [ path binaryWriteStreamDo: [ :out | out setToEnd; nextPutAll: bytes ] ]
        ifFalse: [ (path size = next and: [
            path binaryReadStreamDo: [ :in | in position: offset. (in next: bytes size) = bytes ] ])
                ifFalse: [ ^ server reply: nil status: 409 ] ].
    path size = next ifFalse: [ ^ server reply: nil status: 507 ].
    entry at: 'touched' put: DateAndTime now asUnixTime.
    ^ server reply: { 'offset' -> next } asDictionary status: 200
]

{ #category : 'requests' }
RwSharedFiles >> finish: id server: server [
    | entry dir bytes meta |
    files at: id ifPresent: [ :ready | ^ server reply: ready status: 200 ].
    entry := (uploads at: id ifAbsent: [ ^ server reply: nil status: 404 ]) copy.
    dir := root / (id, '.part').
    (dir / 'data') size = (entry at: 'size') ifFalse: [ ^ server reply: nil status: 409 ].
    entry removeKey: 'touched'; at: 'created' put: DateAndTime now asUnixTime.
    meta := dir / 'metadata.json'.
    bytes := (STONJSON toString: entry) utf8Encoded.
    meta ensureDelete.
    meta binaryWriteStreamDo: [ :out | out nextPutAll: bytes ].
    meta size = bytes size ifFalse: [ ^ server reply: nil status: 507 ].
    dir renameTo: id.
    uploads removeKey: id.
    files at: id put: entry.
    ^ server reply: entry status: 200
]

{ #category : 'requests' }
RwSharedFiles >> command: data server: server [
    | op id |
    op := data at: 'op' ifAbsent: [nil].
    self expire.
    op = 'list' ifTrue: [
        ^ server reply: { 'files' -> files values asArray. 'used' -> self used.
            'capacity' -> self capacity. 'maxFile' -> self maxFileSize } asDictionary status: 200 ].
    op = 'begin' ifTrue: [ ^ self begin: data server: server ].
    id := data at: 'id' ifAbsent: [nil].
    (self validId: id) ifFalse: [ ^ server reply: nil status: 400 ].
    op = 'finish' ifTrue: [ ^ self finish: id server: server ].
    op = 'cancel' ifTrue: [ self discard: id. ^ server reply: nil status: 204 ].
    op = 'delete' ifTrue: [
        (files includesKey: id) ifFalse: [ ^ server reply: nil status: 404 ].
        (root / id) renameTo: (id, '.part').
        files removeKey: id.
        self removeDirectory: root / (id, '.part').
        ^ server reply: nil status: 204 ].
    ^ server reply: nil status: 400
]

{ #category : 'requests' }
RwSharedFiles >> handle: request server: server [
    | data id position bytes |
    (request hasEntity and: [ request contentType notNil ])
        ifFalse: [ ^ server reply: nil status: 400 ].
    (request contentType matches: ZnMimeType applicationOctetStream) ifTrue: [
        id := request headers at: 'X-Rewire-File' ifAbsent: [nil].
        position := request headers at: 'X-Rewire-Offset' ifAbsent: [nil].
        bytes := request contents.
        ((self validId: id) and: [ position isString and: [ (position size between: 1 and: 10) and: [
            (position allSatisfy: [ :c | '0123456789' includes: c ]) and: [
            (bytes isKindOf: ByteArray) and: [ bytes size between: 1 and: self chunkSize ] ] ] ] ])
                ifFalse: [ ^ server reply: nil status: 400 ].
        ^ lock critical: [ self loadIndex. self append: bytes id: id offset: position asInteger server: server ] ].
    ((request contentType matches: ZnMimeType applicationJson) and: [ request contents size <= 4096 ])
        ifFalse: [ ^ server reply: nil status: 400 ].
    data := [ STONJSON fromString: request contents ] on: Error do: [ :e | nil ].
    data isDictionary ifFalse: [ ^ server reply: nil status: 400 ].
    ^ lock critical: [ self loadIndex. self command: data server: server ]
]

{ #category : 'requests' }
RwSharedFiles >> download: id server: server [
    "Open under lock so a simultaneous delete cannot substitute another file.
    Zinc streams outside the lock. No binary payload travels through chat or JSON."
    | response entity |
    (self validId: id) ifFalse: [ ^ server reply: nil status: 404 ].
    ^ lock critical: [ | entry path |
        self loadIndex.
        entry := files at: id ifAbsent: [ ^ server reply: nil status: 404 ].
        path := root / id / 'data'.
        (path isFile and: [ path isSymlink not and: [ path size = (entry at: 'size') ] ])
            ifFalse: [ ^ server reply: nil status: 404 ].
        response := ZnResponse statusCode: 200.
        response headers
            at: 'Cache-Control' put: 'no-store';
            at: 'X-Content-Type-Options' put: 'nosniff';
            at: 'Cross-Origin-Resource-Policy' put: 'same-origin';
            at: 'Content-Security-Policy' put: 'sandbox';
            at: 'Content-Disposition' put: 'attachment; filename="download"; filename*=UTF-8''''', (entry at: 'name') urlEncoded.
        entity := path size = 0
            ifTrue: [ ZnEntity bytes: #[] ]
            ifFalse: [ (RwSharedFileEntity type: ZnMimeType applicationOctetStream length: path size)
                stream: path binaryReadStream; yourself ].
        response entity: entity.
        response ]
]

{ #category : 'accessing' }
RwSharedFiles class >> caPEM [
    "The public LAN trust anchor used by this deployment."
    ^ (Smalltalk imageDirectory parent / 'server' / 'nginx' / 'public' / 'rewire-ca.pem') contents
]
