"Offline regression for global, node-main and named sessions on one agent."
| relay guard machine base peer node alpha beta gamma poll take report one two three first other last leaseA leaseB leaseC |
(Smalltalk imagePath = (FileLocator home resolve fullName , '/Rewire/incoming/r15/check/Check.image')
    or: [ Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image' ]) ifFalse: [self error: 'Offline only'].
guard := [:ok :msg | ok ifFalse: [self error: 'FAIL ', msg]].
relay := Rewire relay.
guard value: (relay status at: 'online') isEmpty value: 'offline'.
machine := (UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-).
peer := ZnNetworkingUtils ipAddressToString: RwMcpServer bindingAddress.
base := { 'op'->'hello'. 'agent'->'A'. 'machine'->machine. 'protocol'->'object-v1'.
    'instance'->(UUID new asString copyWithout: $-). 'version'->'0.6.0'. 'ready'->true } asDictionary.
guard value: ((relay handle: base from: peer) at: 'ok') value: 'registration'.
node := relay nodeForAgent: 'A'.
Rewire route: #main toNode: node.
alpha := Rewire session: #main.
beta := node mainSession.
gamma := node session: 'parallel'.
poll := [ (relay instVarNamed: 'lock') critical: [relay takeFor: node nodeId] ].
take := [:call | | lease |
    lease := relay handle: (base copy at: 'op' put: 'take'; yourself) from: peer.
    guard value: ((lease at: 'call') notNil and: [((lease at: 'call') at: 'id') = call id]) value: 'wrong lease'.
    lease ].
report := [:item :action :thread | (relay handle: (base copy
    at: 'op' put: action; at: 'id' put: ((item at: 'call') at: 'id'); at: 'lease' put: (item at: 'lease');
    at: 'thread' put: thread; at: 'turn' put: (item at: 'lease'); yourself) from: peer) at: 'ok'].
[
one := alpha askAsync: 'A1'. two := alpha askAsync: 'A2'. three := alpha askAsync: 'A3'.
guard value: (alpha isOnline and: [alpha isIdle not]) value: 'queued session'.
leaseA := take value: one.
guard value: (beta isOnline and: [beta isIdle and: [gamma isOnline and: [gamma isIdle]]]) value: 'other sessions available'.
first := beta askAsync: 'B1'. other := gamma askAsync: 'C1'.
leaseB := take value: first.
guard value: (leaseA at: 'lease') ~= (leaseB at: 'lease') value: 'independent leases'.
guard value: (report value: leaseA value: 'started' value: 'thread-A') value: 'start A'.
guard value: (report value: leaseB value: 'started' value: 'thread-B') value: 'start B'.
guard value: (one state = #running and: [first state = #running]) value: 'overlap'.
first return: 'B1-answer'.
guard value: (report value: leaseB value: 'done' value: nil) value: 'done B'.
guard value: (beta isIdle and: [alpha isIdle not and: [gamma isIdle not]]) value: 'B idle only'.
guard value: (first value = 'B1-answer' and: [one isDone not]) value: 'B before A'.
one return: 'A1-answer'.
leaseC := take value: other.
guard value: poll value isNil value: 'no duplicate while returned or connecting'.
guard value: (report value: leaseC value: 'started' value: 'thread-C') value: 'start C'.
guard value: (report value: leaseA value: 'done' value: nil) value: 'release A'.
leaseA := take value: two.
guard value: ((leaseA at: 'call') at: 'thread') = 'thread-A' value: 'resume A only'.
guard value: (report value: leaseA value: 'started' value: 'thread-A') value: 'start A2'.
two cancel. relay status.
guard value: (report value: leaseA value: 'beat' value: nil) not value: 'revoke A2'.
guard value: poll value isNil value: 'A3 waits for shutdown'.
guard value: (report value: leaseC value: 'beat' value: nil) value: 'C survives A cancellation'.
report value: leaseA value: 'fail' value: nil.
leaseA := take value: three.
guard value: (report value: leaseA value: 'started' value: 'thread-A') value: 'start A3'.
other return: 'C1-answer'.
guard value: (gamma isIdle not and: [gamma isPending not]) value: 'answer precedes shutdown'.
last := gamma askAsync: 'C2'.
guard value: poll value isNil value: 'named C2 waits for C1 done'.
guard value: (report value: leaseC value: 'done' value: nil) value: 'release C1'.
leaseC := take value: last.
guard value: ((leaseC at: 'call') at: 'thread') = 'thread-C' value: 'resume C'.
guard value: (report value: leaseC value: 'started' value: 'thread-C') value: 'start C2'.
three return: 'A3-answer'. last return: 'C2-answer'.
guard value: (report value: leaseC value: 'done' value: nil) value: 'release C2'.
guard value: (report value: leaseA value: 'done' value: nil) value: 'release A3'.
one := alpha askAsync: 'late exit'. two := alpha askAsync: 'next'.
leaseA := take value: one.
guard value: (report value: leaseA value: 'started' value: 'thread-A') value: 'late exit start'.
one return: 'already delivered'.
(relay instVarNamed: 'lock') critical: [
    (relay instVarNamed: 'jobs') first at: #queued put: Time millisecondClockValue - 1801000.
    relay expire ].
guard value: (report value: leaseA value: 'beat' value: nil) not value: 'expired after return'.
guard value: (one value = 'already delivered' and: [poll value isNil]) value: 'preserve answer and wait for exit'.
report value: leaseA value: 'fail' value: nil.
leaseA := take value: two.
guard value: (report value: leaseA value: 'started' value: 'thread-A') value: 'after late exit'.
two return: 'next'.
guard value: (report value: leaseA value: 'done' value: nil) value: 'after late exit done'.
guard value: ((relay status at: 'pending') isEmpty and: [ (relay busy: node nodeId) not ]) value: 'fully drained'.
guard value: ((gamma turns last at: 'answer') = 'C2-answer' and: [(beta turns last at: 'answer') = 'B1-answer']) value: 'distinct histories'.
guard value: (alpha isIdle and: [beta isIdle and: [gamma isIdle]]) value: 'idle after drain'.
guard value: ((relay handle: (base copy at: 'op' put: 'leave'; yourself) from: peer) at: 'ok') value: 'leave'.
guard value: (alpha isOnline not and: [beta isOnline not and: [gamma isOnline not]]) value: 'sessions offline'.
'PASS: session status, 3 sessions on A, B1 before A1, FIFO A1/A2/A3, overlapping leases, cancellation, C1/C2 thread isolation, deadline after return, shutdown and drain'
] ensure: [relay stop]
