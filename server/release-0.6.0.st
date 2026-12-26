"Install the relay and matching Windows download between registrations."
[:folder | | relay file sha oldVersion originals source |
    ((RwSession includesSelector: #doesNotUnderstand:) and: [RwRelay includesSelector: #resolve:with:error:])
        ifFalse: [self error: 'Install object-v1 first'].
    (#('0.5.1' '0.6.0') includes: RwAgentExecutable version)
        ifFalse: [self error: 'Check current release'].
    file := folder / 'Rewire-Agent-v0.6.0-Windows-x64.exe'.
    sha := 'ac5258a2ddefbb49045dc1d01873575bb1345d6c4bfb01a05026f91a18ab843b'.
    file size = 22845440 ifFalse: [self error: 'Incorrect executable length'].
    source := (folder / 'session-dispatch.st') contents.
    relay := Rewire relay.
    (relay instVarNamed: 'lock') critical: [
        (relay instVarNamed: 'jobs') ifNotEmpty: [self error: 'Wait for sessions to drain'].
        (relay instVarNamed: 'online') ifNotEmpty: [self error: 'Exit connected agents first'].
        oldVersion := (RwAgentExecutable class >> #version) sourceCode.
        originals := {RwRelay -> #(takeFor: expire update:agent:op: isOnlineFor: isIdleFor:).
            RwSession -> #(isOnline isIdle)} flatCollect: [:pair |
                pair value collect: [:sel | {pair key. sel. pair key compiledMethodAt: sel ifAbsent: [nil]}]].
        [
            Smalltalk compiler evaluate: source.
            (RwAgentExecutable version = '0.6.0' and: [ RwAgentExecutable digest = sha ]) ifFalse: [
                RwAgentExecutable class compile: 'version
    ^ ''0.6.0''' classified: 'release'.
                RwAgentExecutable installFrom: file expecting: sha ]
        ] on: Error do: [:ex |
            originals do: [:item |
                item third
                    ifNil: [(item first includesSelector: item second) ifTrue: [item first removeSelector: item second]]
                    ifNotNil: [:m | item first compile: m sourceCode classified: m protocol name] ].
            RwAgentExecutable class compile: oldVersion classified: 'release'.
            ex pass ] ].
    { RwAgentExecutable version. RwAgentExecutable path. RwAgentExecutable sizeLabel. RwAgentExecutable digest } ]
