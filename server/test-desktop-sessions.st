"Legacy sessions packets use creation keys, even after a 0.11.0 client changes the display name."
| relay machine instance peer node packet request first second result restored session |
((Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image') and: [
    RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse: [ self error: 'Sandbox only' ].
machine := (UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-).
instance := UUID new asString copyWithout: $-.
peer := ZnNetworkingUtils ipAddressToString: RwMcpServer bindingAddress.
packet := { 'agent' -> 'desktopProbe'. 'machine' -> machine. 'instance' -> instance.
       'version' -> '0.5.0'. 'protocol' -> 'object-v1'. 'ready' -> true. 'op' -> 'hello' } asDictionary.
relay := RwRelay new.
Rewire classPool at: #Sessions put: Dictionary new; at: #Client put: relay.
[
  ((relay handle: packet from: peer) at: 'ok') ifFalse: [ self error: 'hello failed' ].
  node := relay nodeForAgent: 'desktopProbe'.
  packet at: 'op' put: 'sessions'; at: 'key' put: 'main'.
  first := relay handle: packet from: peer.
  (first at: 'sessions') = #('main') ifFalse: [ self error: 'bad index' ].
  packet at: 'revision' put: (first at: 'revision').
  ((relay handle: packet from: peer) includesKey: 'turns') ifTrue: [ self error: 'stale delta' ].
  packet at: 'key' put: 'review'; at: 'create' put: true.
  second := relay handle: packet from: peer.
  (second at: 'sessions') = #('main' 'review') ifFalse: [ self error: 'missing session' ].
  session := node session: 'review'.
  session name: 'Review notes'; icon: 'book'.
  ((relay handle: packet from: peer) at: 'sessions') = #('main' 'review')
      ifFalse: [ self error: 'rename changed legacy key' ].
  ((relay handle: (packet copy at: 'instance' put: 'old'; yourself) from: peer) at: 'ok')
      ifTrue: [ self error: 'wrong instance accepted' ].
  ((relay handle: packet from: '192.168.1.253') at: 'ok') ifTrue: [ self error: 'wrong peer accepted' ].
  request := { 'request' -> UUID new asString. 'text' -> 'local relay test' } asDictionary.
  packet at: 'message' put: request; at: 'create' put: false.
  2 timesRepeat: [ ((relay handle: packet from: peer) at: 'pending') ifFalse: [ self error: 'missing pending' ] ].
  session turns size = 1 ifFalse: [ self error: 'duplicate' ].
  node mainSession turns isEmpty ifFalse: [ self error: 'wrong session' ].
  ((relay handle: (packet copy at: 'op' put: 'take'; yourself) from: peer) includesKey: 'lease') ifFalse: [self error: 'missing lease'].
  relay stop.
  Rewire sessions do: [ :each | each afterRestart ].
  relay afterRestart.
  packet removeKey: 'message'; at: 'op' put: 'hello'; at: 'instance' put: (UUID new asString copyWithout: $-).
  ((relay handle: packet from: peer) at: 'ok') ifFalse: [ self error: 'reconnect failed' ].
  restored := relay nodeForAgent: 'desktopProbe'.
  ((restored session: 'review') == session and: [session name = 'Review notes' and: [session icon = 'book']])
      ifFalse: [ self error: 'lost identity or appearance' ].
  restored sessions size = 2 ifFalse: [ self error: 'index lost' ].
  (restored session: 'review') turns size = 1 ifFalse: [ self error: 'history lost' ].
  result := 'PASS: registration, node scope, delta, dedup, queue, restore' 
] ensure: [ relay stop ].
result
