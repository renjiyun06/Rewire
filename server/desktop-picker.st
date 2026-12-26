"Add the directory to authenticated agent traffic. The legacy sessions operation stays local."
| methods edits originals |
(RwRelay includesSelector: #webSessionsFor:select:since:sending:)
    ifFalse: [ self error: 'Install the shared session API first' ].
methods := {
    { RwRelay. #browse:record:. 'browse: data record: caller
    "The caller owns its registration, never the target. The relay Mutex is reentrant.
    Only the initial read defaults to this node. Creating is an explicit local operation."
    | target packet page key |
    target := data at: ''id'' ifAbsent: [ nil ].
    packet := data at: ''message'' ifAbsent: [ nil ].
    (data includesKey: ''create'') ifTrue: [
        ((data includesKey: ''id'') or: [ data includesKey: ''message'' ])
            ifTrue: [ ^ self reject: ''invalid-request'' ].
        key := data at: ''create''.
        (self validName: key) ifFalse: [ ^ self reject: ''invalid-name'' ].
        target := ((caller at: #node) session: key) id asString ].
    target ifNil: [
        ((data includesKey: ''id'') or: [ data includesKey: ''message'' ])
            ifTrue: [ ^ self reject: ''invalid-session'' ].
        target := (caller at: #node) mainSession id asString ].
    ((data includesKey: ''message'') and: [ packet isNil ])
        ifTrue: [ ^ self reject: ''invalid-message'' ].
    page := self webSessionsFor: (caller at: #peer) select: target
        since: (data at: ''revision'' ifAbsent: [ nil ]) sending: packet.
    page at: ''ok'' ifAbsentPut: [ true ].
    ^ page' }.
    { RwRelay. #process:agent:instance:op:peer:. 'process: data agent: agent instance: instance op: op peer: peer
    "Recheck ownership on each poll. An outstanding take must not survive an exit or upgrade."
    | current result |
    op = ''browse'' ifTrue: [ self expire ].
    current := online at: agent ifAbsent: [ ^ self reject: ''register'' ].
    ((current at: #peer) = peer and: [ (current at: #instance) = instance ])
        ifFalse: [ ^ self reject: ''register'' ].
    op = ''browse'' ifTrue: [ ^ self browse: data record: current ].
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
    ^ result' } }.
"Compile before changing the live classes. Skip already installed methods."
originals := OrderedCollection new.
edits := methods reject: [:entry | | current |
    current := entry first compiledMethodAt: entry second ifAbsent: [ nil ].
    current notNil and: [ current sourceCode withUnixLineEndings = entry third withUnixLineEndings ] ].
edits do: [:entry |
    (entry first compiler source: entry third; compile) selector = entry second
        ifFalse: [self error: 'Incorrect selector: ', entry second] ].
[ edits do: [:entry | | current |
    current := entry first compiledMethodAt: entry second ifAbsent: [nil].
    originals add: {entry first. entry second. current}.
    entry first compile: entry third classified: (current ifNil: ['node sessions'] ifNotNil: [current protocol name]) ]
] on: Error do: [:err |
    originals reverseDo: [:entry |
        entry third
            ifNil: [ (entry first includesSelector: entry second) ifTrue: [entry first removeSelector: entry second] ]
            ifNotNil: [:m | entry first compile: m sourceCode classified: m protocol name] ].
    err pass ].
edits size
