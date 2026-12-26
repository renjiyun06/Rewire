"Run after install-unified-sessions.st. The same block can be rerun to check the
release or complete an interrupted installation. It never snapshots or starts a VM."
[:folder | | changes relay release expected bytes migrated artwork |
    relay := Rewire relay.
    ((Smalltalk globals includesKey: #RwNodeSession) or: [ (RwSession slotNames includes: #localKey) not ])
        ifTrue: [self error: 'Install unified sessions first'].
    (#('0.10.0' '0.11.0' '0.11.1' '0.12.0' '0.12.1' '0.12.2' '0.12.3' '0.12.4' '0.13.0' '0.13.1' '0.13.2' '0.13.3' '0.14.0' '0.15.0' '0.15.1' '0.16.0' '0.16.1' '0.16.2' '0.16.3' '0.16.4' '0.17.0' '0.18.0' '0.19.0' '0.19.1' '0.19.2' '0.19.3' '0.20.0' '0.20.1' '0.21.0' '0.21.1' '0.21.2' '0.21.3' '0.21.4' '0.21.5') includes: RwAgentExecutable version)
        ifFalse: [self error: 'Unexpected starting version'].
    expected := 'fda0047e8991353cbde907c641cc01c547a1a21b95995a329fb2ccbd2f346106'.
    release := folder / 'Rewire-Agent-v0.21.5-Windows-x64.exe'.
    bytes := release binaryReadStreamDo: [:s | s upToEnd].
    ((bytes size = 25949184 and: [(bytes first: 2) = #[77 90]]) and: [
        (SHA256 hashMessage: bytes) hex = expected ])
        ifFalse: [self error: 'Invalid release payload'].
    artwork := Dictionary new.
    {
        '42c-flow.png' -> '7ec779a32b615939addd05b6136bb7a4bf23e2d57cd23cce16cb8069509dd6f7'.
        'rewire-180.png' -> 'bf9bd7d6cb1e8ac1a32df746c4c2c2b0eec0b2705984c92a23b7d17fdef4994c'.
        'rewire-192.png' -> '44dff89700f3c11f0e8fe5836718f6c359b5a753d9780e4b6332b23314b53a5f'.
        'rewire-512.png' -> '2af234531a3408ab063d8cbd9d84144782e9208bd6128b588994770ab9949b0a'.
        'rewire-maskable-512.png' -> 'c6f5ecf66f728bb676e3dbc5e6ab9b4fcbc4bc88ef1120679c855031329a1051'
    } do: [:entry | | png |
        png := (folder / entry key) binaryReadStreamDo: [:s | s upToEnd].
        (SHA256 hashMessage: png) hex = entry value ifFalse: [self error: 'Invalid 42C asset'].
        artwork at: '/', entry key put: {'image/png'. png} ].
    changes := OrderedCollection new.
    #('RwSession' 'RwNode' 'RwRelay' 'RwHomePage' 'RwAgentExecutable' 'RwMcpServer' 'RwInvocation') do: [:name |
        (TonelParser parseString: (folder / (name, '.class.st')) contents) do: [:def |
            (def isMethodDefinition and: [ name ~= 'RwMcpServer' or: [ (#(#nodeMain:peer: #readRequestFrom:) includes: def selector) ] ]) ifTrue: [ | prior |
                def className asString = name ifFalse: [self error: 'Unexpected class'].
                prior := def actualClass compiledMethodAt: def selector ifAbsent: [nil].
                (prior isNil or: [prior sourceCode withUnixLineEndings trimBoth ~= def source withUnixLineEndings trimBoth])
                    ifTrue: [ changes add: def ] ] ] ].
    migrated := 0.
    (relay instVarNamed: 'lock') critical: [
        (relay instVarNamed: 'jobs') ifNotEmpty: [self error: 'Wait for current jobs before installation'].
        #('icon' 'appearanceVersion') do: [:name |
            (RwSession slotNames includes: name asSymbol) ifFalse: [ RwSession addInstVarNamed: name ] ].
        changes do: [:def |
            (def actualClass compiler source: def source; compile) selector = def selector
                ifFalse: [self error: 'Method validation failed'] ].
        changes do: [:def | def actualClass compile: def source classified: def protocol ].
        #(correctVoice:using: mixedInput:correction: continueMixed:corrections:) do: [ :sel |
            (RwRelay includesSelector: sel) ifTrue: [ RwRelay removeSelector: sel ] ].
        Rewire sessions do: [:session |
            (session instVarNamed: 'appearanceVersion') ifNil: [
                (session key = 'main' and: [session name = '主会话'])
                    ifTrue: [session instVarNamed: 'name' put: '会话 01'].
                session instVarNamed: 'icon' put: 'chat'; instVarNamed: 'appearanceVersion' put: 0.
                migrated := migrated + 1 ] ].
        RwHomePage propertyAt: #webResources put: (RwHomePage webResources copy
            addAll: artwork; yourself).
        RwAgentExecutable classPool at: #Payload put: bytes; at: #Checksum put: expected ].
    { changes size. migrated. RwAgentExecutable version. RwAgentExecutable digest } ]
