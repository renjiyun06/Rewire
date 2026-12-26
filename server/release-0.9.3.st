"Publish the caption menus and typography client; older verified links stay available."
[:folder :upgrade |
    | target file sha expectedSize bytes oldVersion oldPayload oldChecksum dispatch current legacy marker extra staged layout oldGuide newGuide desired guide |
    (#('0.9.2' '0.9.3') includes: RwAgentExecutable version)
        ifFalse: [ self error: 'Check current release' ].
    (RwRelay includesSelector: #adoptNodeRouting) ifFalse: [ self error: 'Install node routing first' ].
    (RwMcpServer class includesSelector: #allowsExecutionFrom:) ifFalse: [ self error: 'Load r30 first' ].
    layout := RwHomePage class >> #layout.
    oldGuide := '桌面代理支持新建会话。点窗口左上角的按钮可收起或展开侧边栏。点输入框右下方的模型名，展开模型或思考强度列表，也可切换 Fast。点「保存」应用到当前会话。本机设置在页面底部统一保存。附件和语音按钮暂未开放。默认使用 GPT-6.3 Astra、High，关闭 Fast。新版执行任务时具有当前系统用户的完整访问权限，无需逐次审批。只有已列入受信范围的设备才能接入代理或提交任务。'.
    newGuide := '点窗口左上角的按钮可收起或展开侧边栏。右侧「会话」可新建本机会话或设置模型，「视图」可切换侧栏或打开本机设置，「帮助」可查看快捷键和版本。点输入框右下方的模型名，展开模型或思考强度列表，也可切换 Fast。点「保存」应用到当前会话。本机设置在页面底部统一保存。附件和语音按钮暂未开放。默认使用 GPT-6.3 Astra、High，关闭 Fast。新版执行任务时具有当前系统用户的完整访问权限，无需逐次审批。只有已列入受信范围的设备才能接入代理或提交任务。'.
    guide := upgrade ifTrue: [ newGuide ] ifFalse: [ oldGuide ].
    desired := layout sourceCode copyReplaceAll: (upgrade ifTrue: [ oldGuide ] ifFalse: [ newGuide ]) with: guide.
    (desired includesSubstring: guide) ifFalse: [ self error: 'Review desktop instructions' ].
    desired = layout sourceCode ifFalse: [
        (RwHomePage class compiler source: desired; compile) selector = #layout
            ifFalse: [ self error: 'Invalid homepage' ] ].
    target := upgrade ifTrue: [ '0.9.3' ] ifFalse: [ '0.9.2' ].
    sha := upgrade
        ifTrue: [ 'a4da45ee8867817cee6e98f0aa63718ca8e567d1e8202caaf0e8380386e57066' ]
        ifFalse: [ '8dab8f49dca1967c9bb4c5a5f7bdf7125160484efc3a177132b96498b47bf17c' ].
    expectedSize := upgrade ifTrue: [ 23051776 ] ifFalse: [ 23017984 ].
    file := (upgrade ifTrue: [ folder ] ifFalse: [ folder parent / 'r30' ])
        / ('Rewire-Agent-v', target, '-Windows-x64.exe').
    dispatch := RwMcpServer >> #dispatch:.
    current := dispatch sourceCode withUnixLineEndings.
    marker := 'path = RwAgentExecutable path ifTrue: [ ^ RwAgentExecutable responseFor: request method ].'.
    extra := '
    path = ''/downloads/Rewire-Agent-v0.9.2-Windows-x64.exe'' ifTrue: [
        ^ RwAgentExecutable responseFor: request method
            bytes: (RwAgentExecutable propertyAt: #rewireAgent092)
            named: ''Rewire-Agent-v0.9.2-Windows-x64.exe'' ].'.
    staged := current.
    (upgrade and: [ (current includesSubstring: extra) not ]) ifTrue: [
        (current includesSubstring: marker) ifFalse: [ self error: 'Review download dispatch' ].
        staged := current copyReplaceAll: marker with: marker, extra.
        (RwMcpServer compiler source: staged; compile) selector = #dispatch: ifFalse: [ self error: 'Invalid dispatch' ] ].
    legacy := RwAgentExecutable propertyAt: #rewireAgent092 ifAbsent: [ nil ].
    (upgrade and: [ legacy isNil ]) ifTrue: [
        (RwAgentExecutable version = '0.9.2' and: [ RwAgentExecutable digest = '8dab8f49dca1967c9bb4c5a5f7bdf7125160484efc3a177132b96498b47bf17c' ])
            ifFalse: [ self error: 'Load the verified r30 payload first' ].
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
                RwAgentExecutable propertyAt: #rewireAgent092 put: legacy.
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
