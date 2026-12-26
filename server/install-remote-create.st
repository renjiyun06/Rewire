"Load desktop host details and session creation without touching registrations, downloads or disk images."
| path selectors methods |
path := Smalltalk imageDirectory parent / 'server' / 'tonel' / 'Rewire-Relay' / 'RwRelay.class.st'.
selectors := #(addCreateBindingsTo:includeAgentVersions: addCreateBindingsTo: chatControlsFor:select:since:sending: desktopCreate:record: withExecution:).
methods := (TonelParser parseString: path contents) select: [ :d |
    d isMethodDefinition and: [ d className = 'RwRelay' and: [ selectors includes: d selector ] ] ].
(methods collect: #selector) asSet = selectors asSet ifFalse: [ self error: 'Missing session creation methods' ].
(RwRelay includesSelector: #createWebSession:owner:) ifFalse: [ self error: 'Requires web session creation' ].
methods do: [ :d |
    (RwRelay compiler source: d source; compile) selector = d selector
        ifFalse: [ self error: 'Invalid session creation method' ] ].
selectors do: [ :selector | | d |
    d := methods detect: [ :each | each selector = selector ].
    ((RwRelay includesSelector: selector) and: [
        (RwRelay >> selector) sourceCode withUnixLineEndings = d source withUnixLineEndings ])
        ifFalse: [ RwRelay compile: d source classified: d category ] ].
true
