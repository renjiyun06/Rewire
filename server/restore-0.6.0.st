"Restore the previous desktop route and download. Retain web selection and all session history."
[:folder | | bytes digest relay |
    RwAgentExecutable version = '0.7.0' ifFalse: [self error: 'Check current release'].
    bytes := (folder parent / 'r17' / 'Rewire-Agent-v0.6.0-Windows-x64.exe') binaryReadStreamDo: [:s | s upToEnd].
    digest := 'ac5258a2ddefbb49045dc1d01873575bb1345d6c4bfb01a05026f91a18ab843b'.
    (SHA256 hashMessage: bytes) hex = digest ifFalse: [self error: 'Incorrect previous release'].
    relay := Rewire relay.
    (relay instVarNamed: 'lock') critical: [
        (relay instVarNamed: 'jobs') ifNotEmpty: [self error: 'Wait for sessions to drain'].
        (relay instVarNamed: 'online') ifNotEmpty: [self error: 'Exit connected agents first'].
        RwRelay compile: 'process: data agent: agent instance: instance op: op peer: peer
    "Recheck ownership on each poll. An outstanding take must not survive an exit or upgrade."
    | current result |
    current := online at: agent ifAbsent: [ ^ self reject: ''register'' ].
    ((current at: #peer) = peer and: [ (current at: #instance) = instance ])
        ifFalse: [ ^ self reject: ''register'' ].
    op = ''sessions'' ifTrue: [ ^ self desktopPage: data record: current ].
    op = ''leave'' ifTrue: [
        (self busy: agent) ifTrue: [ ^ self reject: ''busy'' ].
        self detachNode: current.
        online removeKey: agent.
        ^ { ''ok'' -> true } asDictionary ].
    op = ''take'' ifTrue: [
        current at: #last put: Time millisecondClockValue.
        (current at: #ready) ifFalse: [ ^ nil ].
        ^ self takeFor: agent ].
    (#(''beat'' ''started'' ''done'' ''fail'') includes: op) ifFalse: [ ^ self reject: ''invalid-op'' ].
    result := self update: data agent: agent op: op.
    (result at: ''ok'') ifTrue: [ current at: #last put: Time millisecondClockValue ].
    ^ result' classified: 'node sessions'.
        (RwRelay includesSelector: #browse:record:) ifTrue: [RwRelay removeSelector: #browse:record:].
        RwAgentExecutable class compile: 'version
    ^ ''0.6.0''' classified: 'release'.
        RwAgentExecutable classPool at: #Payload put: bytes; at: #Checksum put: digest ].
    {RwAgentExecutable version. RwAgentExecutable digest} ]