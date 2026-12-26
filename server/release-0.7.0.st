"Load after r20. Validate the payload before exposing the new download. No snapshot, restart, or queue changes."
[:folder |
    | target file sha bytes oldVersion oldPayload oldChecksum oldRoute oldPicker changed |
    (#('0.6.0' '0.7.0') includes: RwAgentExecutable version) ifFalse: [ self error: 'Check current release' ].
    target := '0.7.0'.
    sha := '3d50d2b5cf17e4e72fc11f5c51d40131ca3ade25f5ffe83508bbe5faa94c23ca'.
    file := folder / 'Rewire-Agent-v0.7.0-Windows-x64.exe'.
    (RwAgentExecutable version = target and: [RwAgentExecutable digest = sha]) ifFalse: [
        file size = 22863360 ifFalse: [ self error: 'Incorrect executable length' ].
        bytes := file binaryReadStreamDo: [ :s | s upToEnd ].
        ((bytes first: 2) = #[77 90] and: [(SHA256 hashMessage: bytes) hex = sha])
            ifFalse: [ self error: 'Incorrect release file' ] ].
    oldVersion := (RwAgentExecutable class >> #version) sourceCode.
    oldPayload := RwAgentExecutable classPool at: #Payload.
    oldChecksum := RwAgentExecutable digest.
    oldRoute := RwRelay >> #process:agent:instance:op:peer:.
    oldPicker := RwRelay compiledMethodAt: #browse:record: ifAbsent: [ nil ].
    [
        changed := Smalltalk compiler evaluate: (folder / 'desktop-picker.st') contents.
        bytes ifNotNil: [
            RwAgentExecutable class compile: 'version
    ^ ''0.7.0''' classified: 'release'.
            RwAgentExecutable classPool at: #Payload put: bytes; at: #Checksum put: sha ].
        (RwAgentExecutable version = target and: [ RwAgentExecutable digest = sha and: [
            RwAgentExecutable fileName = file basename ] ]) ifFalse: [ self error: 'Release mismatch' ]
    ] on: Error do: [:err |
        RwAgentExecutable classPool at: #Payload put: oldPayload; at: #Checksum put: oldChecksum.
        RwAgentExecutable class compile: oldVersion classified: 'release'.
        RwRelay compile: oldRoute sourceCode classified: oldRoute protocol name.
        oldPicker ifNil: [
            (RwRelay includesSelector: #browse:record:) ifTrue: [RwRelay removeSelector: #browse:record:]
        ] ifNotNil: [:m | RwRelay compile: m sourceCode classified: m protocol name ].
        err pass ].
    { RwAgentExecutable version. RwAgentExecutable path. RwAgentExecutable sizeLabel.
        RwAgentExecutable digest. changed } ]