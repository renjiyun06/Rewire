"Load desktop and browser controls after install-remote-activity.st."
| path selectors methods |
path := Smalltalk imageDirectory parent / 'server' / 'tonel' / 'Rewire-Relay' / 'RwRelay.class.st'.
selectors := #(addCreateBindingsTo:includeAgentVersions: addCreateBindingsTo:
    writableWebPeer: webActivity:from:session: webHost:from:session: markCancellable:
    chatControlsFor:select:since:sending: desktopCreate:record: withExecution:).
methods := (TonelParser parseString: path contents) select: [ :d |
    d isMethodDefinition and: [ d className = 'RwRelay' and: [ selectors includes: d selector ] ] ].
(methods collect: #selector) asSet = selectors asSet ifFalse: [ self error: 'Missing session creation methods' ].
(RwRelay includesSelector: #createWebSession:owner:) ifFalse: [ self error: 'Requires web session creation' ].
(RwRelay includesSelector: #cancelCurrent:for:) ifFalse: [ self error: 'Run install-remote-activity.st first' ].
methods do: [ :d |
    (RwRelay compiler source: d source; compile) selector = d selector
        ifFalse: [ self error: 'Invalid session creation method' ] ].
selectors do: [ :selector | | d |
    d := methods detect: [ :each | each selector = selector ].
    ((RwRelay includesSelector: selector) and: [
        (RwRelay >> selector) sourceCode withUnixLineEndings = d source withUnixLineEndings ])
        ifFalse: [ RwRelay compile: d source classified: d category ] ].
true
