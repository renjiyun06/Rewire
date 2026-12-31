"Offline only. A simulated object-v1 node receives work without calling a model."
| machine peer base relay guard owner server token send request dispatch report poll answer plan job data sourceKey |
((Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image') and: [ RwMcpServer status = 'Rewire MCP stopped' ])
    ifFalse: [ self error: 'Isolated image required' ].
guard := [ :ok :msg | ok ifFalse: [ self error: msg ] ].
relay := Rewire relay.
guard value: relay directoryEntries isEmpty value: 'Expected empty directory'.
machine := (UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-).
peer := ZnNetworkingUtils ipAddressToString: RwMcpServer bindingAddress.
base := { 'op'->'hello'. 'agent'->'A'. 'machine'->machine.
    'instance'->(UUID new asString copyWithout: $-). 'version'->'0.36.2'. 'ready'->true. 'protocol'->'object-v1' } asDictionary.
guard value: ((relay handle: base from: peer) at: 'ok') value: 'Registration'.
owner := (relay nodeForAgent: 'A') mainSession.
server := RwMcpServer new.
token := (UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-).
(Smalltalk imageDirectory / 'web' / 'rowboat-connector.sha256') writeStreamDo: [ :s |
    s nextPutAll: (SHA256 hashMessage: token utf8Encoded) hex ].
sourceKey := owner id asString.
data := { 'spaceId' -> 'space1'. 'threadRootId' -> 'topic1'. 'agentId' -> 'member1'.
    'discussion' -> { 'kind' -> 'discussion'. 'title' -> 'AI对数学的影响' } asDictionary.
    'historyViews' -> #('details' 'topics' 'deliveries' 'thread' 'message' 'inspect').
    'rowboatTools' -> { 'count' -> 101 } asDictionary.
    'kind' -> 'shared'. 'teammates' -> {
        { 'id' -> 'member2'. 'name' -> 'Reviewer' } asDictionary.
        { 'id' -> 'member3'. 'name' -> 'Reviewer' } asDictionary }.
    'request' -> '请检查这段文字' } asDictionary.
request := { 'id' -> 'ABC01'. 'sessionId' -> sourceKey. 'input' -> data } asDictionary.
send := [ :action :credential | | req |
    req := ZnRequest post: 'https://', RwMcpServer browserAuthority, '/node/sessions'.
    req headers at: 'Host' put: RwMcpServer browserAuthority;
        at: ZnConstants remoteAddressHeader put: peer;
        at: 'X-Rewire' put: 'rowboat-agent-v1';
        at: 'X-Rowboat-Connector' put: credential.
    request at: 'op' put: action.
    req entity: (ZnEntity json: (STONJSON toString: request)).
    server browserRequest: req secure: true ].
dispatch := [ :op | | response |
    response := send value: op value: token.
    response statusLine code = 200 ifFalse: [ relay sessionCritical: [ RwRowboatSession process: request ].
        self error: 'HTTP rejected' ].
    STONJSON fromString: response contents ].
poll := [ :op | (dispatch value: op) at: 'state' ].
report := [ :item :action :thread | | packet |
    packet := base copy at: 'op' put: action; at: 'id' put: ((item at: 'call') at: 'id');
        at: 'lease' put: (item at: 'lease'); at: 'turn' put: 'turn'; at: 'thread' put: thread; yourself.
    (relay handle: packet from: peer) at: 'ok' ].
answer := [ :expected :actual | | call read query packet first latest deliver |
    guard value: (poll value: 'start') = 'queued' value: 'Not queued'.
    guard value: (poll value: 'start') = 'queued' value: 'Retry'.
    job := relay sessionCritical: [ relay takeFor: owner node nodeId ].
    guard value: ((job at: 'call') at: 'thread') = expected value: 'Incorrect execution context'.
    guard value: (report value: job value: 'started' value: actual) value: 'Start'.
    call := Rewire call: ((job at: 'call') at: 'id').
    guard value: (poll value: 'poll') = 'working' value: 'Status'.
    guard value: (call textExpected not and: [ call asynchronous ]) value: 'Wrong reply type'.
    guard value: call session ~~ owner value: 'A public answer ran on the host thread'.
    guard value: (call message selector = #replyInRowboat: and: [call caller method selector = #answerInSpace:])
        value: 'Call protocol'.
    guard value: ((STONJSON fromString: call message arguments first) at: 'request') = '请检查这段文字' value: 'Encoding'.
    guard value: (((STONJSON fromString: call message arguments first) at: 'discussion') at: 'title') = 'AI对数学的影响' value: 'Discussion title missing'.
    "The same check runs for fresh and resumed threads, including a stale
    directory supplied on the second start (2026-12-31)."
    [ | input directory topics pages guide response |
        input := STONJSON fromString: call message arguments first.
        directory := input at: 'rowboatGuides'.
        topics := directory at: 'topics'.
        guard value: (directory at: 'example') = 'RwRowboatSession guide: #handoff for: call' value: 'Missing guide lookup'.
        guard value: (call caller method sourceCode includesSubstring: 'rowboatGuides') value: 'No discovery instruction'.
        guard value: (input at: 'rowboatTools') = (data at: 'rowboatTools') value: 'Changed tool summary'.
        guard value: (topics keys asSet = #('handoff' 'deliveries' 'history' 'messages' 'files' 'tasks' 'calendar' 'tools') asSet)
            value: 'Wrong guide directory'.
        pages := Set new.
        topics keysAndValuesDo: [ :name :cue |
            guide := RwRowboatSession guide: name for: call.
            guard value: (cue isString and: [ cue notEmpty and: [ cue size < 80 ] ]) value: 'Expected a short guide cue'.
            guard value: (guide isString and: [ guide size > 120 and: [ guide includesSubstring: 'call' ] ]) value: name.
            guard value: (call message arguments first includesSubstring: guide lines first) not value: 'Full guide in payload'.
            guard value: (guide = (RwRowboatSession guide: name asSymbol for: call)) value: 'Symbol lookup'.
            pages add: guide ].
        guard value: pages size = topics size value: 'Duplicate guide'.
        guide := RwRowboatSession guide: #handoff for: call.
        guard value: (#('mentionIds' '轮流讨论' '不要在本轮等待' '#()') allSatisfy: [ :term |
            guide includesSubstring: term ]) value: 'Handoff'.
        guard value: ((RwRowboatSession guide: #messages for: call) includesSubstring: 'mentionIds') value: 'Message guide'.
        guard value: (call caller method sourceCode includesSubstring: 'mentionIds') value: 'Missing reply instruction'.
        guide at: 1 put: $X.
        guard value: (RwRowboatSession guide: #handoff for: call) first ~= $X value: 'Shared guide modified'.
        { #process:. 'toolsFor:'. 'unknown'. nil. 0 } do: [ :bad |
            response := STONJSON fromString: (RwRowboatSession guide: bad for: call).
            guard value: (response at: 'state') = 'invalid' value: 'Unknown name accepted' ].
        response := STONJSON fromString: (RwRowboatSession guide: #history for: owner).
        guard value: (response at: 'state') = 'closed' value: 'Non-invocation accepted'.
        guard value: ((dispatch value: 'poll') includesKey: 'toolToken') not value: 'Guide started a tool' ] value.
    read := [ :spec | STONJSON fromString: (RwRowboatSession historyFor: call query: spec) ].
    guard value: ((read value: '[]') at: 'state') = 'invalid' value: 'Malformed history'.
    guard value: ((read value: '{}') at: 'state') = 'pending' value: 'History must yield'.
    first := (dispatch value: 'poll') at: 'history'.
    query := '{"view":"thread","find":"文字","after":0}'.
    guard value: ((read value: query) at: 'state') = 'pending' value: 'New request'.
    latest := (dispatch value: 'poll') at: 'history'.
    guard value: ((latest at: 'query') at: 'find') = '文字' value: 'History query'.
    guard value: (first at: 'token') ~= (latest at: 'token') value: 'Query ID reused'.
    guard value: ((dispatch value: 'poll') at: 'history') = latest value: 'Lost history after reconnect'.
    deliver := [ :which :text |
        packet := { 'token' -> (which at: 'token'). 'result' -> text } asDictionary.
        request at: 'input' put: packet.
        [ guard value: (poll value: 'history') = 'working' value: 'Unexpected read state' ]
            ensure: [ request at: 'input' put: data ] ].
    guard value: ((RwRowboatSession guide: #history for: call) includesSubstring: 'moreAt') value: 'No guide during history'.
    deliver value: first value: '{"state":"old"}'.
    guard value: ((read value: query) at: 'state') = 'pending' value: 'Stale history'.
    deliver value: latest value: '{"state":"ready","messages":["原话"]}'.
    deliver value: latest value: '{"state":"replayed"}'.
    guard value: ((dispatch value: 'poll') includesKey: 'history') not value: 'Returned result was re-requested'.
    guard value: (((read value: (STONJSON fromString: query)) at: 'messages') first) = '原话' value: 'History result'.
    guard value: ((read value: query) at: 'state') = 'pending' value: 'History result retained'.
    #('details' 'topics' 'deliveries' 'inspect') do: [ :view | | spec slot |
        spec := { 'view' -> view } asDictionary.
        view = 'topics' ifTrue: [ spec at: 'find' put: '数学' ].
        guard value: ((read value: spec) at: 'state') = 'pending' value: 'Read not queued'.
        slot := (dispatch value: 'poll') at: 'history'.
        guard value: (slot at: 'query') = spec value: 'Changed query'.
        deliver value: slot value: (STONJSON toString: { 'state' -> 'ready'. 'source' -> view } asDictionary).
        guard value: ((read value: spec) at: 'source') = view value: 'Wrong result' ].
    [ | tools write readState tokenId claim part receipt payload big result |
        readState := [ :json | (STONJSON fromString: json) at: 'state' ].
        tools := [ RwRowboatSession toolsFor: call ].
        write := [ RwRowboatSession toolFor: call named: 'post_message'
            arguments: { 'body' -> '测试完成' } asDictionary key: 'post.1' ].
        claim := [ :key |
            request at: 'input' put: { 'token' -> key } asDictionary.
            [ dispatch value: 'toolClaim' ] ensure: [ request at: 'input' put: data ] ].
        part := [ :index :text :last :posted |
            request at: 'input' put: { 'token' -> tokenId. 'index' -> index.
                'text' -> text. 'last' -> last. 'posted' -> posted } asDictionary.
            [ dispatch value: 'toolPart' ] ensure: [ request at: 'input' put: data ] ].
        guard value: (readState value: (RwRowboatSession toolFor: call named: 'read_thread' arguments: '[]')) = 'invalid' value: 'Array arguments'.
        guard value: (readState value: tools value) = 'pending' value: 'Tool must yield'.
        guard value: (readState value: tools value) = 'pending' value: 'Duplicate queue'.
        guard value: (readState value: write value) = 'busy' value: 'Pending tool replaced'.
        tokenId := (dispatch value: 'poll') at: 'toolToken'.
        guard value: ((RwRowboatSession guide: #tools for: call) includesSubstring: 'uncertain') value: 'No guide during tool'.
        guard value: ((dispatch value: 'poll') at: 'toolToken') = tokenId value: 'Lost poll'.
        guard value: ((claim value: 'stale') includesKey: 'toolRequest') not value: 'Stale token'.
        guard value: (((claim value: tokenId) at: 'toolRequest') at: 'name') = 'tools' value: 'Claim'.
        guard value: ((claim value: tokenId) includesKey: 'toolRequest') not value: 'Repeated claim'.
        guard value: ((dispatch value: 'poll') includesKey: 'toolToken') not value: 'Redispatched'.
        guard value: ((part value: 1 value: 'bad' value: true value: false) includesKey: 'accepted') not value: 'Out of order'.
        guard value: ((part value: 0 value: '{"state":"ready",' value: false value: false) at: 'accepted') = 1 value: 'Chunk'.
        part value: 0 value: 'bad' value: true value: false.
        part value: 1 value: '"result":"测试"}' value: true value: false.
        guard value: (readState value: tools value) = 'ready' value: 'Read result'.
        guard value: ((RwRowboatSession toolResultFor: call) at: 'result') = '测试' value: 'Reassembly'.
        guard value: (readState value: write value) = 'pending' value: 'No write'.
        tokenId := (dispatch value: 'poll') at: 'toolToken'.
        payload := (claim value: tokenId) at: 'toolRequest'.
        guard value: (payload at: 'key') = 'post.1' value: 'Lost key'.
        guard value: ((payload at: 'args') at: 'body') = '测试完成' value: 'Lost text'.
        receipt := '{"state":"ready","result":{"messageId":"m"}}'.
        part value: 0 value: receipt value: true value: true.
        guard value: write value = receipt value: 'No write receipt'.
        guard value: (readState value: (RwRowboatSession describe: 'read_thread' for: call)) = 'pending' value: 'Description'.
        tokenId := (dispatch value: 'poll') at: 'toolToken'.
        claim value: tokenId.
        big := String new: 33000 withAll: $字.
        part value: 0 value: ('{"state":"ready","result":"', big, '"}') value: true value: false.
        result := RwRowboatSession describe: 'read_thread' for: call.
        guard value: (readState value: result) = 'large' value: 'Large message'.
        guard value: ((RwRowboatSession toolResultFor: call) at: 'result') = big value: 'Large value'.
        guard value: write value = receipt value: 'Keyed result lost'.
        guard value: (readState value: (RwRowboatSession toolFor: call named: 'post_message'
            arguments: '{"body":"duplicate"}' key: 'post.1')) = 'invalid' value: 'Reassigned key'.
        guard value: ((dispatch value: 'poll') includesKey: 'toolToken') not value: 'Write replay' ] value.
    [ | reject reply |
        reject := [ :invalid |
            guard value: ([ call return: invalid. false ] on: Error do: [ :ex | true ]) value: 'Invalid reply accepted'.
            guard value: (poll value: 'poll') = 'working' value: 'Validation consumed the turn' ].
        reject value: '测试完成'.
        reject value: { 'text' -> '测试完成' } asDictionary.
        reject value: { 'text' -> ' '. 'mentionIds' -> #() } asDictionary.
        reject value: { 'text' -> '正文'. 'mentionIds' -> #(). 'alreadyPosted' -> true } asDictionary.
        { nil. 'member2'. #(1). #('member1'). #('member2' 'unknown'). #('Reviewer') } do: [ :bad |
            reject value: { 'text' -> '测试完成'. 'mentionIds' -> bad } asDictionary ].
        reply := { 'text' -> '测试完成'. 'mentionIds' -> #() } asDictionary.
        guard value: (call return: reply) value: 'No acknowledgment'.
        guard value: ((dispatch value: 'poll') at: 'mentionIds') = #() value: 'Missing explicit empty list'
    ] value.
    guard value: ((STONJSON fromString: (RwRowboatSession toolsFor: call)) at: 'state') = 'closed' value: 'Tools after completion'.
    guard value: ((STONJSON fromString: (RwRowboatSession guide: #handoff for: call)) at: 'state') = 'closed' value: 'Guide after completion'.
    guard value: (RwRowboatSession toolResultFor: call) isNil value: 'Result after completion'.
    guard value: ((dispatch value: 'poll') at: 'alreadyPosted') value: 'Double answer'.
    guard value: ((read value: query) at: 'state') = 'closed' value: 'History after completion'.
    guard value: ((dispatch value: 'poll') includesKey: 'history') not value: 'Read escaped completion'.
    guard value: ((dispatch value: 'poll') at: 'text') = '测试完成' value: 'No result'.
    guard value: (report value: job value: 'done' value: actual) value: 'Worker end'.
    guard value: (poll value: 'start') = 'done' value: 'Repeated submission'.
    guard value: (poll value: 'release') = 'released' value: 'Release'.
    guard value: owner isIdle value: 'Duplicate job'.
    guard value: owner threadId = 'private-thread' value: 'Private conversation changed' ].
guard value: (send value: 'start' value: '') statusLine code = 403 value: 'Missing gateway credential accepted'.
"The first member hosts on its original session, even when it has no
thread yet. Public replies continue on their topic threads (2026-12-31)."
plan := [ :identifier :expectedThread | | call decision json result |
    request at: 'id' put: identifier.
    request at: 'input' put: (data copy at: 'participants' put: #('A' 'B');
        at: 'title' put: '协作'; at: 'context' put: { { 'text' -> '前一轮' } asDictionary }; yourself).
    guard value: (poll value: 'plan') = 'queued' value: 'Plan not queued'.
    guard value: (poll value: 'plan') = 'queued' value: 'Repeated plan'.
    job := relay sessionCritical: [ relay takeFor: owner node nodeId ].
    guard value: ((job at: 'call') at: 'thread') = expectedThread value: 'Wrong host thread'.
    guard value: (report value: job value: 'started' value: 'private-thread') value: 'Plan start'.
    call := Rewire call: ((job at: 'call') at: 'id').
    guard value: call session == owner value: 'Planner received a substitute session'.
    guard value: owner threadId = 'private-thread' value: 'The first decision did not bind the host'.
    guard value: call message selector = #planInRowboat: value: 'Plan selector'.
    json := STONJSON fromString: call message arguments first.
    guard value: (json at: 'participants') = #('A' 'B') value: 'Plan roster'.
    guard value: (json keys asSet = #('participants' 'request' 'title' 'context') asSet) value: 'Unexpected planning inputs'.
    guard value: ((json at: 'context') first at: 'text') = '前一轮' value: 'Missing public context'.
    guard value: ((STONJSON fromString: (RwRowboatSession toolsFor: call)) at: 'state') = 'closed' value: 'Planner tool'.
    guard value: ((STONJSON fromString: (RwRowboatSession historyFor: call query: Dictionary new)) at: 'state') = 'unavailable'
        value: 'Planner history'.
    decision := { 'mode' -> 'discussion'. 'order' -> #(2 1) copy. 'rounds' -> 2 } asDictionary.
    { (decision copy at: 'order' put: #(1 1); yourself). (decision copy at: 'order' put: #(1 3); yourself).
        (decision copy at: 'mode' put: 'independent'; yourself). (decision copy at: 'rounds' put: 5; yourself).
        (decision copy at: 'mode' put: 'unknown'; yourself).
        (decision copy at: 'text' put: 'extra prose'; yourself). 'ok' } do: [ :bad |
        guard value: ([ call return: bad. false ] on: Error do: [ :ex | true ]) value: 'Bad plan accepted' ].
    guard value: (call return: decision) value: 'Plan acknowledgment'.
    result := dispatch value: 'poll'.
    (decision at: 'order') at: 1 put: 9.
    guard value: ((result at: 'plan') at: 'order') = #(2 1) value: 'Lost plan'.
    guard value: (dispatch value: 'plan') = result value: 'Mutable plan'.
    guard value: (report value: job value: 'done' value: 'private-thread') value: 'Plan worker end'.
    guard value: (poll value: 'release') = 'released' value: 'Plan release'.
    guard value: (owner isIdle and: [ owner turns isEmpty ]) value: 'Duplicate work or chat transcript changed'.
    request at: 'input' put: data ].
plan value: 'Plan01' value: nil.
request at: 'id' put: 'ABC01'.
answer value: nil value: 'first'.
plan value: 'Plan02' value: 'private-thread'.
request at: 'id' put: 'ABC02'.
data at: 'rowboatGuides' put: { 'topics' -> 'stale' } asDictionary.
answer value: 'first' value: 'first'.
data removeKey: 'rowboatGuides'.
request at: 'id' put: 'ABC03'.
data at: 'threadRootId' put: 'topic2'.
answer value: nil value: 'second'.
request at: 'id' put: 'ABC04'.
data at: 'spaceId' put: 'space2'.
answer value: nil value: 'third'.
request at: 'id' put: 'ABC05'.
guard value: (poll value: 'start') = 'queued' value: 'Cancellation fixture'.
guard value: (poll value: 'cancel') = 'cancelled' value: 'Cancellation failed'.
guard value: owner turns isEmpty value: 'Wrote private history'.
request at: 'id' put: 'ABC06'.
[ | call |
    guard value: (poll value: 'start') = 'queued' value: 'Running cancellation fixture'.
    job := relay sessionCritical: [ relay takeFor: owner node nodeId ].
    guard value: (report value: job value: 'started' value: 'third') value: 'Start before cancellation'.
    call := Rewire call: ((job at: 'call') at: 'id').
    guard value: ((RwRowboatSession guide: #tasks for: call) includesSubstring: 'in_review') value: 'Guide before cancel'.
    guard value: (poll value: 'cancel') = 'cancelled' value: 'Running cancel'.
    guard value: ((STONJSON fromString: (RwRowboatSession guide: #tasks for: call)) at: 'state') = 'closed'
        value: 'Guide after cancellation'.
    guard value: (report value: job value: 'done' value: 'third') not value: 'Accepted result after cancellation'.
    guard value: (poll value: 'release') = 'released' value: 'Cancelled turn retained' ] value.
"The same recipient list must survive repeated polls and caller-side changes.
Even a stale roster must not let a DM address someone else (2026-12-31)."
#('shared' 'direct' 'coordinated') do: [ :kind | | call text ids reply result |
    data at: 'kind' put: (kind = 'coordinated' ifTrue: [ 'shared' ] ifFalse: [ kind ]).
    kind = 'coordinated' ifTrue: [ data at: 'coordination' put: { 'phase' -> 'draft' } asDictionary ].
    request at: 'id' put: 'targets', kind.
    guard value: (poll value: 'start') = 'queued' value: 'Structured reply fixture'.
    job := relay sessionCritical: [ relay takeFor: owner node nodeId ].
    guard value: (report value: job value: 'started' value: 'third') value: 'Start reply'.
    call := Rewire call: ((job at: 'call') at: 'id').
    text := '请核对' copy.
    ids := { 'member3' copy. 'member2'. 'member3' }.
    reply := { 'text' -> text. 'mentionIds' -> ids } asDictionary.
    kind ~= 'shared' ifTrue: [
        guard value: ([ call return: reply. false ] on: Error do: [ :ex | true ]) value: 'Unexpected handoff'.
        reply at: 'mentionIds' put: #() ].
    guard value: (call return: reply) value: 'Structured answer'.
    text at: 1 put: $X.
    ids first at: 1 put: $X.
    result := dispatch value: 'poll'.
    guard value: (result at: 'text') = '请核对' value: 'Mutable reply text'.
    guard value: (result at: 'mentionIds') = (kind ~= 'shared' ifTrue: [ #() ] ifFalse: [ #('member3' 'member2') ])
        value: 'Reply recipients'.
    guard value: (dispatch value: 'poll') = result value: 'Reconnected reply'.
    guard value: (report value: job value: 'done' value: 'third') value: 'Reply worker end'.
    guard value: (poll value: 'release') = 'released' value: 'Reply release' ].
data removeKey: 'coordination'.
"The transcription credential must never allow work to be queued, and vice versa.
Use a deterministic recognizer in this disposable image only (2026-12-30)."
[ | voice wav sendVoice audio id packet update start |
    voice := (UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-).
    (Smalltalk imageDirectory / 'web' / 'rowboat-voice.sha256') ensureDelete; writeStreamDo: [ :s |
        s nextPutAll: (SHA256 hashMessage: voice utf8Encoded) hex ].
    RwRelay compile: 'transcribe: blob while: active
        ^ (active value and: [ (blob at: #bytes) size >= 9644 ]) ifTrue: [ ''语音测试'' ]'.
    wav := [ :samples | | bytes |
        bytes := ByteArray new: 44 + (samples * 2).
        bytes replaceFrom: 1 to: 4 with: 'RIFF' asByteArray startingAt: 1.
        bytes unsignedLongAt: 5 put: bytes size - 8 bigEndian: false.
        bytes replaceFrom: 9 to: 40 with: #[87 65 86 69 102 109 116 32 16 0 0 0 1 0 1 0 128 62 0 0 0 125 0 0 2 0 16 0 100 97 116 97] startingAt: 1.
        bytes unsignedLongAt: 41 put: bytes size - 44 bigEndian: false.
        bytes ].
    id := UUID new asString copyWithout: $-.
    sendVoice := [ :data :credential | | req |
        req := ZnRequest post: 'https://', RwMcpServer browserAuthority, '/node/sessions'.
        req headers at: 'Host' put: RwMcpServer browserAuthority;
            at: ZnConstants remoteAddressHeader put: peer;
            at: 'X-Rewire' put: 'rowboat-agent-v1';
            at: 'X-Rowboat-Voice' put: credential.
        data at: 'id' put: id.
        req entity: (ZnEntity json: (STONJSON toString: data)).
        server browserRequest: req secure: true ].
    packet := [ :bytes :offset | { 'op' -> 'chunk'. 'offset' -> offset. 'size' -> bytes size.
        'data' -> (bytes copyFrom: offset + 1 to: (offset + 491520 min: bytes size)) base64Encoded } asDictionary ].
    update := [ :action | STONJSON fromString: (sendVoice value: { 'op' -> action } asDictionary value: voice) contents ].
    start := [ :bytes | sendVoice value: (packet value: bytes value: 0) value: voice ].
    guard value: (send value: 'start' value: voice) statusLine code = 403 value: 'Voice key could queue work'.
    guard value: (sendVoice value: (packet value: (wav value: 4800) value: 0) value: token) statusLine code = 403 value: 'Wrong key accepted'.
    #(4799 960001) do: [ :n |
        guard value: (start value: (wav value: n)) statusLine code = 400 value: 'Duration' ].
    audio := wav value: 4800.
    audio at: 1 put: 0.
    guard value: (start value: audio) statusLine code = 400 value: 'Corrupt audio'.
    audio := wav value: 960000.
    guard value: (sendVoice value: (packet value: audio value: 491520) value: voice) statusLine code = 400 value: 'Order'.
    guard value: (start value: audio) statusLine code = 200 value: 'First block'.
    guard value: (start value: audio) statusLine code = 400 value: 'Repeated block'.
    guard value: ((update value: 'cancel') at: 'state') = 'cancelled' value: 'Cancelled'.
    guard value: ((update value: 'poll') at: 'state') = 'missing' value: 'Cancellation cleared'.
    #(4800 960000) do: [ :n | | result |
        audio := wav value: n.
        0 to: audio size - 1 by: 491520 do: [ :offset |
            result := sendVoice value: (packet value: audio value: offset) value: voice.
            guard value: result statusLine code = 200 value: 'Rejected valid voice' ].
        guard value: ((STONJSON fromString: result contents) at: 'state') = 'working' value: 'No recognition'.
        "A background recognition can still be working after 100 ms on a busy test host (2026-12-30)."
        result := { 'state' -> 'working' } asDictionary.
        1 to: 80 do: [ :i |
            (result at: 'state') = 'working' ifTrue: [
                (Delay forMilliseconds: 25) wait.
                result := update value: 'poll' ] ].
        guard value: (result at: 'state') = 'done' value: 'Recognition did not finish'.
        guard value: (result at: 'transcript') = '语音测试' value: 'No transcript'.
        guard value: ((update value: 'poll') at: 'state') = 'missing' value: 'Transcript retained' ].
    guard value: (owner isIdle and: [ owner turns isEmpty ]) value: 'Transcription triggered a session'
] value.
'PASS original host identity, first and resumed host thread, separate topic replies, read-only decisions, bounded rounds, scoped guides, tools, write deduplication, history, 300 ms to 60 s transcription and separate credentials'
