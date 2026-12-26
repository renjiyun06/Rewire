"Install on a drained relay. Keep live connections, browser bindings, existing nodes and sessions.
The same installer runs before opening the listener on cold start."
[:folder |
| methods edits originals script relay guard install |
script := (folder / 'web-chat.js') contents withUnixLineEndings trimRight.
methods := {
    { RwHomePage class. #chatScript. 'chatScript', String lf, '    ^ ', script printString }.
    { RwNode. #nodeId. 'nodeId
    "Opaque and stable across agent renames. Reuse the public main session identifier."
    ^ self mainSession id asString' }.
    { Rewire class. #nodesForAgent:. 'nodesForAgent: name
    ^ self relay nodesForAgent: name' }.
    { Rewire class. #nodeForId:. 'nodeForId: nodeId
    ^ self relay nodeForId: nodeId' }.
    { Rewire class. #route:toNode:. 'route: sessionId toNode: node
    ^ self relay route: (self session: sessionId) toNode: node' }.
    { RwRelay. #initialize. 'initialize
    super initialize.
    routes := self loadProgramRoutes.
    nodes := Dictionary new.
    jobs := OrderedCollection new.
    self restart' }.
    { RwRelay. #register:agent:from:. 'register: data agent: agent from: peer
    "Called under the relay lock. Peer is always from Zinc. Instance is a process generation, not a credential."
    | machine instance version current node nodeId |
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
    ^ { ''ok'' -> true. ''protocol'' -> ''object-v1'' } asDictionary' }.
    { RwRelay. #process:agent:instance:op:peer:. 'process: data agent: agent instance: instance op: op peer: peer
    "Recheck ownership on each poll. An outstanding take must not survive an exit or upgrade."
    | current result |
    op = ''browse'' ifTrue: [ self expire ].
    current := online detect: [ :entry | (entry at: #instance) = instance ]
        ifNone: [ ^ self reject: ''register'' ].
    ((current at: #peer) = peer and: [ (current at: #name) = agent ])
        ifFalse: [ ^ self reject: ''register'' ].
    op = ''browse'' ifTrue: [ ^ self browse: data record: current ].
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
    ^ result' }.
    { RwRelay. #busy:. 'busy: nodeId
    ^ jobs anySatisfy: [ :j | (j at: #nodeId) = nodeId and: [ j includesKey: #lease ] ]' }.
    { RwRelay. #takeFor:. 'takeFor: nodeId
    "Called under the relay lock. Consider the first job of each session only.
    A lease covers launch, execution and shutdown, even after the object returned."
    | seen record |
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
                    job at: #lease put: UUID new asString; at: #heartbeat put: Time millisecondClockValue.
                    call agent: (record at: #name).
                    call transition: #connecting.
                    ^ { ''ok'' -> true. ''call'' -> call envelope. ''lease'' -> (job at: #lease) } asDictionary ] ] ].
    ^ nil' }.
    { RwRelay. #update:agent:op:. 'update: data agent: nodeId op: op
    "The agent owns transport liveness, never the business result."
    | job call body |
    job := jobs detect: [ :j | (j at: #call) id = (data at: ''id'' ifAbsent: [ nil ]) ] ifNone: [ nil ].
    (job isNil or: [ (job at: #nodeId) ~= nodeId or: [
        (job includesKey: #lease) not or: [ (job at: #lease) ~= (data at: ''lease'' ifAbsent: [ nil ]) ] ] ])
        ifTrue: [ ^ { ''ok'' -> false } asDictionary ].
    call := job at: #call.
    call cancelRequested ifTrue: [ call cancelled ].
    (call isDone and: [ (job includesKey: #returned) not or: [job includesKey: #expired] ]) ifTrue: [
        "Reject heartbeats so the worker stops. Do not let a follow-up run
        on its thread until shutdown is acknowledged or the lease expires."
        (#(''done'' ''fail'') includes: op) ifTrue: [ jobs remove: job ].
        ^ { ''ok'' -> false } asDictionary ].
    job at: #heartbeat put: Time millisecondClockValue.
    op = ''beat'' ifTrue: [ ^ { ''ok'' -> true } asDictionary ].
    op = ''started'' ifTrue: [
        call state == #connecting ifFalse: [ ^ self reject: ''invalid-state'' ].
        call session bindThread: (data at: ''thread'').
        call turnId: (data at: ''turn'').
        call transition: #running.
        ^ { ''ok'' -> true } asDictionary ].
    (#(''done'' ''fail'') includes: op) ifFalse: [ ^ self reject: ''invalid-op'' ].
    (job includesKey: #returned) ifTrue: [
        jobs remove: job.
        ^ { ''ok'' -> true } asDictionary ].
    body := op = ''done''
        ifTrue: [ ''Executor ended without returning an object via rewire_eval'' ]
        ifFalse: [ data at: ''text'' ifAbsent: [ ''Executor failed'' ] ].
    (body isString and: [ body size <= 200000 ]) ifFalse: [ self error: ''Invalid failure'' ].
    call fail: body.
    jobs remove: job.
    ^ { ''ok'' -> (op = ''fail'') } asDictionary' }.
    { RwRelay. #enqueue:on:request:. 'enqueue: call on: record request: requestId
    "Under the relay lock. A node session cannot be routed to another machine."
    (record at: #node) == call session node ifFalse: [ self error: ''Wrong node'' ].
    (record at: #ready) ifFalse: [ self error: ''Executor not ready'' ].
    call session isPending ifTrue: [ self error: ''Node session busy'' ].
    jobs size >= 128 ifTrue: [ self error: ''Relay queue full'' ].
    call owner: self.
    call agent: (record at: #name).
    call session remember: call request: requestId.
    jobs add: { #call -> call. #nodeId -> (record at: #nodeId). #queued -> Time millisecondClockValue } asDictionary.
    ^ call' }.
    { RwRelay. #detachNode:. 'detachNode: record
    "End unclaimed interactive work on disconnect. Program jobs stay pinned to their node."
    jobs copy do: [ :job | | call |
        call := job at: #call.
        ((call session isKindOf: RwNodeSession) and: [ call session node == (record at: #node) ])
            ifTrue: [ call fail: ''Node disconnected''. jobs remove: job ] ]' }.
    { RwRelay. #submit:. 'submit: call
    | nodeId |
    (call isKindOf: RwInvocation) ifFalse: [ self error: ''Use a session to submit a message'' ].
    call owner: self.
    ^ lock critical: [
        (call session isKindOf: RwNodeSession) ifTrue: [
            | record |
            self expire.
            record := online detect: [ :entry | (entry at: #node) == call session node ]
                ifNone: [ self error: ''Node not connected'' ].
            ^ self enqueue: call on: record request: call id ].
        (self validName: call session id) ifFalse: [ self error: ''Invalid session name'' ].
        ((call session id beginsWith: ''node_'') and: [ call session id size = 61 ])
            ifTrue: [ self error: ''Use nodeForId: to address a node session'' ].
        jobs size >= 128 ifTrue: [ self error: ''Relay queue full'' ].
        nodeId := routes at: call session id ifAbsent: [ self error: ''No route for session'' ].
        online at: nodeId ifPresent: [ :item |
            call agent: (item at: #name).
            (item at: #ready) ifFalse: [ self error: ''Agent connected but Codex is not ready'' ] ].
        jobs add: { #call -> call. #nodeId -> nodeId. #queued -> Time millisecondClockValue } asDictionary.
        call session remember: call.
        call ]' }.
    { RwRelay. #mainForPeer:since:sending:. 'mainForPeer: peer since: known sending: packet
    "Only the socket peer selects the node. The binding rejects stale tabs after reconnection."
    ^ lock critical: [ | record session version result issue |
        self expire.
        record := online detect: [ :item | (item at: #peer) = peer ] ifNone: [ nil ].
        record ifNil: [ ^ { ''connected'' -> false } asDictionary ].
        session := (record at: #node) mainSession.
        packet ifNotNil: [
            issue := self sendMain: packet session: session record: record.
            issue ifNotNil: [ ^ self reject: issue ] ].
        version := (record at: #binding), ''-'', session revision asString.
        result := { ''connected'' -> true. ''agent'' -> (record at: #name).
          ''binding'' -> (record at: #binding). ''revision'' -> version.
          ''ready'' -> (record at: #ready). ''busy'' -> (self busy: (record at: #nodeId)).
          ''pending'' -> session isPending. ''stored'' -> session isStored } asDictionary.
        version ~= known ifTrue: [ result at: ''turns'' put: session turns ].
        result ]' }.
    { RwRelay. #statusForPeer:. 'statusForPeer: peer
    "Only return the agent behind this browser''s peer address."
    ^ lock critical: [ | record |
        self expire.
        record := online detect: [ :item | (item at: #peer) = peer ] ifNone: [ nil ].
        record ifNil: [ { ''connected'' -> false } asDictionary ] ifNotNil: [
            { ''connected'' -> true. ''agent'' -> (record at: #name). ''version'' -> (record at: #version).
              ''ready'' -> (record at: #ready). ''busy'' -> (self busy: (record at: #nodeId)) } asDictionary ] ]' }.
    { RwRelay. #webGroupsFor:. 'webGroupsFor: peer
    "Called under the relay lock. Expose no device ids, thread ids or agent credentials."
    | entries |
    entries := online values asArray sorted: [ :a :b | (a at: #name) = (b at: #name)
        ifTrue: [ (a at: #nodeId) < (b at: #nodeId) ]
        ifFalse: [ (a at: #name) < (b at: #name) ] ].
    ^ entries collect: [ :record | | sessions |
        sessions := (record at: #node) sessions sorted: [ :a :b |
            a key = ''main'' or: [ b key ~= ''main'' and: [ a key < b key ] ] ].
        { ''agent'' -> (record at: #name). ''local'' -> ((record at: #peer) = peer).
          ''ready'' -> (record at: #ready).
          ''sessions'' -> (sessions collect: [ :each |
             { ''id'' -> each id asString. ''name'' -> each name. ''main'' -> (each key = ''main'').
               ''pending'' -> each isPending } asDictionary ]) } asDictionary ]' }.
    { RwRelay. #status. 'status
    ^ lock critical: [
        self expire.
        { ''online'' -> (online values collect: [ :record | record at: #name ]) asArray sorted.
          ''onlineNodes'' -> (online keys asArray sorted collect: [ :nodeId |
              { ''id'' -> nodeId. ''agent'' -> ((online at: nodeId) at: #name) } asDictionary ]).
          ''routes'' -> routes copy.
          ''pending'' -> (jobs collect: [ :job | | c |
              c := job at: #call. { c session id. c agent. c id. c state } ]) asArray } asDictionary ]' }.
    { RwRelay. #nodeForId:. 'nodeForId: nodeId
    ^ lock critical: [
        self expire.
        (online at: nodeId ifAbsent: [ self error: ''Node not connected'' ]) at: #node ]' }.
    { RwRelay. #nodesForAgent:. 'nodesForAgent: agent
    "Names are display labels. Return every online match in stable order."
    ^ lock critical: [
        self expire.
        ((online values select: [ :record | (record at: #name) = agent ])
            collect: [ :record | record at: #node ]) asArray sorted: [ :a :b | a nodeId < b nodeId ] ]' }.
    { RwRelay. #nodeForAgent:. 'nodeForAgent: agent
    "Compatibility for callers that know the connected display name is unambiguous."
    | matches |
    matches := self nodesForAgent: agent.
    matches ifEmpty: [ self error: ''Node not connected'' ].
    matches size = 1 ifFalse: [ self error: ''Ambiguous agent name. Use nodesForAgent: and nodeForId:'' ].
    ^ matches first' }.
    { RwRelay. #route:to:. 'route: session to: agent
    "Resolve once, then store the node identifier only."
    (self validName: agent) ifFalse: [ self error: ''Invalid agent name'' ].
    ^ lock critical: [ self route: session toNode: (self nodeForAgent: agent) ]' }.
    { RwRelay. #route:toNode:. 'route: session toNode: aNode
    | nodeId next |
    ^ lock critical: [
        ((self validName: session id) and: [ (session isKindOf: RwNodeSession) not ])
            ifFalse: [ self error: ''Expected a program session'' ].
        (nodes values includes: aNode) ifFalse: [ self error: ''Unknown node'' ].
        (jobs anySatisfy: [ :job | (job at: #call) session id = session id ])
            ifTrue: [ self error: ''A call is pending for this session'' ].
        nodeId := aNode nodeId.
        (routes at: session id ifAbsent: [ nil ]) = nodeId ifTrue: [ ^ nodeId ].
        session threadId ifNotNil: [ self error: ''Session already bound to a local Codex thread'' ].
        next := routes copy at: session id put: nodeId; yourself.
        self storeProgramRoutes: next.
        routes := next.
        nodeId ]' }.
    { RwRelay. #programRoutesFile. 'programRoutesFile
    ^ Smalltalk imageDirectory parent / ''node-data'' / ''program-routes.json''' }.
    { RwRelay. #loadProgramRoutes. 'loadProgramRoutes
    "Never assign an unbound session to the first node that connects."
    | file data result |
    file := self programRoutesFile.
    file exists ifFalse: [ file := file parent / (file basename, ''.previous'') ].
    file exists ifFalse: [ ^ Dictionary new ].
    data := STONJSON fromString: file contents.
    (data isKindOf: Dictionary) ifFalse: [ self error: ''Invalid program route table'' ].
    result := Dictionary new.
    data keysAndValuesDo: [ :key :nodeId |
        ((self validName: key) and: [ (self validName: nodeId) and: [
          nodeId size = 61 and: [ nodeId beginsWith: ''node_'' ] ] ])
            ifFalse: [ self error: ''Invalid program route'' ].
        result at: key asSymbol put: nodeId ].
    ^ result' }.
    { RwRelay. #storeProgramRoutes:. 'storeProgramRoutes: table
    "Write the replacement fully before rotating the previous table. Called under the relay lock."
    | file previous temporary data |
    file := self programRoutesFile.
    file parent ensureCreateDirectory.
    previous := file parent / (file basename, ''.previous'').
    temporary := file parent / (file basename, ''.new'').
    data := Dictionary new.
    table keysAndValuesDo: [ :key :nodeId | data at: key asString put: nodeId ].
    temporary binaryWriteStreamDo: [ :s | s truncate. s nextPutAll: (STONJSON toString: data) utf8Encoded ].
    file exists ifTrue: [
        previous ensureDelete.
        (file parent / file basename) renameTo: previous basename ].
    temporary renameTo: file basename' }.
    { RwRelay. #adoptNodeRouting. 'adoptNodeRouting
    "Install under the existing lock. Preserve the node objects and live browser bindings.
    A cold pre-upgrade image has no live owners. Ignore its default A and read the pinned routes."
    | indexed pinned |
    jobs ifNotEmpty: [ self error: ''Wait until the relay drains before upgrading'' ].
    indexed := Dictionary new.
    online valuesDo: [ :record | | key |
        key := (record at: #node) nodeId.
        (indexed includesKey: key) ifTrue: [ self error: ''Duplicate device registration'' ].
        indexed at: key put: (record copy at: #nodeId put: key; yourself) ].
    pinned := self loadProgramRoutes.
    online ifNotEmpty: [
        routes keysAndValuesDo: [ :session :prior | | key |
            key := (online values allSatisfy: [ :entry | entry includesKey: #nodeId ])
                ifTrue: [ prior ]
                ifFalse: [ ((online at: prior ifAbsent: [ self error: ''Cannot identify previous route owner'' ]) at: #node) nodeId ].
            (pinned at: session ifAbsent: [ key ]) = key ifFalse: [ self error: ''Route owner changed'' ].
            pinned at: session put: key ].
        pinned = self loadProgramRoutes ifFalse: [ self storeProgramRoutes: pinned ] ].
    online := indexed.
    routes := pinned' } }.
edits := methods reject: [ :entry | | current |
    current := entry first compiledMethodAt: entry second ifAbsent: [ nil ].
    current notNil and: [ current sourceCode withUnixLineEndings = entry third withUnixLineEndings ] ].
edits do: [ :entry |
    (entry first compiler source: entry third; compile) selector = entry second
        ifFalse: [ self error: 'Wrong selector: ', entry second ] ].
relay := Rewire classPool at: #Client.
guard := relay ifNil: [ Mutex new ] ifNotNil: [ relay instVarNamed: 'lock' ].
install := [ | oldOnline oldRoutes |
    relay ifNotNil: [
        (relay instVarNamed: 'jobs') ifNotEmpty: [ self error: 'Relay busy. Retry when idle' ].
        oldOnline := relay instVarNamed: 'online'.
        oldRoutes := relay instVarNamed: 'routes' ].
    originals := OrderedCollection new.
    [
        edits do: [ :entry | | current |
            current := entry first compiledMethodAt: entry second ifAbsent: [ nil ].
            originals add: { entry first. entry second. current }.
            entry first compile: entry third classified:
                (current ifNil: [ 'node routing' ] ifNotNil: [ current protocol name ]) ].
        relay ifNotNil: [ relay adoptNodeRouting ].
        edits size
    ] on: Error do: [ :err |
        relay ifNotNil: [
            relay instVarNamed: 'online' put: oldOnline.
            relay instVarNamed: 'routes' put: oldRoutes ].
        originals reverseDo: [ :entry |
            entry third
                ifNil: [ (entry first includesSelector: entry second) ifTrue: [ entry first removeSelector: entry second ] ]
                ifNotNil: [ :method | entry first compile: method sourceCode classified: method protocol name ] ].
        err pass ] ].
guard critical: install ]
