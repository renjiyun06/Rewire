"Isolated, no sockets and no model. Test two agents including a peer with no local agent."
| relay guard first second nodeA nodeB dev other peerA peerB phone register connect read send page index packet lease call action prevId view copy stored |
(Smalltalk imagePath = (FileLocator home resolve fullName , '/Rewire/incoming/r15/check/Check.image')
    or: [ Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image' ]) ifFalse: [self error: 'Offline only'].
guard := [:ok :why | ok ifFalse: [self error: 'Failure: ', why]].
relay := Rewire relay.
guard value: ((relay status at: 'online') isEmpty and: [RwMcpServer status = 'Rewire MCP stopped']) value: 'not isolated'.
register := [:name | { 'op' -> 'hello'. 'agent' -> name. 'machine' -> ((UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-)).
    'protocol' -> 'object-v1'. 'instance' -> (UUID new asString copyWithout: $-). 'version' -> '0.6.0'. 'ready' -> true } asDictionary].
connect := [:agent :ip | guard value: ((relay handle: agent from: ip) at: 'ok') value: 'registration'].
peerA := '192.168.1.81'. peerB := '192.168.1.82'. phone := '192.168.1.83'.
first := register value: 'Office'. second := register value: 'Home'.
connect value: first value: peerA. connect value: second value: peerB.
nodeA := relay nodeForAgent: 'Office'. nodeB := relay nodeForAgent: 'Home'.
dev := nodeA session: '开发'. other := nodeB session: '开发'.
read := [:target | relay webSessionsFor: phone select: target id asString since: nil sending: nil].
send := [:target :msg | relay webSessionsFor: phone select: target id asString since: nil sending: msg].
index := relay webSessionsFor: phone select: nil since: nil sending: nil.
guard value: ((index at: 'view') isNil and: [ (index at: 'groups') size = 2 ]) value: 'directory only'.
guard value: ((index at: 'groups') noneSatisfy: [:g | g at: 'local']) value: 'phone'.
(index at: 'groups') do: [:group |
    guard value: ((group at: 'sessions') size = 2 and: [ (group at: 'sessions') first at: 'main' ]) value: 'group order'.
    guard value: ((group at: 'sessions') noneSatisfy: [:item | item includesKey: 'turns']) value: 'disclosed other history' ].
guard value: (dev id ~= other id) value: 'duplicate names'.
page := relay webSessionsFor: peerB select: dev id asString since: nil sending: nil.
guard value: (((page at: 'groups') detect: [:g | g at: 'local']) at: 'agent') = 'Home' value: 'local indicator'.
view := page at: 'view'.
guard value: ((view at: 'turns') isEmpty and: [(view at: 'id') = dev id asString]) value: 'selection'.
guard value: (((relay webSessionsFor: phone select: dev id asString since: (view at: 'revision') sending: nil) at: 'view') includesKey: 'turns') not value: 'unchanged revision'.
packet := { 'request' -> UUID new asString. 'text' -> '隔离环境'. 'binding' -> (view at: 'binding') } asDictionary.
{other. nodeA mainSession. nodeB mainSession} do: [:target |
    guard value: ((send value: target value: packet) at: 'reason') = 'reconnected' value: 'crossed binding' ].
2 timesRepeat: [guard value: (((send value: dev value: packet) at: 'view') at: 'pending') value: 'accepted'].
lease := relay handle: (first copy at: 'op' put: 'take'; yourself) from: peerA.
call := Rewire call: ((lease at: 'call') at: 'id').
guard value: (call session == dev and: [call message arguments first = '隔离环境']) value: 'wrong destination'.
action := first copy at: 'op' put: 'started'; at: 'id' put: call id; at: 'lease' put: (lease at: 'lease');
    at: 'turn' put: UUID new asString; at: 'thread' put: UUID new asString; yourself.
guard value: ((relay handle: action from: peerA) at: 'ok') value: 'started'.
call return: '仅在 Office 的开发会话可见'.
action at: 'op' put: 'done'.
guard value: ((relay handle: action from: peerA) at: 'ok') value: 'done'.
guard value: (dev turns size = 1 and: [ other turns isEmpty and: [nodeA mainSession turns isEmpty and: [nodeB mainSession turns isEmpty]] ]) value: 'mixed histories'.
stored := ((read value: dev) at: 'view') at: 'turns'.
copy := first copy at: 'op' put: 'sessions'; at: 'key' put: '开发'; yourself.
guard value: ((relay handle: copy from: peerA) at: 'turns') = stored value: 'desktop mismatch'.
guard value: ((stored first at: 'answer') = '仅在 Office 的开发会话可见') value: 'incorrect answer'.
prevId := dev id asString.
guard value: ((relay handle: (first copy at: 'op' put: 'leave'; yourself) from: peerA) at: 'ok') value: 'leave'.
view := (read value: dev) at: 'view'.
guard value: ((view at: 'id') = prevId and: [
    ((view at: 'control') at: 'online') not and: [(view at: 'turns') = stored]]) value: 'offline without fallback'.
guard value: ((send value: dev value: packet) at: 'reason') = 'missing' value: 'offline submission'.
first at: 'instance' put: (UUID new asString copyWithout: $-); at: 'agent' put: 'Studio'.
connect value: first value: peerA.
guard value: (((relay nodeForAgent: 'Studio') session: '开发') id asString = prevId) value: 'identity lost'.
guard value: ((((read value: dev) at: 'view') at: 'turns') = stored) value: 'lost after rename'.
guard value: ((send value: dev value: packet) at: 'reason') = 'reconnected' value: 'stale registration'.
guard value: (dev turns size = 1 and: [(relay status at: 'pending') isEmpty]) value: 'duplicate'.
'PASS: two agents, named sessions, phone, explicit cross-node delivery, dedup, desktop, disconnect, rename and stale binding'
