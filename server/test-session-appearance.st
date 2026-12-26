"Only run in a disposable copy. This creates an in-memory relay with no actual worker."
| check relay peer hello node desktop program other models packet read stable page handle
  send entry edited result request snapshot before photo create newId originalCount created |
((Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image') and: [
    RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse: [ self error: 'Sandbox only' ].
check := [ :test :label | test ifFalse: [ self error: 'FAIL ', label ] ].
"This process uses a fresh directory and relay, even if its source image contained sessions."
relay := RwRelay new.
Rewire classPool at: #Sessions put: Dictionary new; at: #Client put: relay.
peer := '192.168.1.87'.
models := { { 'id' -> 'gpt-6.3-astra'. 'efforts' -> #('low' 'high'). 'fast' -> true } asDictionary }.
hello := { 'op' -> 'hello'. 'machine' -> (String new: 64 withAll: $z).
    'instance' -> (UUID new asString copyWithout: $-). 'agent' -> 'Probe'. 'version' -> '0.11.0'.
    'ready' -> true. 'protocol' -> 'object-v1'. 'executionVersion' -> 1. 'models' -> models.
    'sessionControl' -> 1 } asDictionary.
handle := [ :data | relay handle: data from: peer ].
check value: ((handle value: hello) at: 'ok') value: 'register'.
node := relay nodeForAgent: 'Probe'.
desktop := node mainSession.
stable := desktop id asString.
program := Rewire session: #main.
other := node session: 'review'.
read := [ :s | relay webSessionsFor: peer select: s id asString since: nil sending: nil ].
entry := [ :data :s | (((data at: 'groups') first at: 'sessions') detect: [:row | (row at: 'id') = s id asString]) ].
send := [ :edit | relay webSessionsFor: peer select: stable since: nil sending: edit ].
snapshot := [ {desktop id. desktop key. desktop threadId. desktop revision. desktop turns.
    desktop controlVersion. desktop executionProfile. ((read value: desktop) at: 'view') at: 'binding'} ].
check value: (desktop name = '会话 01' and: [desktop icon = 'chat' and: [desktop appearanceVersion = 0]]) value: 'initial session'.
check value: (other name = 'review' and: [other key = 'review']) value: 'custom initial name'.
check value: (program name = desktop name and: [program ~~ desktop]) value: 'independent objects'.
before := snapshot value.
page := read value: desktop.
packet := {'op' -> 'appearance'. 'binding' -> ((page at: 'view') at: 'binding').
    'appearanceVersion' -> 0. 'name' -> '  进度 · 01  '. 'icon' -> 'folder'} asDictionary.
result := send value: packet.
edited := entry value: result value: desktop.
check value: ((edited at: 'name') = '进度 · 01' and: [(edited at: 'icon') = 'folder'
    and: [(edited at: 'appearanceVersion') = 1 and: [(edited at: 'key') = 'main']]]) value: 'web edit'.
check value: ((send value: packet) at: 'reason') = 'stale-appearance' value: 'stale metadata'.
packet at: 'appearanceVersion' put: 1.
check value: ((send value: (packet copy at:'binding' put:'bad'; yourself)) at:'reason') = 'reconnected' value: 'binding'.
check value: ((send value: (packet copy at:'text' put:'no chat'; yourself)) at:'reason') = 'invalid-message' value: 'mixed'.
{ '  '. 'line', String lf, 'break'. (String new:65 withAll:$x). nil. 14. (String with: (Character value: 8238)) } do: [:invalid |
    check value: ((send value: (packet copy at: 'name' put: invalid; yourself)) at: 'reason') = 'invalid-appearance' value: 'reject name' ].
{ 'url'. nil. 17 } do: [:invalid |
    check value: ((send value: (packet copy at: 'icon' put: invalid; yourself)) at: 'reason') = 'invalid-appearance' value: 'reject icon' ].
send value: packet.
check value: (desktop appearanceVersion = 1 and: [before = snapshot value]) value: 'no-op and stable history'.
request := packet copy at: 'agent' put: 'Probe'; at: 'instance' put: (hello at:'instance'); at: 'id' put: other id asString;
    at: 'binding' put: (((read value: other) at:'view') at:'binding'); at: 'name' put:'审核'; at: 'icon' put: 'star'; at:'appearanceVersion' put:0; yourself.
check value: ((handle value: (request copy at: 'extra' put:true; yourself)) at:'reason') = 'invalid-request' value: 'exact desktop schema'.
check value: ((handle value: (request copy at:'instance' put:'bad'; yourself)) at:'reason') = 'register' value: 'caller'.
result := handle value: request.
check value: ((result at:'ok') and:[other name = '审核' and:[other icon = 'star']]) value:'desktop update'.
check value: ((handle value: request) at:'reason') = 'stale-appearance' value:'stale desktop'.
page := handle value:(hello copy at:'op' put:'browse'; at:'create' put:'review'; yourself).
check value: (((page at:'view') at:'id') = other id asString and: [((entry value: page value: other) at:'key') = 'review'
    and:[node sessions size=2]]) value:'reopen by stable key'.
other name: '进度 · 01'; icon:'code'.
check value: (other appearanceVersion=3 and:[other name=desktop name and:[other icon~=desktop icon]]) value:'program changes with equal names'.
other name at: 1 put:$x.
other icon at: 1 put:$x.
check value: (other name=desktop name and:[other icon='code']) value:'isolated reads'.
check value: (before = snapshot value and: [(relay instVarNamed:'jobs') isEmpty]) value:'no chat dispatch'.
photo := 'rgba36:', (String new: 6912 withAll: $/).
before := snapshot value.
packet at: 'appearanceVersion' put: desktop appearanceVersion.
{ 'notapreset'. 'https://example.invalid/image'. '<svg/>'. photo allButLast. photo, 'A'.
    photo allButLast, '='. photo allButLast, ' '. 'rgba35:', (photo allButFirst: 7) } do: [:bad |
    check value: ((send value:(packet copy at:'icon' put: bad; yourself)) at:'reason') = 'invalid-appearance' value:'invalid photo' ].
packet at:'icon' put: photo.
result := send value: packet.
check value: ((entry value: result value: desktop) at:'icon') = photo value:'web thumbnail'.
page := handle value:(hello copy at:'op' put:'browse'; at:'create' put:'main'; yourself).
check value: ((entry value: page value: desktop) at:'icon') = photo value:'desktop receives thumbnail'.
check value: ((send value:packet) at:'reason') = 'stale-appearance' value: 'photo stale write'.
request at:'appearanceVersion' put: other appearanceVersion; at:'icon' put: photo.
check value: ((handle value: request) at:'ok') value:'desktop upload'.
check value: ((entry value: (read value:other) value:other) at:'icon') = photo value:'web receives thumbnail'.
packet at:'appearanceVersion' put: desktop appearanceVersion; at:'icon' put:'compass'.
result := send value: packet.
check value: (((entry value:result value:desktop) at:'icon') = 'compass' and:[before = snapshot value])
    value:'replace photo with last preset, stable session'.
check value: (relay instVarNamed:'jobs') isEmpty value:'icons do not send chats'.
packet at:'appearanceVersion' put: desktop appearanceVersion.
originalCount := node sessions size.
create := { 'op' -> 'create-session'. 'agent' -> 'Probe'. 'instance' -> (hello at:'instance').
    'owner' -> node nodeId. 'name' -> '会话 02'. 'icon' -> 'compass' } asDictionary.
check value: ((handle value: (create copy at: 'owner' put:'wrong'; yourself)) at:'reason') = 'reconnected' value:'local ownership'.
check value: ((handle value: (create copy at:'message' put:'text'; yourself)) at:'reason') = 'invalid-request' value:'no messages in create'.
check value: ((handle value: (create copy at:'id' put: stable; yourself)) at:'reason') = 'invalid-request' value:'no target in create'.
check value: ((handle value: (create copy at:'icon' put:'bad'; yourself)) at:'reason') = 'invalid-appearance' value:'bad icon, no side effects'.
{ ''. ' '. '   x'. 'bad', String lf, 'y'. (String new:65 withAll:$a) } do:[:invalid |
    check value: ((handle value: (create copy at:'name' put:invalid; yourself)) at:'reason') = 'invalid-appearance' value:'bad name, no side effects' ].
{ 'main'. other key. desktop name } do:[:existing |
    check value: ((handle value:(create copy at:'name' put:existing; yourself)) at:'reason') = 'session-exists' value:'protect main, old key and display name' ].
check value: (node sessions size = originalCount and:[other icon = photo]) value:'no partial or overwritten sessions'.
page := handle value:create.
newId := (page at:'view') at:'id'.
created := node sessions detect:[:each|each id asString = newId].
check value: (created name='会话 02' and:[created icon='compass' and:[created key ~= 'main' and:[created turns isEmpty]]]) value:'name with spaces and icon'.
check value: ((entry value:(read value:created) value:created) at:'icon') = 'compass' value:'web sees new icon'.
check value: ((handle value:(create copy at:'icon' put:'code'; yourself)) at:'reason') = 'session-exists' value:'racing second request'.
check value: (node sessions size = (originalCount+1) and:[created icon='compass']) value:'creation is exclusive'.
page := handle value:(create copy at:'name' put:'review-two'; at:'icon' put:photo; yourself).
created := node session:'review-two'.
check value: (((page at:'view') at:'id') = created id asString and:[created icon=photo]) value:'legacy key plus photo'.
check value: (node sessions size = (originalCount+2) and:[before = snapshot value and:[(relay instVarNamed:'jobs') isEmpty]]) value:'no messages, no change of context'.
check value: ((handle value:(hello copy at:'op' put:'leave'; yourself)) at:'ok') value:'leave'.
packet at:'binding' put: (((read value: desktop) at:'view') at:'binding'); at:'icon' put:'book'.
result := send value: packet.
check value: (((entry value:result value:desktop) at:'icon') = 'book' and:[desktop turns isEmpty]) value:'edit offline'.
'PASS atomic local creation, duplicate and owner checks, session names, icons, version conflicts, stable IDs, offline editing, protocol and history'
