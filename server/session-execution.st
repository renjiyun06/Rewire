"Install under the relay lock. No work is interrupted. On a second load only changed methods compile."
[ :folder | | relay methods dispatch marker insertion edits originals |
    relay := Rewire relay.
    dispatch := (RwMcpServer >> #dispatch:) sourceCode withUnixLineEndings.
    marker := '    (#(''/node/main'' ''/node/sessions'') includes: request uri pathPrintString)'.
    insertion := '    (request method = #POST and: [(self class allowsExecutionFrom: peer) not])
        ifTrue: [^ self reply: nil status: 403].'.
    (dispatch includesSubstring: insertion) ifFalse: [
        (dispatch includesSubstring: marker) ifFalse: [self error: 'Check dispatch entry points'].
        dispatch := dispatch copyReplaceAll: marker with: insertion, String lf, marker].
    methods := {
    {RwRelay. #validExecutionToken:limit:. 'validExecutionToken: value limit: limit
    ^ value isString and: [(value size between: 1 and: limit) and: [
        value allSatisfy: [:c | c asciiValue < 128 and: [c isAlphaNumeric or: [''._-'' includes: c]]]]]'}.
    {RwRelay. #validCatalog:. 'validCatalog: options
    | seen |
    ((options isKindOf: SequenceableCollection) and: [options isString not and: [options size <= 128]]) ifFalse: [^ false].
    seen := Set new.
    options do: [:item | | name levels |
        ((item isKindOf: Dictionary) and: [item size = 3]) ifFalse: [^ false].
        name := item at: ''id'' ifAbsent: [^ false].
        ((self validExecutionToken: name limit: 96) and: [(seen includes: name) not]) ifFalse: [^ false].
        seen add: name.
        levels := item at: ''efforts'' ifAbsent: [^ false].
        ((levels isKindOf: SequenceableCollection) and: [levels isString not and: [
            (levels size between: 1 and: 24) and: [levels asSet size = levels size and: [
            levels allSatisfy: [:level | self validExecutionToken: level limit: 32]]]]]) ifFalse: [^ false].
        (#(true false) includes: (item at: ''fast'' ifAbsent: [nil])) ifFalse: [^ false]].
    ^ true'}.
    {RwRelay. #validSettings:. 'validSettings: settings
    ((settings isKindOf: Dictionary) and: [settings size = 3]) ifFalse: [^ false].
    ^ (self validExecutionToken: (settings at: ''model'' ifAbsent: [nil]) limit: 96) and: [
       (self validExecutionToken: (settings at: ''effort'' ifAbsent: [nil]) limit: 32) and: [
        #(true false) includes: (settings at: ''fast'' ifAbsent: [nil])]]'}.
    {RwRelay. #permitsSettings:on:. 'permitsSettings: settings on: record
    (self validSettings: settings) ifFalse: [^ false].
    ^ (record at: #models ifAbsent: [#()]) anySatisfy: [:item |
        (item at: ''id'') = (settings at: ''model'') and: [
        ((item at: ''efforts'') includes: (settings at: ''effort'')) and: [
        (settings at: ''fast'') not or: [item at: ''fast'']]]]'}.
    {RwRelay. #defaultExecution. 'defaultExecution
    ^ {''model'' -> ''gpt-6.3-astra''. ''effort'' -> ''high''. ''fast'' -> false} asDictionary'}.
    {RwRelay. #executionFile:slot:. 'executionFile: sessionId slot: slot
    "Do not use arbitrary names as paths. IDs of program and node sessions are distinct."
    ^ Smalltalk imageDirectory parent / ''node-data'' / ''execution'' /
        ((SHA256 hashMessage: sessionId asString utf8Encoded) hex, ''-'', slot asString, ''.json'')'}.
    {RwRelay. #readExecution:. 'readExecution: sessionId
    "The transcript and thread generations are independent of settings."
    | best found |
    found := false.
    0 to: 1 do: [:slot | | file profile |
        file := self executionFile: sessionId slot: slot.
        file exists ifTrue: [
            found := true.
            profile := [STONJSON fromString: file contents] on: Error do: [:err | nil].
            ((profile isKindOf: Dictionary) and: [
             (profile at: ''id'' ifAbsent: [nil]) = sessionId asString and: [
             (profile at: ''serial'' ifAbsent: [nil]) isInteger and: [
             (profile at: ''serial'') > (best ifNil: [0] ifNotNil: [best at: ''serial'']) and: [
             self validSettings: (profile at: ''current'' ifAbsent: [nil])]]]]) ifTrue: [best := profile]]].
    best ifNotNil: [^ best].
    found ifTrue: [self error: ''Unreadable Rewire session settings''].
    ^ {''id'' -> sessionId asString. ''serial'' -> 0. ''current'' -> self defaultExecution} asDictionary'}.
    {RwRelay. #executionFor:on:. 'executionFor: sessionId on: record
    "Only use under the relay mutex. Cache ends with the registration."
    ^ (record at: #profiles ifAbsentPut: [Dictionary new])
        at: sessionId asString ifAbsentPut: [self readExecution: sessionId]'}.
    {RwRelay. #storeExecution:for:on:. 'storeExecution: settings for: sessionId on: record
    | profile serial file next tmp |
    profile := self executionFor: sessionId on: record.
    serial := (profile at: ''serial'') + 1.
    next := {''id'' -> sessionId asString. ''serial'' -> serial. ''current'' -> settings copy} asDictionary.
    file := self executionFile: sessionId slot: (serial \\ 2).
    file parent ensureCreateDirectory.
    tmp := file parent / (file basename, ''.new'').
    tmp binaryWriteStreamDo: [:s | s truncate. s nextPutAll: (STONJSON toString: next) utf8Encoded].
    file ensureDelete.
    tmp renameTo: file basename.
    (record at: #profiles) at: sessionId asString put: next'}.
    {RwRelay. #recordForSessionId:. 'recordForSessionId: target
    ^ online detect: [:r | (r at: #node) sessions anySatisfy: [:s | s id asString = target]] ifNone: [nil]'}.
    {RwRelay. #withExecution:. 'withExecution: page
    | view record state options |
    view := page at: ''view'' ifAbsent: [nil].
    view ifNil: [^ page].
    record := self recordForSessionId: (view at: ''id'').
    record ifNil: [^ page].
    options := record at: #models ifAbsent: [#()].
    options ifEmpty: [^ page].
    state := [self executionFor: (view at: ''id'') on: record] on: Error do: [:err | ^ self reject: ''storage''].
    view at: ''execution'' put: {''current'' -> (state at: ''current'') copy.
        ''serial'' -> (state at: ''serial''). ''options'' -> options} asDictionary.
    ^ page'}.
    {RwRelay. #configure:record:. 'configure: data record: caller
    "The target may be remote. Never create, send a message, or change a running lease here."
    | target record binding settings |
    ((caller includesKey: #models) and: [(data includesKey: ''message'') not and: [(data includesKey: ''create'') not]])
        ifFalse: [^ self reject: ''invalid-request''].
    target := data at: ''id'' ifAbsent: [^ self reject: ''invalid-session''].
    record := self recordForSessionId: target.
    record ifNil: [^ self reject: ''missing''].
    binding := (record at: #binding), ''/'', target.
    (data at: ''binding'' ifAbsent: [nil]) = binding ifFalse: [^ self reject: ''reconnected''].
    (record at: #ready) ifFalse: [^ self reject: ''not-ready''].
    (record includesKey: #models) ifFalse: [^ self reject: ''upgrade-required''].
    settings := data at: ''settings'' ifAbsent: [nil].
    (self permitsSettings: settings on: record) ifFalse: [^ self reject: ''invalid-profile''].
    [ | before |
      before := self executionFor: target on: record.
      (data at: ''serial'' ifAbsent: [nil]) = (before at: ''serial'')
        ifFalse: [^ self reject: ''stale-profile''].
      self storeExecution: settings for: target on: record ]
        on: Error do: [:err | ^ self reject: ''storage''].
    ^ self browse: {''id'' -> target} asDictionary record: caller'}.
    {RwRelay. #process:agent:instance:op:peer:. 'process: data agent: agent instance: instance op: op peer: peer
    "Recheck ownership on each poll. An outstanding take must not survive an exit or upgrade."
    | current result |
    (#(''browse'' ''configure'') includes: op) ifTrue: [ self expire ].
    current := online detect: [ :entry | (entry at: #instance) = instance ]
        ifNone: [ ^ self reject: ''register'' ].
    ((current at: #peer) = peer and: [ (current at: #name) = agent ])
        ifFalse: [ ^ self reject: ''register'' ].
    op = ''browse'' ifTrue: [ ^ self browse: data record: current ].
    op = ''configure'' ifTrue: [ ^ self configure: data record: current ].
    op = ''sessions'' ifTrue: [ ^ self desktopPage: data record: current ].
    op = ''leave'' ifTrue: [
        (self busy: (current at: #nodeId)) ifTrue: [ ^ self reject: ''busy'' ].
        self detachNode: current.
        online removeKey: (current at: #nodeId).
        ^ { ''ok'' -> true } asDictionary ].
    op = ''take'' ifTrue: [
        current at: #last put: Time millisecondClockValue.
        (current at: #ready) ifFalse: [ ^ nil ].
        ^ self takeFor: (current at: #nodeId) ].
    (#(''beat'' ''started'' ''done'' ''fail'') includes: op) ifFalse: [ ^ self reject: ''invalid-op'' ].
    result := self update: data agent: (current at: #nodeId) op: op.
    (result at: ''ok'') ifTrue: [ current at: #last put: Time millisecondClockValue ].
    ^ result'}.
    {RwRelay. #register:agent:from:. 'register: data agent: agent from: peer
    "Called under the relay lock. Peer is always from Zinc. Instance is a process generation, not a credential."
    | machine instance version current node nodeId options |
    (data includesKey: ''executionVersion'') ifTrue: [
        (data at: ''executionVersion'') = 1 ifFalse: [^ self reject: ''upgrade-required''].
        options := data at: ''models'' ifAbsent: [nil].
        ((self validCatalog: options) and: [(data at: ''ready'' ifAbsent: [false]) == options notEmpty])
            ifFalse: [^ self reject: ''invalid-profile'']].
    machine := data at: ''machine'' ifAbsent: [ nil ].
    instance := data at: ''instance'' ifAbsent: [ nil ].
    version := data at: ''version'' ifAbsent: [ nil ].
    ((self validName: machine) and: [ machine size = 64 and: [
        (self validName: instance) and: [ instance size = 32 and: [
        version isString and: [ (version size between: 5 and: 20) and: [
        (version allSatisfy: [ :ch | ch isDigit or: [ ch = $. ] ]) and: [
        (version splitOn: $.) size = 3 ] ] ] ] ] ] ])
        ifFalse: [ ^ self reject: ''invalid-client'' ].
    (data at: ''protocol'' ifAbsent: [ nil ]) = ''object-v1'' ifFalse: [ ^ self reject: ''upgrade-required'' ].
    self expire.
    current := online detect: [ :entry | (entry at: #instance) = instance ] ifNone: [ nil ].
    current ifNotNil: [
        ((current at: #name) = agent and: [ (current at: #machine) = machine and: [
        (current at: #version) = version ] ]) ifFalse: [ ^ self reject: ''already-connected'' ] ].
    (online values anySatisfy: [ :other | other ~~ current and: [
        (other at: #peer) = peer or: [ (other at: #machine) = machine ] ] ])
        ifTrue: [ ^ self reject: ''already-connected'' ].
    current ifNil: [
        node := nodes at: machine ifAbsentPut: [ RwNode new initializeMachine: machine ].
        nodeId := node nodeId.
        (online includesKey: nodeId) ifTrue: [ ^ self reject: ''already-connected'' ].
        (self busy: nodeId) ifTrue: [ ^ self reject: ''busy'' ].
        current := { #instance -> instance. #machine -> machine. #version -> version.
            #name -> agent. #binding -> UUID new asString.
            #node -> node. #nodeId -> nodeId } asDictionary.
        online at: nodeId put: current ].
    current at: #peer put: peer; at: #last put: Time millisecondClockValue;
        at: #ready put: ((data at: ''ready'' ifAbsent: [ false ]) == true).
    options ifNotNil: [
        current at: #models put: options deepCopy.
        ^ { ''ok'' -> true. ''protocol'' -> ''object-v1''. ''executionVersion'' -> 1 } asDictionary ].
    ^ { ''ok'' -> true. ''protocol'' -> ''object-v1'' } asDictionary'}.
    {RwRelay. #takeFor:. 'takeFor: nodeId
    "Called under the relay lock. Consider the first job of each session only.
    A lease covers launch, execution and shutdown, even after the object returned."
    | seen record settings packet |
    record := online at: nodeId ifAbsent: [ ^ nil ].
    (record at: #ready) ifFalse: [ ^ nil ].
    seen := Set new.
    jobs do: [ :job | | call |
        call := job at: #call.
        ((job at: #nodeId) = nodeId and: [ (seen includes: call session id) not ]) ifTrue: [
            seen add: call session id.
            ((job includesKey: #lease) not and: [
                call caller notNil and: [ call isDone not and: [ call cancelRequested not ] ] ])
                ifTrue: [
                    "Freeze the selection for this lease. The notification remains only a request id."
                    settings := nil.
                    (record includesKey: #models) ifTrue: [
                        settings := [(self executionFor: call session id on: record) at: ''current'']
                            on: Error do: [:err | call fail: ''Cannot read session settings''. ^ nil].
                        (self permitsSettings: settings on: record) ifFalse: [
                            call fail: ''目标代理不支持当前配置，请在会话设置中重新选择模型、思考强度或 Fast''. ^ nil]].
                    job at: #lease put: UUID new asString; at: #heartbeat put: Time millisecondClockValue.
                    call agent: (record at: #name).
                    call transition: #connecting.
                    packet := { ''ok'' -> true. ''call'' -> call envelope. ''lease'' -> (job at: #lease) } asDictionary.
                    settings ifNotNil: [packet at: ''execution'' put: settings copy].
                    ^ packet ] ] ].
    ^ nil'}.
    {RwRelay. #browse:record:. 'browse: data record: caller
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
    (caller includesKey: #models) ifTrue: [^ self withExecution: page].
    ^ page'}.
    {RwMcpServer class. #allowsExecutionFrom:. 'allowsExecutionFrom: peer
    "Only the socket peer from Zinc is considered. A missing or unreadable file grants nothing."
    | file peers |
    (self allowsPeer: peer) ifFalse: [^ false].
    file := Smalltalk imageDirectory parent / ''node-data'' / ''execution-peers.json''.
    peers := [STONJSON fromString: file contents] on: Error do: [:err | ^ false].
    ^ (peers isKindOf: SequenceableCollection) and: [peers isString not and: [peers includes: peer]]'}.
    {RwMcpServer. #dispatch:. dispatch} }.
    edits := methods reject: [:item | | old |
        old := item first compiledMethodAt: item second ifAbsent: [nil].
        old notNil and: [old sourceCode withUnixLineEndings = item third withUnixLineEndings]].
    edits do: [:item |
        (item first compiler source: item third; compile) selector = item second
            ifFalse: [self error: 'Incorrect selector ', item second]].
    originals := OrderedCollection new.
    (relay instVarNamed: 'lock') critical: [
        (relay instVarNamed: 'jobs') ifNotEmpty: [self error: 'Wait for all sessions to drain'].
        [ edits do: [:item | | old |
            old := item first compiledMethodAt: item second ifAbsent: [nil].
            originals add: {item first. item second. old}.
            item first compile: item third classified: (old ifNil: ['execution settings'] ifNotNil: [old protocol name])].
        ] on: Error do: [:err |
            originals reverseDo: [:item |
                item third ifNil: [(item first includesSelector: item second) ifTrue: [item first removeSelector: item second]]
                    ifNotNil: [:m | item first compile: m sourceCode classified: m protocol name]].
            err pass]].
    edits size ]
