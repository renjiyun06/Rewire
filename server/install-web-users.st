"Opt in to Web accounts. Load after the base Rewire classes, before Rewire start
on cold boot. Can also run live without replacing the relay or any node object."
| root tonel loader install methods access gateway |
root := Smalltalk imageDirectory parent.
tonel := root / 'server' / 'tonel'.
loader := MCPackageLoader new.
install := [ :def | | behavior old |
    behavior := def actualClass.
    old := behavior compiledMethodAt: def selector ifAbsent: [ nil ].
    (old isNil or: [ old sourceCode withUnixLineEndings ~= def source withUnixLineEndings ])
        ifTrue: [ behavior compile: def source classified: def category ] ].
#(RwWebSodium RwWebUser RwWebAccess RwWebChats) do: [ :name | | definitions |
    definitions := TonelParser parseString: (tonel / 'Rewire-Web' / (name, '.class.st')) contents.
    (Smalltalk globals includesKey: name) ifFalse: [ definitions first loadWithLoader: loader ].
    definitions allButFirst do: install ].
access := (Smalltalk globals at: #RwWebAccess) new loadFrom: root.
(Smalltalk globals at: #RwWebChats) installFrom: root.
methods := TonelParser parseString: (tonel / 'Rewire-Home' / 'RwHomePage.class.st') contents.
methods do: [ :def |
    (def isMethodDefinition and: [ #(chatLayout chatScript chatStyles script) includes: def selector ])
        ifTrue: [ install value: def ] ].
gateway := TonelParser parseString: (tonel / 'Rewire-MCP' / 'RwMcpServer.class.st') contents.
#(rowboatDirectory:from: browserRequest:secure:) do: [ :selector |
    install value: (gateway detect: [ :def | def isMethodDefinition and: [ def selector = selector ] ]) ].
RwMcpServer propertyAt: #webAccess put: access.
'Web accounts active'
