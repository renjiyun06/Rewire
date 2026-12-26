"Offline context change using two real leases. Does not start a model or any network listener."
| relay check a b ipA ipB register browse read send take finish local remote localId remoteId page msg
  leaseA leaseB oldBinding first nodeA nodeB defaults custom models saved change state refused copy
  context desktop web latest view packet turns previous finishReturned start thread request session success |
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
a := register value: 'ContextProbe' value: ipA.
nodeA := relay nodeForAgent: 'ContextProbe'.

b := register value: 'ContextProbe' value: ipB.
nodeB := (Rewire nodesForAgent: 'ContextProbe') detect: [:n | n ~~ nodeA].
check value: ((Rewire nodesForAgent: 'ContextProbe') size = 2 and: [nodeA nodeId ~= nodeB nodeId]) value: 'distinct nodes'.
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
success := false.
[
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

latest := [:target | (read value:target) at:'view'].
context := [:v | {'op'->'new-context'. 'binding'->(v at:'binding'). 'revision'->(v at:'revision')} asDictionary].
desktop := [:v | (context value:v) at:'id' put:(v at:'id'); at:'agent' put:(a at:'agent');
    at:'instance' put:(a at:'instance'); yourself].
web := [:id :body | relay webSessionsFor:'192.168.1.83' select:id since:nil sending:body].
request := [:v :text | send value:(v at:'id') value:{
    'request'->UUID new asString. 'text'->text. 'binding'->(v at:'binding')} asDictionary].
finishReturned := [:l | check value:((relay handle:(b copy at:'op' put:'done'; at:'id' put:((l at:'call') at:'id');
    at:'lease' put:(l at:'lease'); yourself) from:ipB) at:'ok') value:'done'].
view := latest value:remoteId.
check value:(view at:'canStartContext') not value:'unbound'.
refused value:(desktop value:view) value:'no-context'.
check value:((request value:view value:'测试') at:'ok') value:'queue'.
refused value:(desktop value:(latest value:remoteId)) value:'busy'.
leaseB := take value:b value:ipB.
previous := remote threadId.
check value:previous notNil value:'first thread'.
packet := b copy at:'op' put:'beat'; at:'id' put:((leaseB at:'call') at:'id');
    at:'lease' put:(leaseB at:'lease'); at:'contextUsage' put:{'used'->24499.'window'->258400} asDictionary; yourself.
check value:((relay handle:packet from:ipB) at:'ok') value:'usage beat'.
check value:(((relay handle:(packet copy at:'lease' put:'obsolete';yourself) from:ipB) at:'ok') not) value:'revoked beat'.
check value:((relay handle:(packet copy at:'contextUsage' put:{'used'->0.'window'->0} asDictionary;yourself) from:ipB) at:'ok') value:'optional invalid usage'.
session := (browse value:{'id'->remoteId. 'includeLocalThread'->true} asDictionary) at:'view'.
check value: ((session at:'contextUsage') = (packet at:'contextUsage')) value:'foreign counts only'.
(session at:'contextUsage') at:'used' put:0.
check value: ((((web value:remoteId value:nil) at:'view') includesKey:'contextUsage') not) value:'web not changed'.
"The opt-in browser view gets two counters, never raw activity or thread metadata."
[ | guest enriched |
    guest := '192.168.1.83'.
    relay executionPeers: {ipA} webChat: 'lan'.
    enriched := (relay chatControlsFor: guest select: remoteId since: (session at:'revision') sending: nil) at:'view'.
    check value: (((enriched at:'execution') at:'options') = models and: [
      (enriched includesKey:'turns') not and: [(enriched includesKey:'localThreadId') not]]) value:'writable LAN catalog'.
    relay executionPeers: {ipA} webChat: 'devices'.
    enriched := (relay chatControlsFor: guest select: remoteId since: (session at:'revision') sending: nil) at:'view'.
    check value: ((enriched at:'contextUsage') = (packet at:'contextUsage')) value:'chat counters'.
    check value: (((enriched at:'execution') at:'options') isEmpty and: [
      (enriched includesKey:'turns') not and: [(enriched includesKey:'localThreadId') not]]) value:'limited incremental view'.
    check value: (((enriched at:'execution') at:'current') = custom) value:'model is visible'
] value.
check value: (((latest value:localId) includesKey:'localThreadId') not) value:'legacy desktop view'.
check value: ((((web value:localId value:nil) at:'view') includesKey:'localThreadId') not) value:'web never sees thread'.
check value: ((((browse value:{'id'->remoteId. 'includeLocalThread'->true} asDictionary) at:'view')
    includesKey:'localThreadId') not) value:'no foreign thread even with same agent name'.
session := (browse value:{'id'->localId. 'includeLocalThread'->true.
    'revision'->((latest value:localId) at:'revision')} asDictionary) at:'view'.
check value: (((session at:'localThreadId')=local threadId) and:[
    (session includesKey:'turns') not and:[(session at:'localThreadId') ~~ local threadId] ]) value:'own thread via unchanged revision'.
refused value:(desktop value:(latest value:remoteId)) value:'busy'.
(Rewire call: ((leaseB at:'call') at:'id')) return:'first answer'.
check value: ((((latest value:remoteId) at:'turns') last at:'answeredAt') = remote lastCall endedAt asUnixTime and: [
    (((web value:remoteId value:nil) at:'view') at:'turns') last = remote turns last ]) value:'desktop and web reply times'.
view := latest value:remoteId.
check value:(view at:'canStartContext') not value:'finalizing'.
refused value:(desktop value:view) value:'busy'.
finishReturned value:leaseB.
view := latest value:remoteId.
check value:(view at:'canStartContext') value:'available when other session busy'.
packet := {'id'->remoteId.'includeLocalThread'->true.'usageThread'->previous.
    'contextUsage'->{'used'->200.'window'->400} asDictionary} asDictionary.
session := (browse value:packet) at:'view'.
check value: (((session at:'contextUsage') at:'used')=24499) value:'foreign backfill ignored'.
session := (relay handle:(b copy at:'op' put:'browse'; addAll:packet; yourself) from:ipB) at:'view'.
check value: (((session at:'contextUsage') at:'used')=200) value:'local backfill'.
packet at:'usageThread' put:'stale'.
(packet at:'contextUsage') at:'used' put:999.
session := (relay handle:(b copy at:'op' put:'browse'; addAll:packet; yourself) from:ipB) at:'view'.
check value: (((session at:'contextUsage') at:'used')=200) value:'obsolete thread ignored'.
turns := remote turns.
packet := desktop value:view.
refused value:(packet copy removeKey:'id';yourself) value:'invalid-request'.
refused value:(packet copy at:'instance' put:'other';yourself) value:'register'.
refused value:(packet copy at:'id' put:localId;yourself) value:'reconnected'.
refused value:(packet copy at:'revision' put:'old';yourself) value:'stale-context'.
refused value:(packet copy at:'message' put:msg;yourself) value:'invalid-request'.
check value:((web value:remoteId value:((context value:view) at:'text' put:'no';yourself)) at:'reason')='invalid-message' value:'mixed operation'.
check value:((send value:remoteId value:(context value:view)) at:'reason')='invalid-message' value:'no browse bypass'.
check value:(remote turns=turns and:[remote threadId=previous]) value:'no partial operations'.

"Reads are snapshots. A client modifying an old response must not change the live session."
session := latest value: remoteId.
(session at: 'turns') last at: 'answer' put: 'changed only on the client'.
check value:(remote turns=turns and:[remote threadId=previous]) value:'response isolation'.
page := relay handle:packet from:ipA.
check value:(page at:'ok') value:'desktop change'.
view := page at:'view'.
check value:((view at:'stored') and:[(view at:'canStartContext') not and:[remote threadId isNil]]) value:'unbound once'.
session := (relay handle:(b copy at:'op' put:'browse'; at:'id' put:remoteId;
    at:'includeLocalThread' put:true; yourself) from:ipB) at:'view'.
check value: (session at:'localThreadId') isNil value:'no stale thread after reset'.
check value: (session includesKey:'contextUsage') not value:'no stale usage after reset'.
check value:((view at:'execution')=state and:[(view at:'binding')~=oldBinding]) value:'profile kept'.
turns last at:'contextAfter' put:true.
check value:(remote turns=turns and:[(view at:'turns')=turns]) value:'exact history plus boundary'.
refused value:packet value:'reconnected'.
refused value:(desktop value:view) value:'no-context'.
check value:((web value:remoteId value:{'request'->UUID new asString. 'binding'->oldBinding. 'text'->'stale'} asDictionary)
    at:'reason')='reconnected' value:'old page refused'.
copy := nodeB session:'开发'.
check value:(copy threadId isNil and:[copy turns=turns]) value:'restored boundary before new call'.
check value:(local threadId notNil and:[local isPending]) value:'other node'.
finish value:a value:ipA value:leaseA value:'untouched'.
check value:((request value:view value:'next') at:'ok') value:'second send'.
leaseB := take value:b value:ipB.
thread := remote threadId.
check value:(((leaseB at:'call') at:'thread') isNil and:[thread notNil and:[thread~=previous and:[(leaseB at:'execution')=custom]]]) value:'fresh lease'.
finish value:b value:ipB value:leaseB value:'second answer'.
view := (web value:remoteId value:nil) at:'view'.
check value:((view includesKey:'execution') not and:[view at:'canStartContext']) value:'web view'.
check value:((request value:view value:'again') at:'ok') value:'third send'.
leaseB := relay handle:(b copy at:'op' put:'take';yourself) from:ipB.
check value:(((leaseB at:'call') at:'thread')=thread) value:'reuse fresh thread'.
start := b copy at:'op' put:'started'; at:'id' put:((leaseB at:'call') at:'id');
    at:'lease' put:(leaseB at:'lease'); at:'turn' put:UUID new asString; at:'thread' put:thread; yourself.
check value:((relay handle:start from:ipB) at:'ok') value:'reuse confirmation'.
finish value:b value:ipB value:leaseB value:'third answer'.
check value:((web value:remoteId value:(context value:view)) at:'reason')='stale-context' value:'stale confirmation'.
page := web value:remoteId value:(context value:(latest value:remoteId)).
check value:(((page at:'view') at:'turns') size=3 and:[remote threadId isNil]) value:'web change'.
copy := nodeB session:'开发'.
check value:(copy turns size=3 and:[copy turns=remote turns and:[
    (copy turns collect:[:t|t at:'contextAfter' ifAbsent:[false]])=#(true false true)]]) value:'two boundaries'.
check value:(((latest value:remoteId) at:'execution')=state and:[(relay status at:'pending') isEmpty]) value:'unchanged settings'.
check value:(local turns size=1 and:[(local turns first includesKey:'contextAfter') not]) value:'untouched sibling'.
[ | browser enriched configure version |
    browser := [:peer :body | relay chatControlsFor: peer select: remoteId since: nil sending: body].
    enriched := (browser value: ipA value: nil) at:'view'.
    check value: ((enriched includesKey:'contextUsage') not) value:'counters cleared on context reset'.
    check value: (((enriched at:'execution') at:'options') = models) value:'trusted catalog'.
    version := (enriched at:'execution') at:'serial'.
    configure := {'op'->'configure'. 'serial'->version. 'settings'->defaults. 'binding'->(enriched at:'binding')} asDictionary.
    check value: (((browser value: ipB value: configure) at:'reason') = 'restricted') value:'read-only peer cannot configure'.
    check value: (((browser value: ipA value: (configure copy at:'binding' put:'stale';yourself)) at:'reason') = 'reconnected') value:'binding guard'.
    check value: (((browser value: ipA value: (configure copy at:'text' put:'unexpected';yourself)) at:'reason') = 'invalid-request') value:'no mixed action'.
    check value: (((browser value: ipA value: (configure copy at:'settings' put:(defaults copy at:'fast' put:true;yourself);yourself)) at:'reason') = 'invalid-profile') value:'capabilities'.
    enriched := (browser value: ipA value: configure) at:'view'.
    check value: (((enriched at:'execution') at:'current') = defaults and: [remote turns size=3]) value:'configured without sending'.
    check value: (((browser value: ipA value: configure) at:'reason') = 'stale-profile') value:'concurrent edit'
] value.
success := true
] ensure: [
    relay handle:(a copy at:'op' put:'leave';yourself) from:ipA.
    relay handle:(b copy at:'op' put:'leave';yourself) from:ipB ].
success ifTrue: ['PASS context: queued, active, finalizing, stale, duplicate, response isolation, desktop/web, profiles, other node, fresh then continued thread, lookup']
