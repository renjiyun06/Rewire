"Offline in the headless Check.image only. Never route these synthetic messages to a real model."
| relay session machine peer base guard rejects take report started getJob newWorker resume answer problem
  subject probe lease call job node desk page nonce nodeCall waitUntil
  packet async reportAt checkChat |
(Smalltalk imagePath = (FileLocator home resolve fullName , '/Rewire/incoming/r15/check/Check.image')
    or: [ Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image' ]) ifFalse: [self error: 'Isolated image only'].
guard := [:ok :label | ok ifFalse: [ self error: 'FAIL ',label ] ].
rejects := [:block | [block value. false] on: Error do: [:ex | true]].
waitUntil := [:block | 300 timesRepeat: [block value ifFalse: [(Delay forMilliseconds: 5) wait]].
    guard value: block value value: 'time limit' ].
relay := Rewire relay.
guard value: (relay status at: 'online') isEmpty value: 'isolated'.
machine := (UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-).
peer := ZnNetworkingUtils ipAddressToString: RwMcpServer bindingAddress.
base := { 'op'->'hello'. 'agent'->'A'. 'machine'->machine.
          'instance'->(UUID new asString copyWithout: $-). 'version'->'0.5.0'. 'ready'->true } asDictionary.
guard value: ((relay handle: base from: peer) at: 'reason') = 'upgrade-required' value: 'legacy'.
base at: 'protocol' put: 'object-v1'.
guard value: ((relay handle: base from: peer) at: 'protocol') = 'object-v1' value: 'handshake'.
session := Rewire session: #main.
node := relay nodeForAgent: 'A'.
Rewire route: #main toNode: node.
subject := { #from -> '拟稿'. #to -> '发布' } asDictionary.
probe := Object << #RwMessageProbe package: 'Rewire-Offline-Tests'; install.
probe compile: 'applyEdit: edit using: session
    "outer frame"
    ^ self checkChange: edit with: session'.
probe compile: 'checkChange: edit with: reviewer
    "return original object"
    ^ reviewer reviewEdit: edit with: #board'.
probe compile: 'queue: edit using: session
    ^ session askAsync: ''中文测试'' with: edit'.
probe := probe new.
take := [ | item |
    waitUntil value: [item ifNil: [item := (relay instVarNamed: 'lock') critical: [relay takeFor: node nodeId]]. item notNil ].
    guard value: ((item at: 'call') keys asSet = #('protocol' 'agent' 'thread' 'id') asSet) value: 'no task data'.
    item ].
reportAt := [:item :action :proof |
    packet := base copy at: 'op' put: action; at: 'id' put: ((item at: 'call') at: 'id');
        at: 'lease' put: proof; at: 'text' put: 'this must never be the returned object';
        at: 'turn' put: 'turn-1'; at: 'thread' put: 'thread-1'; yourself.
    (relay handle: packet from: peer) at: 'ok'].
report := [:item :action | reportAt value: item value: action value: (item at: 'lease')].
started := [:item |
    guard value: (report value: item value: 'started') value: 'started'.
    Rewire call: ((item at: 'call') at: 'id') ].
getJob := [:x | (relay instVarNamed: 'jobs') detect: [:j | (j at: #call) == x]].
newWorker := [:block |
    answer := #sentinel. problem := nil. resume := Semaphore new.
    [ [ [ answer := block value ] on: Error do: [:e | problem := e messageText] ]
        ensure: [resume signal] ] forkAt: Processor userSchedulingPriority named: 'Rewire program test' ].
[
newWorker value: [probe applyEdit: subject using: session].
lease := take value.
call := Rewire call: ((lease at: 'call') at: 'id').
guard value: (rejects value: [call return: subject]) value: 'not started'.
guard value: (reportAt value: lease value: 'started' value: 'wrong') not value: 'owner'.
call := started value: lease.
guard value: call message selector == #reviewEdit:with: value: 'message'.
guard value: call message arguments first == subject value: 'message identity'.
guard value: call message arguments last == #board value: 'argument 2'.
guard value: call caller receiver == probe value: 'receiver'.
guard value: call caller method selector == #checkChange:with: value: 'inner'.
guard value: call caller sender method selector == #applyEdit:using: value: 'outer'.
guard value: call caller sender arguments first == subject value: 'outer arg'.
guard value: (call caller sender method sourceCode includesSubstring: 'outer frame') value: 'source'.
guard value: (resume waitTimeoutMilliseconds: 10) value: 'suspended'.
guard value: (call return: subject) value: 'ack'.
guard value: (resume waitTimeoutSeconds: 2) not value: 'resume before done'.
guard value: (answer == subject and: [problem isNil]) value: 'same object'.
guard value: (call caller isNil and: [call message isNil]) value: 'release'.
guard value: (rejects value: [call return: false]) value: 'duplicate'.
guard value: (rejects value: [Rewire call: call id]) value: 'no active lookup'.
guard value: (relay busy: node nodeId) value: 'still draining'.
guard value: (report value: lease value: 'fail') value: 'transport failure after return'.
guard value: call result == subject value: 'not overwritten'.
guard value: (report value: lease value: 'done') not value: 'stale'.
{true. false. nil. 0. 'answer'} do: [:expected |
    newWorker value: [session shouldPublish: subject].
    lease := take value.
    guard value: ((lease at: 'call') at: 'thread') = 'thread-1' value: 'resume thread'.
    call := started value: lease.
    call return: expected.
    guard value: (resume waitTimeoutSeconds: 2) not value: 'resume value'.
    guard value: (problem isNil and: [answer == expected]) value: 'typed result'.
    guard value: (report value: lease value: 'done') value: 'done' ].
async := probe queue: subject using: session.
lease := take value. call := started value: lease.
guard value: (call == async and: [call asynchronous]) value: 'async'.
guard value: call caller arguments first == subject value: 'copied arg'.
guard value: call caller method selector == #queue:using: value: 'copied stack'.
guard value: (rejects value: [call return: 42]) value: 'text guard'.
call return: 'reply'.
guard value: async value = 'reply' value: 'async result'.
guard value: (report value: lease value: 'done') value: 'done async'.
#(missing cancelled timeout disconnect refused) do: [:scenario |
    newWorker value: [session ask: 'q'].
    lease := take value. call := started value: lease.
    guard value: call textExpected value: 'ask text'.
    scenario == #missing ifTrue: [guard value: (report value: lease value: 'done') not value: 'no text fallback'].
    scenario == #cancelled ifTrue: [call cancel. guard value: (rejects value: [call return: 'late']) value: 'cancel'].
    scenario == #timeout ifTrue: [
        job := getJob value: call. job at: #queued put: Time millisecondClockValue - 1801000. relay status ].
    scenario == #disconnect ifTrue: [
        job := getJob value: call. job at: #heartbeat put: Time millisecondClockValue - 46000. relay status ].
    scenario == #refused ifTrue: [call failWith: 'explicit error'. report value: lease value: 'done'].
    guard value: (resume waitTimeoutSeconds: 2) not value: scenario asString.
    guard value: (answer == #sentinel and: [problem notNil and: [call caller isNil]]) value: scenario asString.
    guard value: (rejects value: [call return: 'late']) value: 'late return'.
    (#(cancelled timeout) includes: scenario) ifTrue: [
        guard value: (relay busy: node nodeId) value: 'worker still draining'.
        guard value: (report value: lease value: 'beat') not value: 'revoked'.
        report value: lease value: 'fail' ].
    guard value: (relay status at: 'pending') isEmpty value: 'cleanup' ].
checkChat := [:nonceForChat |
    lease := take value. nodeCall := started value: lease.
    guard value: nodeCall message selector == #replyTo: value: 'chat selector'.
    guard value: nodeCall message arguments first = '你好，测试' value: 'chat arg'.
    guard value: nodeCall caller method selector == #answerChat:using: value: 'chat frame'.
    guard value: nodeCall caller arguments second == node mainSession value: 'chat session'.
    guard value: (rejects value: [nodeCall return: nil]) value: 'chat type'.
    nodeCall return: '好'.
    guard value: (report value: lease value: 'done') value: 'agent cleanup'.
    guard value: (node mainSession turns last at: 'request') = nonceForChat value: 'nonce'.
    guard value: (node mainSession turns last at: 'answer') = '好' value: 'chat result' ].
nonce := UUID new asString.
desk := base copy at: 'op' put: 'sessions'; at: 'key' put: 'main';
    at: 'message' put: {'request' -> nonce. 'text' -> '你好，测试'} asDictionary; yourself.
2 timesRepeat: [guard value: ((relay handle: desk from: peer) at: 'pending') value: 'desk pending'].
checkChat value: nonce.
guard value: (relay handle: desk from: peer) notNil value: 'repeat'.
guard value: node mainSession turns size = 1 value: 'desk dedup'.
nonce := UUID new asString.
page := relay mainForPeer: peer since: nil sending: nil.
packet := { 'binding'->(page at: 'binding'). 'request' -> nonce. 'text' -> '你好，测试' } asDictionary.
2 timesRepeat: [guard value: ((relay mainForPeer: peer since: nil sending: packet) at: 'pending') value: 'web pending'].
checkChat value: nonce.
guard value: node mainSession turns size = 2 value: 'web dedup'.
newWorker value: [node mainSession review: subject].
lease := take value. call := started value: lease. call return: subject.
guard value: (resume waitTimeoutSeconds: 2) not value: 'node resume'.
guard value: answer == subject value: 'node identity'.
guard value: (report value: lease value: 'done') value: 'node ack'.
guard value: ((node mainSession turns last at: 'answer') isString and: [(node mainSession turns last at: 'state') = 'completed']) value: 'node safe history'.
guard value: (relay status at: 'pending') isEmpty value: 'drained'.
'PASS object-v1: DNU, message, caller, outer sender, identity, nil/booleans, async, duplicate, cancellation, timeout, liveness, web, desktop, node, history'
] ensure: [relay stop]
