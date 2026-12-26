"Apply the session scheduler patch only when the relay has drained."
[ | relay edits originals |
    relay := Rewire relay.
    edits := {
        { RwRelay. #takeFor:. 'takeFor: agent
    "Called under the relay lock. Consider the first job of each session only.
    A lease covers launch, execution and shutdown, even after the object returned."
    | seen |
    seen := Set new.
    jobs do: [ :job | | call |
        call := job at: #call.
        (call agent = agent and: [ (seen includes: call session id) not ]) ifTrue: [
            seen add: call session id.
            ((job includesKey: #lease) not and: [
                call caller notNil and: [ call isDone not and: [ call cancelRequested not ] ] ])
                ifTrue: [
                    job at: #lease put: UUID new asString; at: #heartbeat put: Time millisecondClockValue.
                    call transition: #connecting.
                    ^ { ''ok'' -> true. ''call'' -> call envelope. ''lease'' -> (job at: #lease) } asDictionary ] ] ].
    ^ nil' }.
        { RwRelay. #expire. 'expire
    "End the business call promptly. A leased session is released by worker shutdown or heartbeat loss."
    online keys do: [ :id |
        ((Time millisecondsSince: ((online at: id) at: #last)) > 15000 and: [ (self busy: id) not ])
            ifTrue: [ self detachNode: (online at: id). online removeKey: id ] ].
    jobs copy do: [ :job | | c overdue lost |
        c := job at: #call.
        overdue := (Time millisecondsSince: (job at: #queued)) > 1800000.
        lost := (job includesKey: #heartbeat) and: [
            (Time millisecondsSince: (job at: #heartbeat)) > 45000 ].
        overdue ifTrue: [ job at: #expired put: true ].
        c isDone ifFalse: [
            c cancelRequested ifTrue: [ c cancelled ].
            overdue ifTrue: [ c fail: ''Rewire deadline exceeded'' ].
            lost ifTrue: [ c fail: ''Agent disconnected. Check before retrying.'' ] ].
        (lost or: [ c isDone and: [ (job includesKey: #lease) not ] ])
            ifTrue: [ jobs remove: job ] ]' }.
        { RwRelay. #update:agent:op:. 'update: data agent: agent op: op
    "The agent owns transport liveness, never the business result."
    | job call body |
    job := jobs detect: [ :j | (j at: #call) id = (data at: ''id'' ifAbsent: [ nil ]) ] ifNone: [ nil ].
    (job isNil or: [ (job at: #call) agent ~= agent or: [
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
        { RwRelay. #isOnlineFor:. 'isOnlineFor: session
    "Online means the session has a connected, ready execution environment."
    ^ lock critical: [ | entry |
        self expire.
        entry := (session isKindOf: RwNodeSession)
            ifTrue: [online detect: [:record | (record at: #node) == session node] ifNone: [nil]]
            ifFalse: [online at: (routes at: session id ifAbsent: [nil]) ifAbsent: [nil]].
        entry notNil and: [entry at: #ready] ]' }.
        { RwRelay. #isIdleFor:. 'isIdleFor: session
    "Count the queue and the last worker''s shutdown, even if an answer is already available."
    ^ lock critical: [
        self expire.
        (jobs anySatisfy: [:job | (job at: #call) session id = session id]) not ]' }.
        { RwSession. #isOnline. 'isOnline
    ^ self invocationRelay isOnlineFor: self' }.
        { RwSession. #isIdle. 'isIdle
    ^ self invocationRelay isIdleFor: self' } }.
    edits do: [ :edit | edit third ifNotNil: [
        (edit first compiler source: edit third; compile) selector = edit second
            ifFalse: [ self error: 'Unexpected selector' ] ] ].
    (relay instVarNamed: 'lock') critical: [
        (relay instVarNamed: 'jobs') ifNotEmpty: [self error: 'Wait for all sessions to drain'].
        originals := edits collect: [:edit | edit first compiledMethodAt: edit second ifAbsent: [nil]].
        [ edits with: originals do: [ :edit :prior | | cls sel body |
            cls := edit first. sel := edit second. body := edit third.
            body
                ifNil: [prior ifNotNil: [cls removeSelector: sel]]
                ifNotNil: [
                    (prior isNil or: [prior sourceCode ~= body]) ifTrue: [
                        cls compile: body classified: (prior ifNil: ['session status'] ifNotNil: [prior protocol name]) ] ] ] ]
        on: Error do: [ :ex |
            edits with: originals do: [:edit :prior |
                prior
                    ifNil: [(edit first includesSelector: edit second) ifTrue: [edit first removeSelector: edit second]]
                    ifNotNil: [edit first compile: prior sourceCode classified: prior protocol name] ].
            ex pass ] ].
    true ] value
