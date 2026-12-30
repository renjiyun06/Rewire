"Offline only. A simulated object-v1 node receives work without calling a model."
| machine peer base relay guard owner server token send request dispatch report poll answer job data sourceKey |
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
owner bindThread: 'private-thread'.
server := RwMcpServer new.
token := (UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-).
(Smalltalk imageDirectory / 'web' / 'rowboat-connector.sha256') writeStreamDo: [ :s |
    s nextPutAll: (SHA256 hashMessage: token utf8Encoded) hex ].
sourceKey := owner id asString.
data := { 'spaceId' -> 'space1'. 'threadRootId' -> 'topic1'. 'agentId' -> 'member1'.
    'teammates' -> #(). 'request' -> '请检查这段文字' } asDictionary.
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
    guard value: (call textExpected and: [ call asynchronous ]) value: 'Wrong reply type'.
    guard value: (call message selector = #replyInRowboat: and: [call caller method selector = #answerInSpace:])
        value: 'Call protocol'.
    guard value: ((STONJSON fromString: call message arguments first) at: 'request') = '请检查这段文字' value: 'Encoding'.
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
    deliver value: first value: '{"state":"old"}'.
    guard value: ((read value: query) at: 'state') = 'pending' value: 'Stale history'.
    deliver value: latest value: '{"state":"ready","messages":["原话"]}'.
    deliver value: latest value: '{"state":"replayed"}'.
    guard value: ((dispatch value: 'poll') includesKey: 'history') not value: 'Returned result was re-requested'.
    guard value: (((read value: (STONJSON fromString: query)) at: 'messages') first) = '原话' value: 'History result'.
    guard value: ((read value: query) at: 'state') = 'pending' value: 'History result retained'.
    guard value: (call return: '测试完成') value: 'No acknowledgment'.
    guard value: ((read value: query) at: 'state') = 'closed' value: 'History after completion'.
    guard value: ((dispatch value: 'poll') includesKey: 'history') not value: 'Read escaped completion'.
    guard value: ((dispatch value: 'poll') at: 'text') = '测试完成' value: 'No result'.
    guard value: (report value: job value: 'done' value: actual) value: 'Worker end'.
    guard value: (poll value: 'start') = 'done' value: 'Repeated submission'.
    guard value: (poll value: 'release') = 'released' value: 'Release'.
    guard value: owner isIdle value: 'Duplicate job'.
    guard value: owner threadId = 'private-thread' value: 'Private conversation changed' ].
guard value: (send value: 'start' value: '') statusLine code = 403 value: 'Missing gateway credential accepted'.
answer value: nil value: 'first'.
request at: 'id' put: 'ABC02'.
answer value: 'first' value: 'first'.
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
'PASS isolated Rewire dispatch, group and DM separation, context reuse, duplicate handling, stop, scoped history reads and private history'
