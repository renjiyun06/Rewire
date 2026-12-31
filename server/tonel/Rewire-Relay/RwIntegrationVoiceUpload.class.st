Class {
    #name : 'RwIntegrationVoiceUpload',
    #superclass : 'Object',
    #instVars : [ 'size', 'received', 'chunks' ],
    #category : 'Rewire-Relay',
    #package : 'Rewire-Relay'
}

{ #category : 'initialization' }
RwIntegrationVoiceUpload >> expected: byteCount [
    "An advertised length alone must not reserve hundreds of megabytes."
    size := byteCount.
    received := 0.
    chunks := OrderedCollection new.
    ^ self
]

{ #category : 'accessing' }
RwIntegrationVoiceUpload >> size [
    ^ size
]

{ #category : 'upload' }
RwIntegrationVoiceUpload >> append: chunk offset: offset [
    "The gateway has already checked the fixed block size. Only materialize
    a continuous WAV after all bytes have actually been received."
    | wav position |
    (received = offset and: [ chunk notEmpty and: [ received + chunk size <= size ] ])
        ifFalse: [ self error: 'Unexpected voice block' ].
    chunks add: chunk.
    received := received + chunk size.
    received < size ifTrue: [ ^ self ].
    chunks size = 1 ifTrue: [ ^ chunks removeFirst ].
    wav := ByteArray new: size.
    position := 1.
    chunks do: [ :block |
        wav replaceFrom: position to: position + block size - 1 with: block startingAt: 1.
        position := position + block size ].
    chunks := nil.
    ^ wav
]
