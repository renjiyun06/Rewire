"The protocol and relay stay at r21. Switch only the Windows download, or restore it with false."
[:folder :upgrade |
    | target file sha expectedSize bytes oldVersion oldPayload oldChecksum |
    (#('0.7.0' '0.7.1' '0.8.0') includes: RwAgentExecutable version)
        ifFalse: [ self error: 'Check current release' ].
    (RwRelay includesSelector: #browse:record:) ifFalse: [ self error: 'Install r21 first' ].
    target := upgrade ifTrue: [ '0.8.0' ] ifFalse: [ '0.7.1' ].
    sha := upgrade
        ifTrue: [ 'e741f29963ebc65a8b2b5c05e7915952f196f5c981f328bdd46befd138be0b19' ]
        ifFalse: [ '4dc9a4e97a5f9955c5af0c91f86e961f9fd3b9f16ab7bc324bdbc39fb8a0e34e' ].
    expectedSize := upgrade ifTrue: [ 22895104 ] ifFalse: [ 22888448 ].
    file := (upgrade ifTrue: [ folder ] ifFalse: [ folder parent / 'r22' ])
        / ('Rewire-Agent-v', target, '-Windows-x64.exe').
    (RwAgentExecutable version = target and: [ RwAgentExecutable digest = sha ]) ifFalse: [
        file size = expectedSize ifFalse: [ self error: 'Incorrect executable length' ].
        bytes := file binaryReadStreamDo: [ :s | s upToEnd ].
        ((bytes first: 2) = #[77 90] and: [(SHA256 hashMessage: bytes) hex = sha])
            ifFalse: [ self error: 'Incorrect release file' ].
        oldVersion := (RwAgentExecutable class >> #version) sourceCode.
        oldPayload := RwAgentExecutable classPool at: #Payload.
        oldChecksum := RwAgentExecutable digest.
        [
            RwAgentExecutable class compile: 'version', String lf, '    ^ ', target printString classified: 'release'.
            RwAgentExecutable classPool at: #Payload put: bytes; at: #Checksum put: sha.
            (RwAgentExecutable version = target and: [ RwAgentExecutable digest = sha and: [
                RwAgentExecutable fileName = file basename ] ]) ifFalse: [ self error: 'Release mismatch' ]
        ] on: Error do: [ :err |
            RwAgentExecutable classPool at: #Payload put: oldPayload; at: #Checksum put: oldChecksum.
            RwAgentExecutable class compile: oldVersion classified: 'release'.
            err pass ] ].
    { RwAgentExecutable version. RwAgentExecutable path. RwAgentExecutable digest } ]
