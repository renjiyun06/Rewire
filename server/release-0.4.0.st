"Apply the tested Windows build in the running Rewire image. No save or restart."
| root file digest before live layout candidate |
Smalltalk imagePath = (FileLocator home resolve fullName , '/Rewire/workbench/Rewire.image')
    ifFalse: [ self error: 'Unexpected Rewire image' ].
(RwRelay includesSelector: #desktopPage:record:) ifFalse: [ self error: 'Load desktop-sessions.st first' ].
(#('0.3.0' '0.4.0') includes: RwAgentExecutable version) ifFalse: [ self error: 'Check current release' ].
root := Smalltalk imageDirectory parent / 'incoming' / 'r11'.
file := root / 'Rewire-Agent-v0.4.0-Windows-x64.exe'.
digest := 'a7093fa8ef4a912c12efba230d967e7e6bf7cb1fe54745f4c9f68e3f919621d5'.
file size = 22792192 ifFalse: [ self error: 'Incorrect length' ].
before := (RwAgentExecutable class >> #version) sourceCode.
live := (RwHomePage class >> #layout) sourceCode.
layout := live.
layout := layout copyReplaceAll: '打开主会话</strong><p>连接后，在主页点击「进入主会话」。每个节点有自己的主会话，重新接入后可继续之前的对话。' with: '选择会话</strong><p>代理左侧列出本机的主会话和命名会话。可以新建会话，在「设置」里修改代理名、工作目录和 Codex 路径。主页的「进入主会话」打开同一份主会话。'.
layout := layout copyReplaceAll: '点窗口右上角的 ×，代理会留在系统托盘。双击图标恢复窗口，选择「退出代理」才会断开。' with: '点窗口右上角的 ×，代理会留在系统托盘继续执行任务。选择「退出代理」会停止当前任务，关闭代理启动的执行器及其子进程。'.
layout := layout copyReplaceAll: '升级版本</strong><p>直接打开新版，旧版会在完成当前任务后退出。重复打开同版会恢复原窗口。每个局域网地址和设备只允许一个在线代理。' with: '从旧版切换</strong><p>等当前任务完成后，先从托盘退出旧版，再打开新版。新版独立保存设置。再次打开新版会恢复窗口。每个局域网地址和设备只允许一个在线代理。'.
(layout includesSubstring: '从旧版切换') ifFalse: [ self error: 'Review changed guide' ].
candidate := RwHomePage class compiler source: layout; compile.
candidate selector = #layout ifFalse: [ self error: 'Cannot compile guide' ].
(RwAgentExecutable version = '0.4.0' and: [ RwAgentExecutable digest = digest ]) ifFalse: [
    RwAgentExecutable class compile: 'version
    ^ ''0.4.0''' classified: 'release'.
    [ RwAgentExecutable installFrom: file expecting: digest ]
        on: Error do: [ :error |
            RwAgentExecutable class compile: before classified: 'release'.
            error pass ] ].
layout = live ifFalse: [
    RwHomePage class compile: layout classified: (RwHomePage class >> #layout) protocol name ].
{ RwAgentExecutable version. RwAgentExecutable path. RwAgentExecutable sizeLabel. RwAgentExecutable digest }
