"Exercise real relay code in a private image with two simulated clients. No listener or model."
| relay check a b ipA ipB register browse read send take finish local remote localId remoteId page msg
  leaseA leaseB oldBinding first updated nodeA nodeB groupA groupB old |
(Smalltalk imagePath = (FileLocator home resolve fullName , '/Rewire/incoming/r15/check/Check.image')
    or: [ Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image' ]) ifFalse: [ self error: 'Offline only' ].
relay := Rewire relay.
check := [:ok :why | ok ifFalse: [self error: 'FAIL ', why]].
check value: ((relay status at: 'online') isEmpty and: [RwMcpServer status = 'Rewire MCP stopped']) value: 'not isolated'.
ipA := '192.168.1.81'. ipB := '192.168.1.82'.
register := [:name :ip | | info |
    info := {'op'->'hello'. 'agent'->name. 'version'->'0.7.0'. 'protocol'->'object-v1'. 'ready'->true.
        'machine'->((UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-)).
        'instance'->(UUID new asString copyWithout: $-)} asDictionary.
    check value: ((relay handle: info from: ip) at: 'ok') value: 'registration'. info ].
a := register value: 'A' value: ipA.
b := register value: 'B' value: ipB.
nodeA := relay nodeForAgent: 'A'. nodeB := relay nodeForAgent: 'B'.
browse := [:opts | relay handle: (a copy at: 'op' put: 'browse'; addAll: opts; yourself) from: ipA].
read := [:id | browse value: {'id'->id} asDictionary].
send := [:id :message | browse value: {'id'->id. 'message'->message} asDictionary].
take := [:source :ip | | lease |
    lease := relay handle: (source copy at: 'op' put: 'take'; yourself) from: ip.
    check value: ((lease at: 'call') at: 'agent') = (source at: 'agent') value: 'lease owner'.
    check value: ((relay handle: (source copy at: 'op' put: 'started'; at: 'id' put: ((lease at: 'call') at: 'id');
        at: 'lease' put: (lease at: 'lease'); at: 'turn' put: UUID new asString; at: 'thread' put: UUID new asString; yourself)
        from: ip) at: 'ok') value: 'start'. lease ].
finish := [:source :ip :lease :text | | id |
    id := (lease at: 'call') at: 'id'.
    (Rewire call: id) return: text.
    check value: ((relay handle: (source copy at: 'op' put: 'done'; at: 'id' put: id;
        at: 'lease' put: (lease at: 'lease'); yourself) from: ip) at: 'ok') value: 'done' ].
page := browse value: Dictionary new.
check value: ((page at: 'ok') and: [((page at: 'view') at: 'id') = nodeA mainSession id asString]) value: 'local main'.
check value: ((relay handle: (a copy at: 'op' put: 'browse'; yourself) from: ipB) at: 'reason') = 'register' value: 'peer'.
check value: ((browse value: {'instance'->'old'} asDictionary) at: 'reason') = 'register' value: 'caller instance'.
check value: ((browse value: {'message'->Dictionary new} asDictionary) at: 'reason') = 'invalid-session' value: 'implicit send'.
check value: ((read value: '开发') at: 'reason') = 'invalid-session' value: 'name as id'.
page := browse value: {'create'->'开发'} asDictionary.
local := nodeA session: '开发'. localId := local id asString.
check value: (((page at: 'view') at: 'id') = localId and: [nodeB sessions size = 1]) value: 'local creation'.
remote := nodeB session: '开发'. remoteId := remote id asString.
check value: (remoteId ~= localId) value: 'distinct stable ids'.
check value: ((browse value: {'id'->remoteId. 'create'->'bad'} asDictionary) at: 'reason') = 'invalid-request' value: 'remote create'.
first := (page at: 'view') at: 'binding'.
msg := {'request'->UUID new asString. 'text'->'本机任务'. 'binding'->first} asDictionary.
check value: ((send value: localId value: msg) at: 'ok') value: 'local send'.
leaseA := take value: a value: ipA.
page := read value: remoteId.
groupA := (page at: 'groups') first. groupB := (page at: 'groups') second.
check value: ((groupA at: 'local') and: [(groupB at: 'local') not and: [((groupA at: 'sessions') second at: 'pending')]]) value: 'local marker and pending'.
check value: ((send value: remoteId value: msg) at: 'reason') = 'reconnected' value: 'wrong binding'.
oldBinding := (page at: 'view') at: 'binding'.
msg := {'request'->UUID new asString. 'text'->'远端任务'. 'binding'->oldBinding} asDictionary.
2 timesRepeat: [check value: ((send value: remoteId value: msg) at: 'ok') value: 'remote send and retry'].
leaseB := take value: b value: ipB.
check value: ((Rewire call: ((leaseA at: 'call') at: 'id')) session == local and: [
    (Rewire call: ((leaseB at: 'call') at: 'id')) session == remote ]) value: 'both owners'.
check value: ((relay handle: (a copy at: 'op' put: 'beat'; at: 'id' put: ((leaseA at: 'call') at: 'id');
    at: 'lease' put: (leaseA at: 'lease'); yourself) from: ipA) at: 'ok') value: 'A heartbeat during B'.
finish value: b value: ipB value: leaseB value: '仅 B'.
check value: local isPending value: 'A unaffected'.
finish value: a value: ipA value: leaseA value: '仅 A'.
check value: (remote turns size = 1 and: [(remote turns first at: 'answer') = '仅 B' and: [
    (local turns first at: 'answer') = '仅 A' ]]) value: 'separate transcripts'.
old := relay handle: (a copy at: 'op' put: 'sessions'; at: 'key' put: '开发'; yourself) from: ipA.
check value: (old at: 'turns') = local turns value: 'legacy desktop'.
page := read value: remoteId.
check value: ((page at: 'view') at: 'turns') = remote turns value: 'remote desktop'.
check value: ((relay webSessionsFor: ipA select: remoteId since: nil sending: nil) at: 'view') = (page at: 'view') value: 'web parity'.
updated := browse value: {'id'->remoteId. 'revision'->((page at: 'view') at: 'revision')} asDictionary.
check value: ((updated at: 'view') includesKey: 'turns') not value: 'unchanged view'.
check value: ((relay handle: (b copy at: 'op' put: 'leave'; yourself) from: ipB) at: 'ok') value: 'B disconnect'.
updated := (read value: remoteId) at: 'view'.
check value: ((updated at: 'id') = remoteId and: [
    ((updated at: 'control') at: 'online') not and: [(updated at: 'turns') = remote turns]]) value: 'offline without fallback'.
check value: ((send value: remoteId value: msg) at: 'reason') = 'missing' value: 'offline'.
b at: 'instance' put: (UUID new asString copyWithout: $-); at: 'agent' put: 'B2'; at: 'ready' put: false.
check value: ((relay handle: b from: ipB) at: 'ok') value: 'reconnect'.
check value: ((send value: remoteId value: msg) at: 'reason') = 'reconnected' value: 'stale binding'.
updated := (read value: remoteId) at: 'view'.
check value: ((updated at: 'turns') = remote turns and: [(updated at: 'binding') ~= oldBinding]) value: 'history after rename'.
msg at: 'request' put: UUID new asString; at: 'binding' put: (updated at: 'binding').
check value: ((send value: remoteId value: msg) at: 'reason') = 'not-ready' value: 'not ready'.
check value: ((relay status at: 'pending') isEmpty and: [nodeA mainSession turns isEmpty and: [nodeB mainSession turns isEmpty]]) value: 'unexpected jobs'.
'PASS: local creation, two active agents, same names, target binding, polling, deduplication, heartbeat, offline, rename, readiness, web and old desktop'
