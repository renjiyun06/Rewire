"Rehearse in-place migration of a connected legacy relay, then a fresh relay with the saved routes."
| incoming folder check relay ip a b install node prior migrated fresh target code failure routeFile |
Smalltalk imagePath = (FileLocator home resolve fullName , '/Rewire/incoming/r15/check/Check.image') ifFalse: [ self error: 'Offline only' ].
incoming := Smalltalk imageDirectory parent parent.
folder := incoming / 'r24'.
(Smalltalk compiler evaluate: (incoming / 'r23' / 'load-release.st') contents) value: incoming.
check := [:ok :msg | ok ifFalse: [self error: msg]].
relay := Rewire relay.
check value: (RwMcpServer status = 'Rewire MCP stopped' and: [(relay status at: 'online') isEmpty]) value: 'not offline'.
ip := '192.168.1.81'.
a := {'op'->'hello'. 'agent'->'A'. 'version'->'0.8.0'. 'protocol'->'object-v1'. 'ready'->true.
    'machine'->((UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-)).
    'instance'->(UUID new asString copyWithout: $-)} asDictionary.
b := a copy at: 'instance' put: (UUID new asString copyWithout: $-);
    at: 'machine' put: ((UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-)); yourself.
check value: ((relay handle: a from: ip) at: 'ok') value: 'old registration'.
node := Rewire nodeForAgent: 'A'.
prior := relay mainForPeer: ip since: nil sending: nil.
target := node mainSession id asString.
routeFile := 'migration-', UUID new asString, '.json'.
code := (folder / 'node-routing.st') contents copyReplaceAll: 'program-routes.json' with: routeFile.
install := Smalltalk compiler evaluate: code.
Rewire route: #lanCheck to: 'unavailable'.
failure := [install value: folder. ''] on: Error do: [:ex | ex messageText].
check value: ((failure includesSubstring: 'previous route owner') and: [(RwNode includesSelector: #nodeId) not]) value: 'rollback failed'.
check value: ((relay mainForPeer: ip since: nil sending: nil) = prior) value: 'rollback changed binding'.
Rewire route: #lanCheck to: 'A'.
migrated := install value: folder.
check value: (migrated > 0 and: [(install value: folder) = 0]) value: 'not idempotent'.
check value: ((relay mainForPeer: ip since: nil sending: nil) = prior and: [(Rewire nodeForId: target) == node]) value: 'lost connection'.
check value: ((relay handle: b from: '192.168.1.82') at: 'ok') value: 'second registration'.
check value: ((install value: folder) = 0) value: 'duplicate reload'.
check value: ((Rewire status at: 'routes') = {#main->target. #lanCheck->target} asDictionary) value: 'migration'.
fresh := RwRelay new.
[
    check value: ((fresh handle: b from: ip) at: 'ok') value: 'unrelated first connection'.
    check value: (fresh isOnlineFor: (Rewire session: #main)) not value: 'route hijacked by name'.
    a at: 'agent' put: 'Renamed'.
    check value: ((fresh handle: a from: '192.168.1.82') at: 'ok') value: 'changed name'.
    check value: ((fresh isOnlineFor: (Rewire session: #main)) and: [fresh isOnlineFor: (Rewire session: #lanCheck)]) value: 'lost routes after restart'
] ensure: [fresh stop. (Smalltalk imageDirectory parent / 'node-data' / routeFile) ensureDelete].
'PASS: failed upgrade restored previous code and connection. Successful upgrade retained binding, both routes and nodes after rename and restart.'
