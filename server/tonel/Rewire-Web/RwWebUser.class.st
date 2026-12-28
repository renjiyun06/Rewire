Class {
	#name : 'RwWebUser',
	#superclass : 'Object',
	#instVars : [
		'name',
		'passwordHash'
	],
	#category : 'Rewire-Web',
	#package : 'Rewire-Web'
}

{ #category : 'initialization' }
RwWebUser >> initializeName: aName hash: encoded [
    (aName isString and: [ (aName size between: 1 and: 48) and: [
        aName allSatisfy: [ :c | c isAlphaNumeric or: [ '._-' includes: c ] ] ] ])
        ifFalse: [ self error: 'Invalid Web username' ].
    (encoded isString and: [ (encoded size between: 60 and: 127) and: [
        encoded beginsWith: '$argon2id$' ] ]) ifFalse: [ self error: 'Invalid Web password record' ].
    name := aName.
    passwordHash := encoded
]

{ #category : 'accessing' }
RwWebUser >> name [
    ^ name
]

{ #category : 'authentication' }
RwWebUser >> accepts: password [
    ^ RwWebSodium uniqueInstance check: password against: passwordHash
]
