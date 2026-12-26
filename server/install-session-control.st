"Pass a staging directory containing the changed Tonel files. Install into an existing
Rewire image. Never start, stop or snapshot the VM here. The caller owns the rollout."
[:folder | | changes relay release expected bytes |
    relay := Rewire relay.
    expected := '4bda98ff7c76f0a8e3f068cd74307c0dedd22198e5ae21240388dd408d5f458c'.
    release := folder / 'Rewire-Agent-v0.10.0-Windows-x64.exe'.
    (folder / 'RwAgentExecutable.class.st') exists = release exists
        ifFalse: [self error: 'Stage the release class and executable together'].
    release exists ifTrue: [
        (#('0.9.8' '0.10.0') includes: RwAgentExecutable version)
            ifFalse: [self error: 'Unexpected starting version'].
        bytes := release binaryReadStreamDo: [:s | s upToEnd].
        ((bytes size = 23186432 and: [(bytes first: 2) = #[77 90]]) and: [
            (SHA256 hashMessage: bytes) hex = expected ])
            ifFalse: [self error: 'Invalid release payload'] ].
    changes := OrderedCollection new.
    #('RwSession' 'RwNode' 'RwNodeSession' 'RwRelay' 'RwHomePage' 'RwAgentExecutable') do: [:name |
        | file |
        file := folder / (name, '.class.st').
        file exists ifTrue: [
            (TonelParser parseString: file contents) do: [:def |
                def isMethodDefinition ifTrue: [
                    | prior |
                    def className asString = name ifFalse: [self error: 'Unexpected class'].
                    prior := def actualClass compiledMethodAt: def selector ifAbsent: [nil].
                    (prior isNil or: [prior sourceCode withUnixLineEndings trimBoth ~= def source withUnixLineEndings trimBoth])
                        ifTrue: [ changes add: def ] ] ] ] ].
    (relay instVarNamed: 'lock') critical: [
        (relay instVarNamed: 'jobs') ifNotEmpty: [self error: 'Wait for current jobs before installation'].
        #('paused' 'controlVersion') do: [:name |
            (RwSession slotNames includes: name asSymbol) ifFalse: [ RwSession addInstVarNamed: name ] ].
        (RwNode slotNames includes: #displayName) ifFalse: [RwNode addInstVarNamed: 'displayName'].
        changes do: [:def |
            (def actualClass compiler source: def source; compile) selector = def selector
                ifFalse: [self error: 'Method validation failed'] ].
        changes do: [:def | def actualClass compile: def source classified: def protocol ].
        bytes ifNotNil: [
            "Publish exactly the bytes verified before entering the relay lock."
            RwAgentExecutable classPool at: #Payload put: bytes; at: #Checksum put: expected ].
        (relay instVarNamed: 'online') valuesDo: [:entry | (entry at: #node) displayName: (entry at: #name) ] ].
    changes size ]
