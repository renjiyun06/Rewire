"Offer the self-updating agent while keeping earlier LAN downloads available."
[:folder :upgrade |
    | target file sha expectedSize bytes oldVersion oldPayload oldChecksum dispatch current legacy marker extra staged layout oldGuide newGuide desired guide |
    (#('0.8.1' '0.8.2') includes: RwAgentExecutable version)
        ifFalse: [ self error: 'Check current release' ].
    (RwRelay includesSelector: #adoptNodeRouting) ifFalse: [ self error: 'Install node routing first' ].
    layout := RwHomePage class >> #layout.
    oldGuide := '等当前任务完成后，先从托盘退出旧版，再打开新版。新版会自动准备工作目录。再次打开新版会恢复窗口。'.
    newGuide := '先等本机任务完成，保存需要的草稿。双击更高版本的 EXE，旧版会自动退出，新版随后启动。退出会中断本机任务并清空未发送的草稿。'.
    guide := upgrade ifTrue: [ newGuide ] ifFalse: [ oldGuide ].
    desired := layout sourceCode copyReplaceAll: (upgrade ifTrue: [ oldGuide ] ifFalse: [ newGuide ]) with: guide.
    (desired includesSubstring: guide) ifFalse: [ self error: 'Review upgrade instructions' ].
    desired = layout sourceCode ifFalse: [
        (RwHomePage class compiler source: desired; compile) selector = #layout
            ifFalse: [ self error: 'Invalid homepage' ] ].
    target := upgrade ifTrue: [ '0.8.2' ] ifFalse: [ '0.8.1' ].
    sha := upgrade
        ifTrue: [ '2f664fdd9af4fd65726b4d44b5e97259de4e90705eb9da0aa93061cd0e8ce85f' ]
        ifFalse: [ 'cf5ac17235489c3faa69488b05e0f15243bf47015ff68a10e7a2b1235eb1b26e' ].
    expectedSize := upgrade ifTrue: [ 22908416 ] ifFalse: [ 22895104 ].
    file := (upgrade ifTrue: [ folder ] ifFalse: [ folder parent / 'r25' ])
        / ('Rewire-Agent-v', target, '-Windows-x64.exe').
    dispatch := RwMcpServer >> #dispatch:.
    current := dispatch sourceCode withUnixLineEndings.
    marker := 'path = RwAgentExecutable path ifTrue: [ ^ RwAgentExecutable responseFor: request method ].'.
    extra := '
    path = ''/downloads/Rewire-Agent-v0.8.1-Windows-x64.exe'' ifTrue: [
        ^ RwAgentExecutable responseFor: request method
            bytes: (RwAgentExecutable propertyAt: #rewireAgent081)
            named: ''Rewire-Agent-v0.8.1-Windows-x64.exe'' ].'.
    staged := current.
    (upgrade and: [ (current includesSubstring: extra) not ]) ifTrue: [
        (current includesSubstring: marker) ifFalse: [ self error: 'Review download dispatch' ].
        staged := current copyReplaceAll: marker with: marker, extra.
        (RwMcpServer compiler source: staged; compile) selector = #dispatch: ifFalse: [ self error: 'Invalid dispatch' ] ].
    legacy := RwAgentExecutable propertyAt: #rewireAgent081 ifAbsent: [ nil ].
    (upgrade and: [ legacy isNil ]) ifTrue: [
        (RwAgentExecutable version = '0.8.1' and: [ RwAgentExecutable digest = 'cf5ac17235489c3faa69488b05e0f15243bf47015ff68a10e7a2b1235eb1b26e' ])
            ifFalse: [ self error: 'Load the verified r25 payload first' ].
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
                RwAgentExecutable propertyAt: #rewireAgent081 put: legacy.
                staged = current ifFalse: [ RwMcpServer compile: staged classified: dispatch protocol name ] ].
            desired = layout sourceCode ifFalse: [ RwHomePage class compile: desired classified: layout protocol name ].
            RwAgentExecutable class compile: 'version', String lf, '    ^ ', target printString classified: 'release'.
            RwAgentExecutable classPool at: #Payload put: bytes; at: #Checksum put: sha.
            (RwAgentExecutable version = target and: [ RwAgentExecutable digest = sha and: [
                RwAgentExecutable fileName = file basename ] ]) ifFalse: [ self error: 'Release mismatch' ]
        ] on: Error do: [ :err |
            (RwHomePage class >> #layout) sourceCode = layout sourceCode ifFalse: [
                RwHomePage class compile: layout sourceCode classified: layout protocol name ].
            staged = current ifFalse: [ RwMcpServer compile: current classified: dispatch protocol name ].
            RwAgentExecutable classPool at: #Payload put: oldPayload; at: #Checksum put: oldChecksum.
            RwAgentExecutable class compile: oldVersion classified: 'release'.
            err pass ] ].
    (upgrade and: [ (RwMcpServer >> #dispatch:) sourceCode withUnixLineEndings ~= staged ])
        ifTrue: [ RwMcpServer compile: staged classified: dispatch protocol name ].
    (RwHomePage class >> #layout) sourceCode = desired ifFalse: [
        RwHomePage class compile: desired classified: layout protocol name ].
    { RwAgentExecutable version. RwAgentExecutable path. RwAgentExecutable digest } ]
