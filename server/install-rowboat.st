"Optional Rowboat adapter. Preserve any site-local handlers such as Logseq
when enabling the adapter in an already running image (2026-12-30)."
| root definitions loader file live anchor fragment entry legacy install |
root := Smalltalk imageDirectory parent / 'server' / 'tonel'.
loader := MCPackageLoader new.
install := [ :def | | old |
    old := def actualClass compiledMethodAt: def selector ifAbsent: [ nil ].
    (old isNil or: [ old sourceCode withUnixLineEndings ~= def source withUnixLineEndings ])
        ifTrue: [ def actualClass compile: def source classified: def category ] ].
definitions := TonelParser parseString: (root / 'Rewire-Relay' / 'RwIntegrationVoiceUpload.class.st') contents.
(Smalltalk globals includesKey: #RwIntegrationVoiceUpload) ifFalse: [ definitions first loadWithLoader: loader ].
definitions allButFirst do: install.
"Older submit: implementations record every call in the private chat.
Leave sites that already separate program invocations untouched."
((RwRelay >> #submit:) sendsSelector: #noteInvocation:) ifFalse: [
    file := TonelParser parseString: (root / 'Rewire-Codex' / 'RwSession.class.st') contents.
    install value: (file detect: [ :def | def isMethodDefinition and: [ def selector = #remember:request: ] ]) ].
file := TonelParser parseString: (root / 'Rewire-Relay' / 'RwRelay.class.st') contents.
#(integrationVoiceMaxMillis integrationVoiceMaxBytes integrationVoiceTimeoutMillis integrationVoiceTextLimit
    integrationVoiceUpload: appendIntegrationVoice:to:offset: validateIntegrationVoice:) do: [ :selector |
    install value: (file detect: [ :def | def isMethodDefinition and: [ def selector = selector ] ]) ].
#(RwRowboatInvocation RwRowboatSession) do: [ :name |
    definitions := TonelParser parseString: (root / 'Rewire-Codex' / (name asString, '.class.st')) contents.
    (Smalltalk globals includesKey: name) ifFalse: [ definitions first loadWithLoader: loader ].
    definitions allButFirst do: install ].
"In-place upgrades can still have either of the former planning paths.
Retire only those adapter methods, leaving site-local extensions alone (2026-12-31)."
legacy := [ :class :selector :marker | | method |
    method := class compiledMethodAt: selector ifAbsent: [ nil ].
    (method notNil and: [ method sourceCode includesSubstring: marker ])
        ifTrue: [ class removeSelector: selector ] ].
legacy value: (Smalltalk globals at: #RwRowboatSession) value: #decideInSpace: value: 'selector: #planInRowboat:'.
legacy value: (Smalltalk globals at: #RwRowboatSession) class value: #ask:toPlan: value: 'selector: #planInRowboat:'.
legacy value: (Smalltalk globals at: #RwRowboatInvocation) value: #checkedPlan: value: 'order 要按发言顺序'.
"Do not reshape a running image or delete previously bound topic objects.
Retire the old entry points once process: dispatches to the published session."
legacy value: (Smalltalk globals at: #RwRowboatSession) value: #on: value: 'sourceSession := aSession'.
legacy value: (Smalltalk globals at: #RwRowboatSession) value: #answerInSpace: value: 'RwRowboatInvocation for: self'.
live := (RwMcpServer >> #browserRequest:secure:) sourceCode withUnixLineEndings.
(live includesSubstring: 'rowboat-agent-v1') ifFalse: [
    file := TonelParser parseString: (root / 'Rewire-MCP' / 'RwMcpServer.class.st') contents.
    entry := (file detect: [ :def | def isMethodDefinition and: [ def selector = #browserRequest:secure: ] ]) source withUnixLineEndings.
    anchor := '    (secure and: [ node and: [ (headers at: ''X-Rewire'' ifAbsent: [ '''' ]) = ''rowboat-directory-v1'' ] ])'.
    ((live substrings: String lf) occurrencesOf: anchor) = 1 ifFalse: [ self error: 'Directory route missing' ].
    fragment := entry copyFrom: (entry findString: (anchor copyReplaceAll: 'directory-v1' with: 'agent-v1'))
        to: (entry findString: anchor) - 1.
    RwMcpServer compile: (live copyReplaceAll: anchor with: fragment, anchor) classified: 'web' ].
"Keep local extensions to both chat handlers. Insert just the workspace
discovery comment where earlier images already explain the chat (2026-12-31)."
#(answerChat:using: answerMixed:using:) do: [ :selector | | method lines index |
    method := RwRelay >> selector.
    live := method sourceCode withUnixLineEndings.
    (live includesSubstring: 'guide: #workspace for: call') ifFalse: [
        entry := (file detect: [ :def | def isMethodDefinition and: [ def selector = selector ] ]) source.
        lines := entry lines.
        index := lines findFirst: [ :line | line includesSubstring: 'guide: #workspace for: call' ].
        anchor := (lines at: index - 1), String lf.
        (live includesSubstring: anchor) ifTrue: [
            fragment := anchor, (lines at: index), String lf.
            RwRelay compile: (live copyReplaceAll: anchor with: fragment) classified: method protocolName ] ] ].
'Rowboat connector installed'
