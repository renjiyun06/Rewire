"Upgrade only the direct HTTP listener and registration path. Safe to run
before startup or on a running relay. No restart, snapshot or session changes."
| path methods changes previous active |
path := Smalltalk imageDirectory parent / 'server' / 'tonel' / 'Rewire-MCP' / 'RwMcpServer.class.st'.
methods := (TonelParser parseString: path contents) select: [ :each |
    each isMethodDefinition and: [ each actualClass == RwMcpServer ] ].
changes := OrderedCollection new.
#(configureReceiveBuffer: readRequestFrom: installReader start dispatch:) do: [ :selector | | def old |
    def := methods detect: [ :each | each selector = selector ].
    old := RwMcpServer compiledMethodAt: selector ifAbsent: [ nil ].
    (old isNil or: [ old sourceCode withUnixLineEndings ~= def source withUnixLineEndings ]) ifTrue: [
        (RwMcpServer compiler source: def source; compile) selector = selector
            ifFalse: [ self error: 'Invalid method: ', selector ].
        changes add: def ] ].
previous := OrderedCollection new.
active := RwMcpServer classPool at: #Active.
[ changes do: [ :def |
    previous add: { def selector. RwMcpServer compiledMethodAt: def selector ifAbsent: [ nil ] }.
    RwMcpServer compile: def source classified: def category ].
  (active notNil and: [ active isListening ]) ifTrue: [ active installReader ] ]
    on: Error do: [ :error |
        previous reverseDo: [ :entry |
            entry second
                ifNil: [ (RwMcpServer includesSelector: entry first) ifTrue: [ RwMcpServer removeSelector: entry first ] ]
                ifNotNil: [ :old | RwMcpServer compile: old sourceCode classified: old protocol name ] ].
        error pass ].
changes collect: #selector
