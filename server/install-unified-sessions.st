"Install the server-only session refactor on an idle 0.10.0 image. The input is a
private directory of Tonel files. No network calls, restart, snapshot or model work."
[:dir | | relay definitions changed registry migrated legacy |
    relay := Rewire relay.
    RwAgentExecutable version = '0.10.0' ifFalse: [ self error: 'Unexpected Rewire release' ].
    definitions := OrderedCollection new.
    #('RwSession' 'Rewire' 'RwNode' 'RwCall' 'RwRelay') do: [ :name |
        (TonelParser parseString: (dir / (name, '.class.st')) contents) do: [ :def |
            def isMethodDefinition ifTrue: [
                def className asString = name ifFalse: [ self error: 'Unexpected class' ].
                definitions add: def ] ] ].
    changed := definitions select: [ :def | | prior |
        prior := def actualClass compiledMethodAt: def selector ifAbsent: [ nil ].
        prior isNil or: [ prior sourceCode withUnixLineEndings trimBoth ~= def source withUnixLineEndings trimBoth ] ].
    migrated := 0.
    (relay instVarNamed: 'lock') critical: [ | members |
        (relay instVarNamed: 'jobs') ifNotEmpty: [ self error: 'Wait for current jobs before installation' ].
        members := (relay instVarNamed: 'nodes') values flatCollect: [ :n | n sessions ].
        (Rewire classPool at: #Guard) critical: [
            registry := Rewire classPool at: #Sessions.
            legacy := Smalltalk globals at: #RwNodeSession ifAbsent: [ nil ].
            legacy ifNotNil: [
                (legacy superclass == RwSession and: [ legacy subclasses isEmpty ])
                    ifFalse: [ self error: 'Unsupported session subclass' ] ].
            (members collect: #id) asSet size = members size
                ifFalse: [ self error: 'Duplicate session ids' ].
            members do: [ :session |
                registry at: session id ifPresent: [ :prior |
                    prior == session ifFalse: [ self error: 'Session id collision' ] ] ].
            #('homeNode' 'localKey' 'history' 'historyRevision' 'icon' 'appearanceVersion') do: [ :slot |
                (RwSession slotNames includes: slot asSymbol) ifFalse: [ RwSession addInstVarNamed: slot ] ].
            changed do: [ :def |
                (def actualClass compiler source: def source; compile) selector = def selector
                    ifFalse: [ self error: 'Invalid method' ] ].
            RwSession allInstancesDo: [ :s |
                (s instVarNamed: 'history') ifNil: [
                    s instVarNamed: 'history' put: OrderedCollection new;
                        instVarNamed: 'historyRevision' put: 0 ] ].
            legacy ifNotNil: [ | old fresh |
                old := legacy allInstances asArray.
                fresh := old collect: [ :s | | copy |
                    copy := RwSession basicNew.
                    #('id' 'name' 'threadId' 'lastCall' 'paused' 'controlVersion') do: [ :slot |
                        copy instVarNamed: slot put: (s instVarNamed: slot) ].
                    copy instVarNamed: 'homeNode' put: (s instVarNamed: 'node');
                        instVarNamed: 'localKey' put: (s instVarNamed: 'key');
                        instVarNamed: 'history' put: (s instVarNamed: 'turns');
                        instVarNamed: 'historyRevision' put: (s instVarNamed: 'revision').
                    copy ].
                migrated := old size.
                "Update every reference, including saved call objects and identity maps."
                old ifNotEmpty: [ old elementsForwardIdentityTo: fresh copyHash: true ] ].
            changed do: [ :def | def actualClass compile: def source classified: def protocol ].
            members do: [ :s | registry at: s id put: s ].
            legacy ifNotNil: [ legacy removeFromSystem ].
            { changed size. migrated. registry size } ] ] ]
