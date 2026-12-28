Class {
	#name : 'RwWebChats',
	#superclass : 'Object',
	#instVars : [
		'lock',
		'directory',
		'threads',
		'receipts',
		'versions',
		'sequence',
		'vmSession',
		'assets'
	],
	#category : 'Rewire-Web',
	#package : 'Rewire-Web'
}

{ #category : 'initialization' }
RwWebChats class >> installFrom: root [
    | service |
    service := RwWebAccess propertyAt: #chats ifAbsent: [nil].
    (service notNil and: [service active])
        ifTrue: [ service loadInterfaceFrom: root ]
        ifFalse: [ RwWebAccess propertyAt: #chats put: (self new loadFrom: root) ]
]

{ #category : 'testing' }
RwWebChats >> active [
    ^ vmSession == Smalltalk session
]

{ #category : 'initialization' }
RwWebChats >> initialize [
    super initialize.
    vmSession := Smalltalk session.
    lock := Mutex new.
    threads := Dictionary new.
    receipts := Dictionary new.
    versions := Dictionary new.
    sequence := 0
]

{ #category : 'initialization' }
RwWebChats >> loadFrom: root [
    "Messages are independent of worker registration and of image snapshots.
    Only the server writes this directory under the private Web account folder."
    directory := root / 'workbench' / 'web' / 'chats'.
    self loadInterfaceFrom: root.
    directory exists ifTrue: [ | count |
        count := directory files count: [ :f | f extension = 'json' ].
        1 to: count do: [ :i |
            self apply: (STONJSON fromString: (directory / (i asString, '.json')) contents) ] ]
]

{ #category : 'rendering' }
RwWebChats >> loadInterfaceFrom: root [
    | web |
    web := root / 'server'.
    assets := '<style>', (web / 'web-direct.css') contents, '</style>',
        (web / 'web-direct.html') contents,
        '<script>', (web / 'web-direct.js') contents, '</script>'
]

{ #category : 'rendering' }
RwWebChats >> assets [
    ^ assets
]

{ #category : 'storage' }
RwWebChats >> record: event [
    "Serialize under the chat lock, never under the relay or account lock.
    Do not acknowledge or apply a change until its complete file is in place."
    | name pending bytes |
    directory ensureCreateDirectory.
    name := (sequence + 1) asString, '.json'.
    (directory / name) exists ifTrue: [ self error: 'Chat journal has changed' ].
    pending := directory / (UUID new asString, '.tmp').
    bytes := (STONJSON toString: event) utf8Encoded.
    [ pending binaryWriteStreamDo: [ :out | out nextPutAll: bytes ].
      pending size = bytes size ifFalse: [ self error: 'Incomplete chat entry' ].
      pending renameTo: name ]
        on: Error do: [ :error |
            pending basename = name ifFalse: [ pending ensureDelete ].
            error pass ].
    self apply: event
]

{ #category : 'storage' }
RwWebChats >> apply: event [
    | id name op thread messages seen |
    sequence := sequence + 1.
    id := event at: 'id'.
    name := event at: 'author'.
    op := event at: 'op'.
    op = 'create' ifTrue: [
        threads at: id put: {
            #members -> { name. event at: 'peer' }.
            #subject -> (event at: 'subject').
            #messages -> OrderedCollection new.
            #seen -> Dictionary new } asDictionary ].
    thread := threads at: id.
    messages := thread at: #messages.
    seen := thread at: #seen.
    op = 'read' ifTrue: [
        seen at: name put: (event at: 'through').
        versions at: name put: ((versions at: name ifAbsent: [0]) + 1).
        ^ self ].
    receipts at: {name. event at: 'request'} put: event.
    op = 'send' ifTrue: [
        messages add: event ].
    thread at: #order put: sequence.
    (thread at: #members) do: [ :who |
        versions at: who put: ((versions at: who ifAbsent: [0]) + 1) ]
]

{ #category : 'reading' }
RwWebChats >> inboxFor: name users: users writable: writable data: data [
    | revision rows |
    revision := (versions at: name ifAbsent: [ 0 ]) asString, '-', writable asString.
    (data at: 'revision' ifAbsent: [nil]) = revision ifTrue: [ ^ { 204. nil } ].
    rows := OrderedCollection new.
    threads keysAndValuesDo: [ :id :thread | | pair messages unread through other |
        pair := thread at: #members.
        (pair includes: name) ifTrue: [
            other := pair first = name ifTrue: [ pair second ] ifFalse: [ pair first ].
            messages := thread at: #messages.
            through := (thread at: #seen) at: name ifAbsent: [0].
            unread := 0.
            through + 1 to: messages size do: [ :i |
                ((messages at: i) at: 'author') = name ifFalse: [ unread := unread + 1 ] ].
            rows add: { 'id' -> id. 'peer' -> other. 'subject' -> (thread at: #subject).
                'unread' -> unread. 'count' -> messages size.
                'order' -> (thread at: #order) } asDictionary ] ].
    rows sort: [ :a :b | (a at: 'order') > (b at: 'order') ].
    rows do: [ :row | row removeKey: 'order' ].
    ^ { 200. { 'revision' -> revision. 'threads' -> rows asArray.
        'contacts' -> (users keys asArray sorted reject: [ :each | each = name ]).
        'writable' -> writable } asDictionary }
]

{ #category : 'reading' }
RwWebChats >> history: messages data: data [
    "Return at most 50 messages, in ascending order. Positions are one-based."
    | after before start end rows |
    after := data at: 'after' ifAbsent: [nil].
    before := data at: 'before' ifAbsent: [messages size + 1].
    (before isInteger and: [ before between: 1 and: messages size + 1 ])
        ifFalse: [ ^ {400. nil} ].
    after ifNotNil: [
        (after isInteger and: [ after between: 0 and: before - 1 ])
            ifFalse: [ ^ {400. nil} ] ].
    end := before - 1.
    start := after ifNil: [ 1 max: end - 49 ] ifNotNil: [ after + 1 ].
    end := end min: start + 49.
    rows := (start to: end) collect: [ :i | | message |
        message := messages at: i.
        { 'number' -> i. 'author' -> (message at: 'author').
          'time' -> (message at: 'time'). 'text' -> (message at: 'text') } asDictionary ].
    ^ { 200. { 'messages' -> rows asArray. 'count' -> messages size } asDictionary }
]

{ #category : 'requests' }
RwWebChats >> process: data as: name users: users writable: writable [
    | op id thread messages through nonce event previous peer subject text |
    op := data at: 'op' ifAbsent: [nil].
    op = 'list' ifTrue: [ ^ self inboxFor: name users: users writable: writable data: data ].
    (#('create' 'history' 'read' 'send') includes: op) ifFalse: [ ^ {400. nil} ].
    op = 'create' ifFalse: [
        id := data at: 'id' ifAbsent: [nil].
        id isString ifFalse: [ ^ {400. nil} ].
        thread := threads at: id ifAbsent: [ ^ {404. nil} ].
        ((thread at: #members) includes: name) ifFalse: [ ^ {404. nil} ].
        messages := thread at: #messages.
        op = 'history' ifTrue: [ ^ self history: messages data: data ].
        op = 'read' ifTrue: [
            through := data at: 'through' ifAbsent: [nil].
            (through isInteger and: [ through between: 0 and: messages size ])
                ifFalse: [ ^ {400. nil} ].
            through > ((thread at: #seen) at: name ifAbsent: [0]) ifTrue: [
                self record: { 'op' -> op. 'id' -> id. 'author' -> name. 'through' -> through } asDictionary ].
            ^ {204. nil} ] ].
    writable ifFalse: [ ^ {403. nil} ].
    nonce := data at: 'request' ifAbsent: [nil].
    (nonce isString and: [ nonce size = 36 and: [
        nonce allSatisfy: [ :c | c isAlphaNumeric or: [ c = $- ] ] ] ])
        ifFalse: [ ^ {400. nil} ].
    previous := receipts at: {name. nonce} ifAbsent: [nil].
    event := { 'op' -> op. 'author' -> name. 'request' -> nonce } asDictionary.
    op = 'create' ifTrue: [
        peer := data at: 'peer' ifAbsent: [nil].
        subject := data at: 'subject' ifAbsent: [''].
        (peer isString and: [ name ~= peer and: [ users includesKey: peer ] ])
            ifFalse: [ ^ {400. nil} ].
        (subject isString and: [ subject size <= 64 and: [ subject lines size <= 1 ] ])
            ifFalse: [ ^ {400. nil} ].
        id := previous ifNil: [ UUID new asString ] ifNotNil: [ previous at: 'id' ].
        event at: 'peer' put: peer; at: 'subject' put: subject trimBoth
    ] ifFalse: [
        text := data at: 'text' ifAbsent: [nil].
        (text isString and: [ text size <= 8000 and: [ text trimBoth notEmpty ] ])
            ifFalse: [ ^ {400. nil} ].
        event at: 'text' put: text ].
    event at: 'id' put: id; at: 'time' put: (previous
        ifNil: [ DateAndTime now asUnixTime ] ifNotNil: [ previous at: 'time' ]).
    previous ifNil: [ self record: event ]
        ifNotNil: [ previous = event ifFalse: [ ^ {409. nil} ] ].
    ^ { 200. { 'id' -> id } asDictionary }
]

{ #category : 'requests' }
RwWebChats >> handle: request user: user accounts: users peer: peer server: server [
    "Only reached through the authenticated HTTPS gateway. Bind the sender
    to the cookie. The displayed account is an additional stale-tab check."
    | headers data writable answer |
    user ifNil: [ ^ server reply: nil status: 401 ].
    headers := request headers.
    ((headers at: 'Origin' ifAbsent: [nil]) = ('https://', server class browserAuthority) and: [
        (headers at: 'Sec-Fetch-Site' ifAbsent: ['same-origin']) = 'same-origin' and: [
        request hasEntity and: [ request contentType notNil and: [
        request contentType matches: ZnMimeType applicationJson ] ] ] ])
        ifFalse: [ ^ server reply: nil status: 403 ].
    request contents size > 65536 ifTrue: [ ^ server reply: nil status: 413 ].
    data := [ STONJSON fromString: request contents ] on: Error do: [ :err | nil ].
    data isDictionary ifFalse: [ ^ server reply: nil status: 400 ].
    (data at: 'account' ifAbsent: [nil]) = user name
        ifFalse: [ ^ server reply: nil status: 401 ].
    writable := Rewire relay webChatScope = 'lan' or: [ Rewire relay allowsExecutionFrom: peer ].
    answer := lock critical: [
        self process: data as: user name users: users writable: writable ].
    ^ server reply: answer second status: answer first
]
