Class {
	#name : 'RwNode',
	#superclass : 'Object',
	#instVars : [
		'machine',
		'sessions',
		'guard',
		'displayName'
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
