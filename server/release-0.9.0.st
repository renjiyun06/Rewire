"Publish the session settings client; older verified links stay available."
[:folder :upgrade |
    | target file sha expectedSize bytes oldVersion oldPayload oldChecksum dispatch current legacy marker extra staged layout oldGuide newGuide desired guide |
    (#('0.8.3' '0.9.0') includes: RwAgentExecutable version)
        ifFalse: [ self error: 'Check current release' ].
    (RwRelay includesSelector: #adoptNodeRouting) ifFalse: [ self error: 'Install node routing first' ].
    layout := RwHomePage class >> #layout.
    oldGuide := '桌面代理支持新建会话。点窗口左上角的按钮可收起或展开侧边栏。'.
    newGuide := '桌面代理支持新建会话。点窗口左上角的按钮可收起或展开侧边栏。点聊天窗口右上角的模型名，可以单独设置模型、思考强度和 Fast。默认使用 GPT-6.3 Astra、High，关闭 Fast。新版执行任务时具有当前系统用户的完整访问权限，无需逐次审批。只有已列入受信范围的设备才能接入代理或提交任务。'.
    guide := upgrade ifTrue: [ newGuide ] ifFalse: [ oldGuide ].
    desired := layout sourceCode copyReplaceAll: (upgrade ifTrue: [ oldGuide ] ifFalse: [ newGuide ]) with: guide.
    (desired includesSubstring: guide) ifFalse: [ self error: 'Review desktop instructions' ].
    desired = layout sourceCode ifFalse: [
        (RwHomePage class compiler source: desired; compile) selector = #layout
            ifFalse: [ self error: 'Invalid homepage' ] ].
    target := upgrade ifTrue: [ '0.9.0' ] ifFalse: [ '0.8.3' ].
    sha := upgrade
        ifTrue: [ '58f391b50fc84530fcf15e6855361655b378cc80a28e479075d63b2d3c3102d2' ]
        ifFalse: [ 'd3c79218ebb1aaa49f5e3819bac496b25003c9be64e0b191c115c41b3cf9bc56' ].
    expectedSize := upgrade ifTrue: [ 22977024 ] ifFalse: [ 22913024 ].
    file := (upgrade ifTrue: [ folder ] ifFalse: [ folder parent / 'r27' ])
        / ('Rewire-Agent-v', target, '-Windows-x64.exe').
    dispatch := RwMcpServer >> #dispatch:.
    current := dispatch sourceCode withUnixLineEndings.
    marker := 'path = RwAgentExecutable path ifTrue: [ ^ RwAgentExecutable responseFor: request method ].'.
    extra := '
    path = ''/downloads/Rewire-Agent-v0.8.3-Windows-x64.exe'' ifTrue: [
        ^ RwAgentExecutable responseFor: request method
            bytes: (RwAgentExecutable propertyAt: #rewireAgent083)
            named: ''Rewire-Agent-v0.8.3-Windows-x64.exe'' ].'.
    staged := current.
    (upgrade and: [ (current includesSubstring: extra) not ]) ifTrue: [
        (current includesSubstring: marker) ifFalse: [ self error: 'Review download dispatch' ].
        staged := current copyReplaceAll: marker with: marker, extra.
        (RwMcpServer compiler source: staged; compile) selector = #dispatch: ifFalse: [ self error: 'Invalid dispatch' ] ].
    legacy := RwAgentExecutable propertyAt: #rewireAgent083 ifAbsent: [ nil ].
    (upgrade and: [ legacy isNil ]) ifTrue: [
        (RwAgentExecutable version = '0.8.3' and: [ RwAgentExecutable digest = 'd3c79218ebb1aaa49f5e3819bac496b25003c9be64e0b191c115c41b3cf9bc56' ])
            ifFalse: [ self error: 'Load the verified r27 payload first' ].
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
                RwAgentExecutable propertyAt: #rewireAgent083 put: legacy.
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
