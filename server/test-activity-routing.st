"Offline two-agent activity routing and profile test using real registrations, leases and model-independent completions."
| relay check a b ipA ipB register browse read send take finish local remote localId remoteId page msg
  leaseA leaseB oldBinding first nodeA nodeB defaults custom models saved change state refused copy |
(Smalltalk imagePath = (FileLocator home resolve fullName , '/Rewire/incoming/r15/check/Check.image')
    or: [ Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image' ]) ifFalse: [ self error: 'Offline only' ].
relay := Rewire relay.
check := [:ok :why | ok ifFalse: [self error: 'FAIL ', why]].
check value: ((relay status at: 'online') isEmpty and: [RwMcpServer status = 'Rewire MCP stopped']) value: 'not isolated'.
ipA := '192.168.1.81'. ipB := '192.168.1.82'.
defaults := {'model'->'gpt-6.3-astra'.'effort'->'high'.'fast'->false} asDictionary.
custom := {'model'->'gpt-6.2-sol'.'effort'->'xhigh'.'fast'->true} asDictionary.
models := { {'id'->'gpt-6.3-astra'.'efforts'->#('low' 'high'). 'fast'->false} asDictionary.
            {'id'->'gpt-6.2-sol'.'efforts'->#('low' 'high' 'xhigh'). 'fast'->true} asDictionary }.
register := [:name :ip | | info |
    info := {'op'->'hello'. 'agent'->name. 'version'->'0.9.0'. 'protocol'->'object-v1'. 'ready'->true. 'executionVersion'->1. 'models'->models.
        'machine'->((UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-)).
        'instance'->(UUID new asString copyWithout: $-)} asDictionary.
    check value: ((relay handle: info from: ip) at: 'ok') value: 'registration'. info ].
a := register value: 'ActivityProbe' value: ipA.
nodeA := relay nodeForAgent: 'ActivityProbe'.

b := register value: 'ActivityProbe' value: ipB.
nodeB := (Rewire nodesForAgent: 'ActivityProbe') detect: [:n | n ~~ nodeA].
check value: ((Rewire nodesForAgent: 'ActivityProbe') size = 2 and: [nodeA nodeId ~= nodeB nodeId]) value: 'distinct nodes'.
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

check value: ((((page at:'view') at:'execution') at:'current') = defaults) value:'defaults'.
page := browse value: {'create'->'开发'} asDictionary.
local := nodeA session: '开发'. localId := local id asString.
check value: (((page at: 'view') at: 'id') = localId and: [nodeB sessions size = 1]) value: 'local creation'.
remote := nodeB session: '开发'. remoteId := remote id asString.
check value: (remoteId ~= localId) value: 'distinct stable ids'.

first := (page at:'view') at:'binding'.
page := read value: remoteId.
oldBinding := (page at:'view') at:'binding'.
change := a copy at:'op' put:'configure'; at:'id' put:remoteId; at:'binding' put:oldBinding;
 at:'settings' put:custom; at:'serial' put:0; yourself.
refused := [:packet :why | check value: ((relay handle: packet from:ipA) at:'reason' ifAbsent:[nil])=why value:why].
refused value:(change copy at:'id' put:localId; yourself) value:'reconnected'.
refused value:(change copy at:'settings' put:(custom copy at:'model' put:'missing'; yourself);yourself) value:'invalid-profile'.
refused value:(change copy at:'settings' put:(defaults copy at:'fast' put:true; yourself);yourself) value:'invalid-profile'.
refused value:(change copy at:'settings' put:(custom copy at:'effort' put:'bad'; yourself);yourself) value:'invalid-profile'.
refused value:(change copy at:'settings' put:(custom copy at:'sandbox' put:'x'; yourself);yourself) value:'invalid-profile'.
refused value:(change copy at:'message' put:Dictionary new;yourself) value:'invalid-request'.
saved := relay handle: change from:ipA.
check value:(saved at:'ok') value:saved printString.
state := (saved at:'view') at:'execution'.
check value:((state at:'current') = custom and: [(state at:'serial')=1]) value:'saved'.
refused value:change value:'stale-profile'.
check value:((relay executionFor: remoteId on: (relay recordForSessionId: remoteId)) at:'current')=custom value:'in-memory profile'.
check value:(((((read value:localId) at:'view') at:'execution') at:'current')=defaults) value:'same name isolation'.
check value:(remote turns isEmpty and:[local turns isEmpty]) value:'settings did not chat'.
msg := {'request'->UUID new asString. 'text'->'local'. 'binding'->first} asDictionary.
check value: ((send value: localId value: msg) at: 'ok') value: 'local send'.
leaseA := take value:a value:ipA.
msg := {'request'->UUID new asString. 'text'->'remote'. 'binding'->oldBinding} asDictionary.
check value: ((send value: remoteId value: msg) at:'ok') value:'remote send'.
leaseB := take value:b value:ipB.
check value: ((leaseA at:'sessionId')=localId and:[(leaseB at:'sessionId')=remoteId]) value:'local session ids'.
check value: (((leaseA at:'call') includesKey:'sessionId') not and:[((leaseB at:'call') includesKey:'sessionId') not]) value:'envelope unchanged'.
check value: ((leaseA at:'execution')=defaults and:[(leaseB at:'execution')=custom]) value:'per lease'.
change at:'serial' put:1; at:'settings' put:defaults.
check value:((relay handle:change from:ipA) at:'ok') value:'edit while busy'.
check value: ((leaseB at:'execution')=custom and:[((relay executionFor: remoteId on: (relay recordForSessionId: remoteId)) at:'current')=defaults]) value:'lease frozen'.
finish value:b value:ipB value:leaseB value:'B'.
finish value:a value:ipA value:leaseA value:'ActivityProbe'.
check value:(remote turns size=1 and:[local turns size=1]) value:'history'.
check value: ((local turns first at:'id')=((leaseA at:'call') at:'id') and:[
    (remote turns first at:'id')=((leaseB at:'call') at:'id')]) value:'reply ids'.
check value: (#('activity' 'progress' 'steps' 'sessionId') noneSatisfy: [:k |
    (remote turns first includesKey:k) or:[local turns first includesKey:k]]) value:'shared history'.
change at:'serial' put:2; at:'settings' put:custom.
check value:((relay handle:change from:ipA) at:'ok') value:'change back'.
check value:((relay handle:(b copy at:'op' put:'leave';yourself) from:ipB) at:'ok') value:'leave'.
b at:'instance' put:(UUID new asString copyWithout:$-); at:'agent' put:'Other'.
check value:((relay handle:b from:ipB) at:'ok') value:'register again'.
refused value:change value:'reconnected'.
copy := (((read value:remoteId) at:'view') at:'execution').
check value:((copy at:'current')=custom and:[(copy at:'serial')=3]) value:'rename/reconnect'.
check value: (((((read value:remoteId) at:'view') at:'turns') first at:'id')=((leaseB at:'call') at:'id')) value:'desktop reply id'.
check value: ((relay handle:(a copy at:'op' put:'leave';yourself) from:ipA) at:'ok') value:'leave A'.
check value: ((relay handle:(b copy at:'op' put:'leave';yourself) from:ipB) at:'ok') value:'leave B'.
check value:((relay status at:'pending') isEmpty) value:'jobs left'.
'PASS lease session ids, reply ids, no activity in chat, settings, capabilities, defaults, stale writes, reconnect, parallel leases, retained transcript, rename'
