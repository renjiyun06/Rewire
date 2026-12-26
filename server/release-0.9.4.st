"Publish desktop-local activity; include a routing id in the existing lease; older verified links stay available."
[:folder :upgrade |
    | target file sha expectedSize bytes oldVersion oldPayload oldChecksum dispatch current legacy marker extra staged layout oldGuide newGuide desired guide take initial route plain tagged |
    (#('0.9.3' '0.9.4') includes: RwAgentExecutable version)
        ifFalse: [ self error: 'Check current release' ].
    (RwRelay includesSelector: #adoptNodeRouting) ifFalse: [ self error: 'Install node routing first' ].
    (RwMcpServer class includesSelector: #allowsExecutionFrom:) ifFalse: [ self error: 'Load r31 first' ].
    take := RwRelay >> #takeFor:.
    initial := take sourceCode.
    plain := 'settings ifNotNil: [packet at: ''execution'' put: settings copy].'.
    tagged := 'settings ifNotNil: [packet at: ''execution'' put: settings copy; at: ''sessionId'' put: call session id asString].'.
    route := initial copyReplaceAll: (upgrade ifTrue: [ plain ] ifFalse: [ tagged ])
        with: (upgrade ifTrue: [ tagged ] ifFalse: [ plain ]).
    (route includesSubstring: (upgrade ifTrue: [ tagged ] ifFalse: [ plain ]))
        ifFalse: [self error: 'Review lease format'].
    route = initial ifFalse: [
        (RwRelay compiler source: route; compile) selector = #takeFor:
            ifFalse: [self error: 'Invalid lease method'] ].
    layout := RwHomePage class >> #layout.
    oldGuide := '点窗口左上角的按钮可收起或展开侧边栏。右侧「会话」可新建本机会话或设置模型，「视图」可切换侧栏或打开本机设置，「帮助」可查看快捷键和版本。点输入框右下方的模型名，展开模型或思考强度列表，也可切换 Fast。点「保存」应用到当前会话。本机设置在页面底部统一保存。附件和语音按钮暂未开放。默认使用 GPT-6.3 Astra、High，关闭 Fast。新版执行任务时具有当前系统用户的完整访问权限，无需逐次审批。只有已列入受信范围的设备才能接入代理或提交任务。'.
    newGuide := '点窗口左上角的按钮可收起或展开侧边栏。右侧「会话」可新建本机会话或设置模型，「视图」可切换侧栏或打开本机设置，「帮助」可查看快捷键和版本。点输入框右下方的模型名，展开模型或思考强度列表，也可切换 Fast。点「保存」应用到当前会话。本机活动仅在执行任务的桌面代理上显示，明细不上传。点输入框上方的活动条展开，结束后从对应回复下方回看。本机设置在页面底部统一保存。附件和语音按钮暂未开放。默认使用 GPT-6.3 Astra、High，关闭 Fast。新版执行任务时具有当前系统用户的完整访问权限，无需逐次审批。只有已列入受信范围的设备才能接入代理或提交任务。'.
    guide := upgrade ifTrue: [ newGuide ] ifFalse: [ oldGuide ].
    desired := layout sourceCode copyReplaceAll: (upgrade ifTrue: [ oldGuide ] ifFalse: [ newGuide ]) with: guide.
    (desired includesSubstring: guide) ifFalse: [ self error: 'Review desktop instructions' ].
    desired = layout sourceCode ifFalse: [
        (RwHomePage class compiler source: desired; compile) selector = #layout
            ifFalse: [ self error: 'Invalid homepage' ] ].
    target := upgrade ifTrue: [ '0.9.4' ] ifFalse: [ '0.9.3' ].
    sha := upgrade
        ifTrue: [ 'a4b0267e9dc163f74a190a240bc8a27f56a108d1d7594f94ec9077a0556b3dfa' ]
        ifFalse: [ 'a4da45ee8867817cee6e98f0aa63718ca8e567d1e8202caaf0e8380386e57066' ].
    expectedSize := upgrade ifTrue: [ 23101952 ] ifFalse: [ 23051776 ].
    file := (upgrade ifTrue: [ folder ] ifFalse: [ folder parent / 'r31' ])
        / ('Rewire-Agent-v', target, '-Windows-x64.exe').
    dispatch := RwMcpServer >> #dispatch:.
    current := dispatch sourceCode withUnixLineEndings.
    marker := 'path = RwAgentExecutable path ifTrue: [ ^ RwAgentExecutable responseFor: request method ].'.
    extra := '
    path = ''/downloads/Rewire-Agent-v0.9.3-Windows-x64.exe'' ifTrue: [
        ^ RwAgentExecutable responseFor: request method
            bytes: (RwAgentExecutable propertyAt: #rewireAgent093)
            named: ''Rewire-Agent-v0.9.3-Windows-x64.exe'' ].'.
    staged := current.
    (upgrade and: [ (current includesSubstring: extra) not ]) ifTrue: [
        (current includesSubstring: marker) ifFalse: [ self error: 'Review download dispatch' ].
        staged := current copyReplaceAll: marker with: marker, extra.
        (RwMcpServer compiler source: staged; compile) selector = #dispatch: ifFalse: [ self error: 'Invalid dispatch' ] ].
    legacy := RwAgentExecutable propertyAt: #rewireAgent093 ifAbsent: [ nil ].
    (upgrade and: [ legacy isNil ]) ifTrue: [
        (RwAgentExecutable version = '0.9.3' and: [ RwAgentExecutable digest = 'a4da45ee8867817cee6e98f0aa63718ca8e567d1e8202caaf0e8380386e57066' ])
            ifFalse: [ self error: 'Load the verified r31 payload first' ].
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
                RwAgentExecutable propertyAt: #rewireAgent093 put: legacy.
                staged = current ifFalse: [ RwMcpServer compile: staged classified: dispatch protocol name ] ].
            route = initial ifFalse: [ RwRelay compile: route classified: take protocol name ].
            desired = layout sourceCode ifFalse: [ RwHomePage class compile: desired classified: layout protocol name ].
            RwAgentExecutable class compile: 'version', String lf, '    ^ ', target printString classified: 'release'.
            RwAgentExecutable classPool at: #Payload put: bytes; at: #Checksum put: sha.
            (RwAgentExecutable version = target and: [ RwAgentExecutable digest = sha and: [
                RwAgentExecutable fileName = file basename ] ]) ifFalse: [ self error: 'Release mismatch' ]
        ] on: Error do: [ :err |
            (RwRelay >> #takeFor:) sourceCode = initial ifFalse: [
                RwRelay compile: initial classified: take protocol name ].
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
    (RwRelay >> #takeFor:) sourceCode = route ifFalse: [
        RwRelay compile: route classified: take protocol name ].
    { RwAgentExecutable version. RwAgentExecutable path. RwAgentExecutable digest } ]
