"Deploy context switching and the desktop download. Keep the previous image methods for rollback."
[:folder :upgrade |
    | target file sha expectedSize bytes oldVersion oldPayload oldChecksum dispatch current legacy marker extra staged context |
    (#('0.9.6' '0.9.7') includes: RwAgentExecutable version)
        ifFalse: [ self error: 'Check current release' ].
    (RwRelay includesSelector: #adoptNodeRouting) ifFalse: [ self error: 'Install node routing first' ].
    (RwMcpServer class includesSelector: #allowsExecutionFrom:) ifFalse: [ self error: 'Load r34 first' ].
    ((RwRelay >> #takeFor:) sourceCode includesSubstring: '''sessionId''')
        ifFalse: [ self error: 'Preserve r34 session routing' ].
    context := Smalltalk compiler evaluate: (folder / 'session-context.st') contents.
    target := upgrade ifTrue: [ '0.9.7' ] ifFalse: [ '0.9.6' ].
    sha := upgrade
        ifTrue: [ '7dfb280cc6421cb349bf06e95acbd3626c0cde5fa3cf11a6dacd448bb321051c' ]
        ifFalse: [ 'f538a31c2b7f76cbe78cfc67b4879bdfef5080e2a9db9c996f897d0f5fc65dff' ].
    expectedSize := upgrade ifTrue: [ 23139840 ] ifFalse: [ 23120896 ].
    file := (upgrade ifTrue: [ folder ] ifFalse: [ folder parent / 'r34' ])
        / ('Rewire-Agent-v', target, '-Windows-x64.exe').
    dispatch := RwMcpServer >> #dispatch:.
    current := dispatch sourceCode withUnixLineEndings.
    marker := 'path = RwAgentExecutable path ifTrue: [ ^ RwAgentExecutable responseFor: request method ].'.
    extra := '
    path = ''/downloads/Rewire-Agent-v0.9.6-Windows-x64.exe'' ifTrue: [
        ^ RwAgentExecutable responseFor: request method
            bytes: (RwAgentExecutable propertyAt: #rewireAgent096)
            named: ''Rewire-Agent-v0.9.6-Windows-x64.exe'' ].'.
    staged := current.
    (upgrade and: [ (current includesSubstring: extra) not ]) ifTrue: [
        (current includesSubstring: marker) ifFalse: [ self error: 'Review download dispatch' ].
        staged := current copyReplaceAll: marker with: marker, extra.
        (RwMcpServer compiler source: staged; compile) selector = #dispatch: ifFalse: [ self error: 'Invalid dispatch' ] ].
    legacy := RwAgentExecutable propertyAt: #rewireAgent096 ifAbsent: [ nil ].
    (upgrade and: [ legacy isNil ]) ifTrue: [
        (RwAgentExecutable version = '0.9.6' and: [ RwAgentExecutable digest = 'f538a31c2b7f76cbe78cfc67b4879bdfef5080e2a9db9c996f897d0f5fc65dff' ])
            ifFalse: [ self error: 'Load the verified r34 payload first' ].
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
                RwAgentExecutable propertyAt: #rewireAgent096 put: legacy.
                staged = current ifFalse: [ RwMcpServer compile: staged classified: dispatch protocol name ] ].
            RwAgentExecutable class compile: 'version', String lf, '    ^ ', target printString classified: 'release'.
            RwAgentExecutable classPool at: #Payload put: bytes; at: #Checksum put: sha.
            (RwAgentExecutable version = target and: [ RwAgentExecutable digest = sha and: [
                RwAgentExecutable fileName = file basename ] ]) ifFalse: [ self error: 'Release mismatch' ].
            context value: folder value: upgrade
        ] on: Error do: [ :err |
            staged = current ifFalse: [ RwMcpServer compile: current classified: dispatch protocol name ].
            RwAgentExecutable classPool at: #Payload put: oldPayload; at: #Checksum put: oldChecksum.
            RwAgentExecutable class compile: oldVersion classified: 'release'.
            err pass ] ]
    ifTrue: [ context value: folder value: upgrade ].
    (upgrade and: [ (RwMcpServer >> #dispatch:) sourceCode withUnixLineEndings ~= staged ])
        ifTrue: [ RwMcpServer compile: staged classified: dispatch protocol name ].
    { RwAgentExecutable version. RwAgentExecutable path. RwAgentExecutable digest } ]
