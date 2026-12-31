"Optional Rowboat adapter. Preserve any site-local handlers such as Logseq
when enabling the adapter in an already running image (2026-12-30)."
| root definitions loader file live anchor fragment entry legacy |
root := Smalltalk imageDirectory parent / 'server' / 'tonel'.
loader := MCPackageLoader new.
#(RwRowboatInvocation RwRowboatSession) do: [ :name |
    definitions := TonelParser parseString: (root / 'Rewire-Codex' / (name asString, '.class.st')) contents.
    (Smalltalk globals includesKey: name) ifFalse: [ definitions first loadWithLoader: loader ].
    definitions allButFirst do: [ :def | | old |
        old := def actualClass compiledMethodAt: def selector ifAbsent: [ nil ].
        (old isNil or: [ old sourceCode withUnixLineEndings ~= def source withUnixLineEndings ])
            ifTrue: [ def actualClass compile: def source classified: def category ] ] ].
"Older running images also have the per-call planner on the topic wrapper.
Remove only our old entry point after loading its replacement (2026-12-31)."
legacy := (Smalltalk globals at: #RwRowboatSession) compiledMethodAt: #decideInSpace: ifAbsent: [ nil ].
(legacy notNil and: [ legacy sourceCode includesSubstring: 'selector: #planInRowboat:' ])
    ifTrue: [ legacy methodClass removeSelector: legacy selector ].
live := (RwMcpServer >> #browserRequest:secure:) sourceCode withUnixLineEndings.
(live includesSubstring: 'rowboat-agent-v1') ifFalse: [
    file := TonelParser parseString: (root / 'Rewire-MCP' / 'RwMcpServer.class.st') contents.
    entry := (file detect: [ :def | def isMethodDefinition and: [ def selector = #browserRequest:secure: ] ]) source withUnixLineEndings.
    anchor := '    (secure and: [ node and: [ (headers at: ''X-Rewire'' ifAbsent: [ '''' ]) = ''rowboat-directory-v1'' ] ])'.
    ((live substrings: String lf) occurrencesOf: anchor) = 1 ifFalse: [ self error: 'Directory route missing' ].
    fragment := entry copyFrom: (entry findString: (anchor copyReplaceAll: 'directory-v1' with: 'agent-v1'))
        to: (entry findString: anchor) - 1.
    RwMcpServer compile: (live copyReplaceAll: anchor with: fragment, anchor) classified: 'web' ].
'Rowboat connector installed'
