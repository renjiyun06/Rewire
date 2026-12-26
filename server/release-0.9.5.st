"Publish the grayscale desktop client; older verified links stay available."
[:folder :upgrade |
    | target file sha expectedSize bytes oldVersion oldPayload oldChecksum dispatch current legacy marker extra staged |
    (#('0.9.4' '0.9.5') includes: RwAgentExecutable version)
        ifFalse: [ self error: 'Check current release' ].
    (RwRelay includesSelector: #adoptNodeRouting) ifFalse: [ self error: 'Install node routing first' ].
    (RwMcpServer class includesSelector: #allowsExecutionFrom:) ifFalse: [ self error: 'Load r32 first' ].
    ((RwRelay >> #takeFor:) sourceCode includesSubstring: '''sessionId''')
        ifFalse: [ self error: 'Preserve r32 session routing' ].
    target := upgrade ifTrue: [ '0.9.5' ] ifFalse: [ '0.9.4' ].
    sha := upgrade
        ifTrue: [ 'a6683e30e9433749af582f568ee0edcca06d0bc7758cc812ddd4cfe2a65dd074' ]
        ifFalse: [ 'a4b0267e9dc163f74a190a240bc8a27f56a108d1d7594f94ec9077a0556b3dfa' ].
    expectedSize := upgrade ifTrue: [ 23102976 ] ifFalse: [ 23101952 ].
    file := (upgrade ifTrue: [ folder ] ifFalse: [ folder parent / 'r32' ])
        / ('Rewire-Agent-v', target, '-Windows-x64.exe').
    dispatch := RwMcpServer >> #dispatch:.
    current := dispatch sourceCode withUnixLineEndings.
    marker := 'path = RwAgentExecutable path ifTrue: [ ^ RwAgentExecutable responseFor: request method ].'.
    extra := '
    path = ''/downloads/Rewire-Agent-v0.9.4-Windows-x64.exe'' ifTrue: [
        ^ RwAgentExecutable responseFor: request method
            bytes: (RwAgentExecutable propertyAt: #rewireAgent094)
            named: ''Rewire-Agent-v0.9.4-Windows-x64.exe'' ].'.
    staged := current.
    (upgrade and: [ (current includesSubstring: extra) not ]) ifTrue: [
        (current includesSubstring: marker) ifFalse: [ self error: 'Review download dispatch' ].
        staged := current copyReplaceAll: marker with: marker, extra.
        (RwMcpServer compiler source: staged; compile) selector = #dispatch: ifFalse: [ self error: 'Invalid dispatch' ] ].
    legacy := RwAgentExecutable propertyAt: #rewireAgent094 ifAbsent: [ nil ].
    (upgrade and: [ legacy isNil ]) ifTrue: [
        (RwAgentExecutable version = '0.9.4' and: [ RwAgentExecutable digest = 'a4b0267e9dc163f74a190a240bc8a27f56a108d1d7594f94ec9077a0556b3dfa' ])
            ifFalse: [ self error: 'Load the verified r32 payload first' ].
        legacy := RwAgentExecutable classPool at: #Payload ].
    (RwAgentExecutable version = target and: [ RwAgentExecutable digest = sha ]) ifFalse: [
        file size = expectedSize ifFalse: [ self error: 'Incorrect executable length' ].
        bytes := file binaryReadStreamDo: [ :s | s upToEnd ].
        ((bytes first: 2) = #[77 90] and: [(SHA256 hashMessage: bytes) hex = sha])
            ifFalse: [ self error: 'Incorrect release file' ].
        oldVersion := (RwAgentExecutable class >> #version) sourceCode.
        oldPayload := RwAgentExecutable classPool at: #Payload.
        oldChecksum := RwAgentExecutable digest.
        [
            upgrade ifTrue: [
                RwAgentExecutable propertyAt: #rewireAgent094 put: legacy.
                staged = current ifFalse: [ RwMcpServer compile: staged classified: dispatch protocol name ] ].
            RwAgentExecutable class compile: 'version', String lf, '    ^ ', target printString classified: 'release'.
            RwAgentExecutable classPool at: #Payload put: bytes; at: #Checksum put: sha.
            (RwAgentExecutable version = target and: [ RwAgentExecutable digest = sha and: [
                RwAgentExecutable fileName = file basename ] ]) ifFalse: [ self error: 'Release mismatch' ]
        ] on: Error do: [ :err |
            staged = current ifFalse: [ RwMcpServer compile: current classified: dispatch protocol name ].
            RwAgentExecutable classPool at: #Payload put: oldPayload; at: #Checksum put: oldChecksum.
            RwAgentExecutable class compile: oldVersion classified: 'release'.
            err pass ] ].
    (upgrade and: [ (RwMcpServer >> #dispatch:) sourceCode withUnixLineEndings ~= staged ])
        ifTrue: [ RwMcpServer compile: staged classified: dispatch protocol name ].
    { RwAgentExecutable version. RwAgentExecutable path. RwAgentExecutable digest } ]
