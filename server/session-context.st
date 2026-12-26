"Read static resources once on install. The live image serves all requests without disk I/O."
[:folder :upgrade |
| methods originals edits resource baseline |
resource := [:key :file | | body |
    body := (folder / file) contents withUnixLineEndings trimRight.
    "Older offline snapshots have no separate theme hook. Supply the neutral homepage colors in their existing CSS slot."
    (key == #chatStyles and: [ ((RwHomePage class >> #html) sourceCode includesSubstring: 'self homePalette') not ])
        ifTrue: [ body := body, String lf, '.brand,.brand svg:not(.art){color:#101010}
@media(max-width:660px){.art .wiring{transform:translateX(-28px)}}
body:not(:has(#session:target, #glossary:target)){
  --ink:#171717;--blue:#111;--muted:#606060;--line:#e6e6e6;
  :focus-visible{outline-color:#555}
  nav,.health,.actions button,aside label,.endpoint input{color:#444}
  .health,#local-name:not(:empty){border-color:#d6d6d6}
  .presence{color:#595959;background:#f3f3f3}
  .presence i{background:#fff;box-shadow:inset 0 0 0 1px #777}
  .presence[data-state="online"]{color:#252525;background:#f3f3f3}
  .presence[data-state="online"] i{background:#181818;box-shadow:none}
  .presence[data-state="error"]{color:#161616;background:#e6e6e6}
  .presence[data-state="error"] i{background:#fff;box-shadow:0 0 0 2px #222}
  #entry{background:#fff;border-color:#ddd;box-shadow:0 4px 16px #00000005}
  #entry .room-icon{background:#f3f3f3}
  .hero{background:linear-gradient(112deg,#f8f8f8,#f5f5f5);box-shadow:inset 0 0 0 1px #e6e6e6}
  .meta b,h1{color:var(--blue)}
  .meta b::after{background:#ccc}
  .intro p,#entry p,details p,li p,.warning{color:#505050}
  .primary{box-shadow:0 3px 7px #0001}
  .actions button:hover,.endpoint button:hover,.health:hover{color:var(--blue)}
  .primary:hover{background:#393939;color:white}
  .meta,.filter select,.filter svg:not(.art),.version,.checksum,.note,.endpoint button,footer,summary time,summary svg:not(.art){color:#646464}
  .news .tag{color:#444;background:#f0f0f0}
  aside{background:#fafafa;border-color:var(--line)}
  .endpoint{border-color:#dedede;box-shadow:none}
  .endpoint button:hover,dialog button,.warning{background:#eee}
  .slash{color:#bcbcbc}
  dialog{box-shadow:0 30px 80px #0003}
  dialog::backdrop{background:#1117}
  #toast:not(:empty){background:#171717}
}' ].
    key asString, String lf, '    ^ ', body printString ].
methods := {
    { RwNodeSession. #contextBinding:. 'contextBinding: base
    "Reject a stale tab''s POST even after the new thread has run. Do not expose either thread id."
    turns reverseDo: [ :item |
        (item at: ''contextAfter'' ifAbsent: [ false ]) ifTrue: [
            ^ base, ''/'', (item at: ''id'') asString ] ].
    ^ base' }.
    { RwNodeSession. #hasContext. 'hasContext
    ^ threadId notNil and: [ turns notEmpty and: [
        (turns last at: ''contextAfter'' ifAbsent: [ false ]) not ] ]' }.
    { RwNodeSession. #beginNewContext. 'beginNewContext
    "Called under the relay lock after all leases have drained. The divider and nil
    thread are one alternating-file snapshot. Never append a synthetic invocation."
    | previous oldRevision |
    self isStored ifFalse: [ ^ ''storage'' ].
    self hasContext ifFalse: [ ^ ''no-context'' ].
    previous := threadId.
    oldRevision := revision.
    turns last at: ''contextAfter'' put: true.
    threadId := nil.
    self persist.
    stored ifTrue: [ ^ nil ].
    threadId := previous.
    turns last removeKey: ''contextAfter''.
    revision := oldRevision.
    stored := true.
    ^ ''storage''' }.
    { RwRelay. #contextIdle:. 'contextIdle: session
    "Under lock after expire. Returned results can still have a live worker."
    ^ session isPending not and: [
        (jobs anySatisfy: [ :job | (job at: #call) session id = session id ]) not ]' }.
    { RwRelay. #beginContext:for:record:binding:. 'beginContext: packet for: session record: record binding: binding
    (packet size = 3 and: [ packet includesKey: ''revision'' ]) ifFalse: [ ^ ''invalid-message'' ].
    (packet at: ''binding'' ifAbsent: [ nil ]) = binding ifFalse: [ ^ ''reconnected'' ].
    (record at: #ready) ifFalse: [ ^ ''not-ready'' ].
    (self contextIdle: session) ifFalse: [ ^ ''busy'' ].
    (packet at: ''revision'') = (binding, ''/'', session revision asString)
        ifFalse: [ ^ ''stale-context'' ].
    ^ session beginNewContext' }.
    { RwRelay. #desktopContext:record:. 'desktopContext: data record: caller
    "Require the explicit target, and never fall back to the local main session."
    | packet page |
    (data keys asSet = #(''agent'' ''instance'' ''op'' ''id'' ''binding'' ''revision'') asSet)
        ifFalse: [ ^ self reject: ''invalid-request'' ].
    packet := { ''op'' -> ''new-context''. ''binding'' -> (data at: ''binding'').
        ''revision'' -> (data at: ''revision'') } asDictionary.
    page := self webSessionsFor: (caller at: #peer) select: (data at: ''id'') since: nil sending: packet.
    page at: ''ok'' ifAbsentPut: [ true ].
    ^ self withExecution: page' }.
    { RwRelay. #configure:record:. 'configure: data record: caller
    "The target may be remote. Never create, send a message, or change a running lease here."
    | target record binding settings |
    ((caller includesKey: #models) and: [(data includesKey: ''message'') not and: [(data includesKey: ''create'') not]])
        ifFalse: [^ self reject: ''invalid-request''].
    target := data at: ''id'' ifAbsent: [^ self reject: ''invalid-session''].
    record := self recordForSessionId: target.
    record ifNil: [^ self reject: ''missing''].
    binding := ((record at: #node) sessions detect: [ :s | s id asString = target ])
        contextBinding: (record at: #binding), ''/'', target.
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
    ^ self browse: {''id'' -> target} asDictionary record: caller' }.
    { RwRelay. #mainForPeer:since:sending:. 'mainForPeer: peer since: known sending: packet
    "Only the socket peer selects the node. The binding rejects stale tabs after reconnection."
    ^ lock critical: [ | record session version result issue |
        self expire.
        record := online detect: [ :item | (item at: #peer) = peer ] ifNone: [ nil ].
        record ifNil: [ ^ { ''connected'' -> false } asDictionary ].
        session := (record at: #node) mainSession.
        record := record copy at: #binding put: (session contextBinding: (record at: #binding)); yourself.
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
    { RwRelay. #browse:record:. 'browse: data record: caller
    "The caller owns its registration, never the target. The relay Mutex is reentrant.
    Only the initial read defaults to this node. Creating is an explicit local operation."
    | target packet page key |
    target := data at: ''id'' ifAbsent: [ nil ].
    packet := data at: ''message'' ifAbsent: [ nil ].
    (packet notNil and: [ (packet isKindOf: Dictionary) not or: [ packet includesKey: ''op'' ] ])
        ifTrue: [ ^ self reject: ''invalid-message'' ].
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
    ^ page' }.
    { RwRelay. #webSessionsFor:select:since:sending:. 'webSessionsFor: peer select: selectedId since: known sending: packet
    "The trusted LAN browser picks a node session by its stable id, never by display name.
    Directory reads return no transcript. Never create a session or fall back on a miss."
    ^ lock critical: [ | selected record view binding version result issue force |
        self expire.
        selectedId ifNotNil: [
            (selectedId isString and: [ selectedId size = 61 and: [ selectedId beginsWith: ''node_'' ] ])
                ifFalse: [ ^ self reject: ''invalid-session'' ].
            record := online detect: [ :entry |
                selected := (entry at: #node) sessions
                    detect: [ :each | each id asString = selectedId ] ifNone: [ nil ].
                selected notNil ] ifNone: [ nil ] ].
        record ifNil: [ packet ifNotNil: [ ^ self reject: ''missing'' ] ] ifNotNil: [
            "Scope a browser submission to both this registration and this session.
            Reuse the desktop queue, nonce check and ready checks with a scoped binding."
            binding := selected contextBinding: (record at: #binding), ''/'', selectedId.
            packet ifNotNil: [
                (packet isKindOf: Dictionary) ifFalse: [ ^ self reject: ''invalid-message'' ].
                (packet at: ''op'' ifAbsent: [ nil ]) = ''new-context''
                    ifTrue: [
                        issue := self beginContext: packet for: selected record: record binding: binding.
                        issue ifNil: [
                            binding := selected contextBinding: (record at: #binding), ''/'', selectedId.
                            force := true ] ]
                    ifFalse: [
                        issue := self sendMain: packet session: selected
                            record: (record copy at: #binding put: binding; yourself) ].
                issue ifNotNil: [ ^ self reject: issue ] ].
            version := binding, ''/'', selected revision asString.
            view := { ''id'' -> selectedId. ''binding'' -> binding. ''revision'' -> version.
                ''pending'' -> selected isPending. ''stored'' -> selected isStored } asDictionary.
            view at: ''canStartContext'' put: ((record at: #ready) and: [
                selected isStored and: [ selected hasContext and: [ self contextIdle: selected ] ] ]).
            (force == true or: [ version ~= known ]) ifTrue: [ view at: ''turns'' put: selected turns ] ].
        result := { ''groups'' -> (self webGroupsFor: peer). ''view'' -> view } asDictionary.
        result ]' }.
    { RwRelay. #process:agent:instance:op:peer:. 'process: data agent: agent instance: instance op: op peer: peer
    "Recheck ownership on each poll. An outstanding take must not survive an exit or upgrade."
    | current result |
    (#(''browse'' ''configure'' ''new-context'') includes: op) ifTrue: [ self expire ].
    current := online detect: [ :entry | (entry at: #instance) = instance ]
        ifNone: [ ^ self reject: ''register'' ].
    ((current at: #peer) = peer and: [ (current at: #name) = agent ])
        ifFalse: [ ^ self reject: ''register'' ].
    op = ''browse'' ifTrue: [ ^ self browse: data record: current ].
    op = ''new-context'' ifTrue: [ ^ self desktopContext: data record: current ].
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
    ^ result' }.
    { RwHomePage class. #chatLayout. (resource value: #chatLayout value: 'web-chat.html') }.
    { RwHomePage class. #chatStyles. (resource value: #chatStyles value: 'web-chat.css') }.
    { RwHomePage class. #chatScript. (resource value: #chatScript value: 'web-chat.js') } }.
"Keep a source-level rollback for the currently running image, including its theme."
baseline := RwRelay propertyAt: #beforeContext097 ifAbsent: [ nil ].
upgrade ifTrue: [
    baseline ifNil: [
        baseline := methods collect: [ :entry |
            { entry first. entry second. (entry first compiledMethodAt: entry second ifAbsent: [nil])
                ifNotNil: [ :m | m sourceCode ] } ].
        RwRelay propertyAt: #beforeContext097 put: baseline ] ]
ifFalse: [
    baseline ifNil: [ self error: 'Missing context rollback' ].
    methods := baseline reversed ].
"Compile before changing the live classes. Skip already installed methods."
originals := OrderedCollection new.
edits := methods reject: [:entry | | current |
    current := entry first compiledMethodAt: entry second ifAbsent: [ nil ].
    (current ifNotNil: [ current sourceCode withUnixLineEndings ]) = (entry third ifNotNil: [:source | source withUnixLineEndings]) ].
edits do: [:entry |
    entry third ifNotNil: [ (entry first compiler source: entry third; compile) selector = entry second
        ifFalse: [self error: 'Incorrect selector: ', entry second] ] ].
[ edits do: [:entry | | current |
    current := entry first compiledMethodAt: entry second ifAbsent: [nil].
    originals add: {entry first. entry second. current}.
    entry third ifNil: [entry first removeSelector: entry second] ifNotNil: [:source |
        entry first compile: source classified: (current ifNil: ['session context'] ifNotNil: [current protocol name]) ] ]
] on: Error do: [:err |
    originals reverseDo: [:entry |
        entry third
            ifNil: [ (entry first includesSelector: entry second) ifTrue: [entry first removeSelector: entry second] ]
            ifNotNil: [:m | entry first compile: m sourceCode classified: m protocol name] ].
    err pass ].
edits size ]
