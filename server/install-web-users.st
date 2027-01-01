"Opt in to Web accounts. Load after the base Rewire classes, before Rewire start
on cold boot. Can also run live without replacing the relay or any node object."
| root tonel loader install methods access gateway entry current source anchor |
root := Smalltalk imageDirectory parent.
tonel := root / 'server' / 'tonel'.
loader := MCPackageLoader new.
install := [ :def | | behavior old |
    behavior := def actualClass.
    old := behavior compiledMethodAt: def selector ifAbsent: [ nil ].
    (old isNil or: [ old sourceCode withUnixLineEndings ~= def source withUnixLineEndings ])
        ifTrue: [ behavior compile: def source classified: def category ] ].
#(RwWebSodium RwWebUser RwSharedFileEntity RwSharedFiles RwWebAccess RwWebChats) do: [ :name | | definitions |
    definitions := TonelParser parseString: (tonel / 'Rewire-Web' / (name, '.class.st')) contents.
    (Smalltalk globals includesKey: name) ifFalse: [ definitions first loadWithLoader: loader ].
    definitions allButFirst do: install ].
methods := TonelParser parseString: (tonel / 'Rewire-Codex' / 'RwSession.class.st') contents.
install value: (methods detect: [ :def | def isMethodDefinition and: [def selector = #overviewExcept:] ]).
methods := TonelParser parseString: (tonel / 'Rewire-Relay' / 'RwRelay.class.st') contents.
methods do: [ :def |
    (def isMethodDefinition and: [ #(register:agent:from: addProjectsTo: requestProject:owner:viewer:peer:
        validProjectPage:for: forwardProject:producer: answerChat:using: answerMixed:using:
        ticketForSharedFile:call: consumeSharedTicket:from:) includes: def selector ])
        ifTrue: [ install value: def ] ].
access := (Smalltalk globals at: #RwWebAccess) new loadFrom: root.
access initializeOverview.
(Smalltalk globals at: #RwWebChats) installFrom: root.
methods := TonelParser parseString: (tonel / 'Rewire-Home' / 'RwHomePage.class.st') contents.
methods do: [ :def |
    (def isMethodDefinition and: [ #(chatLayout chatScript chatStyles script) includes: def selector ])
        ifTrue: [ install value: def ] ].
gateway := TonelParser parseString: (tonel / 'Rewire-MCP' / 'RwMcpServer.class.st') contents.
install value: (gateway detect: [ :def | def isMethodDefinition and: [ def selector = #rowboatDirectory:from: ] ]).
"Retain the site's explicit, authenticated node handlers in their original
position after peer, host and origin validation. Never create a new route."
entry := gateway detect: [ :def | def isMethodDefinition and: [ def selector = #browserRequest:secure: ] ].
source := entry source withUnixLineEndings.
current := (RwMcpServer >> #browserRequest:secure:) sourceCode withUnixLineEndings.
anchor := '    "Canvas uses its own credentialed service gateway'.
#('RwWeChatReader' 'RwLogseqService') do: [ :name | | from to first last |
    first := '    "Begin ', name, '"', String lf.
    last := '    "End ', name, '"', String lf.
    from := current findString: first.
    (from > 0 and: [ (source includesSubstring: first) not ]) ifTrue: [
        to := current findString: last startingAt: from.
        (to > from and: [ (source allRangesOfSubstring: anchor) size = 1 ])
            ifFalse: [ self error: 'Cannot preserve installed node handler ', name ].
        source := source copyReplaceAll: anchor with: (current copyFrom: from to: to + last size - 1), anchor ] ].
current = source ifFalse: [ RwMcpServer compile: source classified: entry category ].
methods := TonelParser parseString: (tonel / 'Rewire-Codex' / 'RwInvocation.class.st') contents.
methods do: [ :def |
    (def isMethodDefinition and: [ def category asString = 'shared files' ]) ifTrue: [ install value: def ] ].
RwMcpServer propertyAt: #webAccess put: access.
'Web accounts active'
