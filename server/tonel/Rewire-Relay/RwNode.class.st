Class {
	#name : 'RwNode',
	#superclass : 'Object',
	#instVars : [
		'machine',
		'sessions',
		'guard',
		'displayName',
		'sessionOutline'
	],
	#category : 'Rewire-Relay',
	#package : 'Rewire-Relay'
}

{ #category : 'persistence' }
RwNode >> afterRestart [
    "Rewire restores each session exactly once through its directory."
    guard := Mutex new
]

{ #category : 'node sessions' }
RwNode >> createSession: key named: title icon: choice [
    "Called under the relay lock. Keep the absence check and registration together
    even when a Smalltalk caller requests the same key directly on this node."
    ^ guard critical: [ | session |
        ((sessions includesKey: key) or: [ sessions values anySatisfy: [ :each |
            each name = title or: [ each key = title ] ] ])
            ifTrue: [ ^ nil ].
        session := self session: key.
        (session appearanceName: title icon: choice ifVersion: 0)
            ifNotNil: [ :issue | self error: issue ].
        session ]
]

{ #category : 'session control' }
RwNode >> displayName [
    ^ displayName ifNil: [ '电脑 ', (self nodeId last: 6) ]
]

{ #category : 'session control' }
RwNode >> displayName: aName [
    displayName := aName copy
]

{ #category : 'node sessions' }
RwNode >> identifierFor: local [
    "Stable, safe for the existing agent protocol, never collides with the program's #main."
    ^ ('node_', ((SHA256 hashMessage: ('Rewire/node/', machine, '/', local) utf8Encoded) hex first: 56)) asSymbol
]

{ #category : 'node sessions' }
RwNode >> initializeMachine: identifier [
    machine := identifier copy.
    guard := Mutex new.
    sessions := Dictionary new.
    self mainSession
]

{ #category : 'node sessions' }
RwNode >> mainSession [
    ^ self session: #main
]

{ #category : 'node routing' }
RwNode >> nodeId [
    "Opaque and stable across agent renames. Reuse the public main session identifier."
    ^ self mainSession id asString
]

{ #category : 'node sessions' }
RwNode >> session: aKey [
    | local |
    (aKey isString and: [ (aKey size between: 1 and: 64) and: [
        aKey allSatisfy: [ :c | c isAlphaNumeric or: [ '_-' includes: c ] ] ] ])
        ifFalse: [ self error: 'Invalid node session name' ].
    local := aKey asString copy.
    ^ guard critical: [ sessions at: local ifAbsentPut: [
        Rewire sessionFor: self key: local ] ]
]

{ #category : 'node sessions' }
RwNode >> sessions [
    ^ guard critical: [ sessions values asArray ]
]

{ #category : 'session groups' }
RwNode >> sessionOutline [
    "One virtual directory per machine. Only the relay lock guards this metadata.
    Never mutate a snapshot after returning it to an HTTP reader."
    "STON JSON disallows sharing even an empty list between two hosts."
    ^ sessionOutline ifNil: [ self replaceFolders: Array new members: Dictionary new ]
]

{ #category : 'session groups' }
RwNode >> replaceFolders: folders members: members [
    "Keep manual order local to a branch. A plain membership change removes
    the old position, so moving back later cannot resurrect a stale position."
    | parents orders |
    orders := Dictionary new.
    parents := Dictionary new.
    folders do: [ :row | parents at: (row at: 'id') put: (row at: 'parent') ].
    sessionOutline ifNotNil: [
        sessionOutline at: 'orders' ifPresent: [ :previous |
            previous keysAndValuesDo: [ :parent :ids | | retained |
                retained := ids select: [ :key |
                    (parents at: key ifAbsent: [
                        (key beginsWith: 'node_') ifTrue: [ members at: key ifAbsent: [ '' ] ] ]) = parent ].
                retained ifNotEmpty: [ orders at: parent put: retained ] ] ] ].
    ^ sessionOutline := { 'binding' -> UUID new asString.
        'folders' -> folders. 'members' -> members. 'orders' -> orders } asDictionary
]

{ #category : 'session groups' }
RwNode >> outlineChildrenIn: parent [
    "Use the same defaults as the desktop web list. Include archived sessions
    in the order so restoring a conversation also restores its position."
    | outline ids members previous main placed |
    outline := self sessionOutline.
    members := outline at: 'members'.
    previous := (outline at: 'orders' ifAbsent: [ Dictionary new ]) at: parent ifAbsent: [ #() ].
    ids := previous asOrderedCollection.
    placed := previous asSet.
    main := self nodeId.
    (parent isEmpty and: [ (members includesKey: main) not and: [ (placed includes: main) not ] ])
        ifTrue: [ ids add: main. placed add: main ].
    (outline at: 'folders') do: [ :row |
        ((row at: 'parent') = parent and: [ (placed includes: (row at: 'id')) not ])
            ifTrue: [ ids add: (row at: 'id') ] ].
    (self sessions sorted: [ :a :b | a key = 'main' or: [ b key ~= 'main' and: [ a key < b key ] ] ])
        do: [ :each | | key |
            key := each id asString.
            ((members at: key ifAbsent: [ '' ]) = parent and: [ (placed includes: key) not ])
                ifTrue: [ ids add: key ] ].
    ^ ids
]

{ #category : 'session groups' }
RwNode >> orderChildren: ids in: parent [
    "Called under the relay lock. Readers may still serialize the previous snapshot."
    | orders |
    orders := (self sessionOutline at: 'orders' ifAbsent: [ Dictionary new ]) copy.
    orders at: parent put: ids asArray.
    ^ sessionOutline := sessionOutline copy
        at: 'binding' put: UUID new asString;
        at: 'orders' put: orders;
        yourself
]

{ #category : 'session groups' }
RwNode >> placeSession: session inFolder: folder [
    "The caller has validated the host and the destination. The root is implicit."
    | members |
    members := (self sessionOutline at: 'members') copy.
    folder isEmpty
        ifTrue: [ members removeKey: session id asString ifAbsent: [] ]
        ifFalse: [ members at: session id asString put: folder ].
    ^ self replaceFolders: (sessionOutline at: 'folders') members: members
]
