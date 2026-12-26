Class {
	#name : 'RwAgentExecutable',
	#superclass : 'Object',
	#classVars : [
		'Checksum',
		'Payload'
	],
	#category : 'Rewire-Home',
	#package : 'Rewire-Home'
}

{ #category : 'release' }
RwAgentExecutable class >> digest [
    ^ Checksum
]

{ #category : 'release' }
RwAgentExecutable class >> fileName [
    ^ 'Rewire-Agent-v', self version, '-Windows-x64.exe'
]

{ #category : 'installation' }
RwAgentExecutable class >> installFrom: file expecting: sha [
    | bytes hash |
    file basename = self fileName ifFalse: [ self error: 'Unexpected release name' ].
    bytes := file binaryReadStreamDo: [ :s | s upToEnd ].
    ((bytes size between: 1024 and: 33554432) and: [ (bytes first: 2) = #[77 90] ])
        ifFalse: [ self error: 'Invalid executable' ].
    hash := (SHA256 hashMessage: bytes) hex.
    hash = sha ifFalse: [ self error: 'Release digest mismatch' ].
    Payload := bytes.
    Checksum := hash
]

{ #category : 'release' }
RwAgentExecutable class >> path [
    ^ '/downloads/', self fileName
]

{ #category : 'http' }
RwAgentExecutable class >> responseFor: method [
    ^ self responseFor: method bytes: Payload named: self fileName
]

{ #category : 'http' }
RwAgentExecutable class >> responseFor: method bytes: bytes named: name [
    | response |
    (#(GET HEAD) includes: method) ifFalse: [
        response := ZnResponse statusCode: 405.
        response headers at: 'Allow' put: 'GET, HEAD'; contentLength: 0.
        ^ response ].
    response := ZnResponse statusCode: 200.
    method = #GET ifTrue: [
        response entity: (ZnEntity bytes: bytes) ].
    response headers
        at: 'Content-Type' put: 'application/octet-stream';
        contentLength: bytes size;
        at: 'Content-Disposition' put: 'attachment; filename="', name, '"';
        at: 'X-Content-Type-Options' put: 'nosniff';
        at: 'Cache-Control' put: 'no-store'.
    ^ response
]

{ #category : 'release' }
RwAgentExecutable class >> sizeLabel [
    ^ (Payload size / 1048576.0 printShowingDecimalPlaces: 1), ' MiB'
]

{ #category : 'release' }
RwAgentExecutable class >> version [
    ^ '0.21.5'
]
