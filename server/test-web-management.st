"Only run in a disposable image. Exercise the real browser handler without opening sockets."
| relay check phone server models register request first second owner page creation read result
  profile change options created serial peer binding groupOf original directAccess |
((Smalltalk imagePath endsWith:'/sandbox/workbench/Rewire.image') and:[
    RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse:[ self error:'Sandbox only' ].
check := [:ok :why | ok ifFalse:[ self error:'FAIL ',why ]].
relay := RwRelay new.
Rewire classPool at:#Sessions put:Dictionary new; at:#Client put:relay.
phone := '192.168.1.83'.
peer := phone.
server := RwMcpServer new.
models := { {'id'->'gpt-6.3-astra'.'efforts'->#('low' 'high'). 'fast'->false} asDictionary.
            {'id'->'gpt-6.2-sol'.'efforts'->#('low' 'high' 'xhigh'). 'fast'->true} asDictionary }.
register := [:ip | | hello |
    hello := {'op'->'hello'. 'agent'->'Work'. 'version'->'0.19.0'. 'protocol'->'object-v1'.
        'ready'->true. 'sessionControl'->1. 'executionVersion'->1. 'models'->models.
        'machine'->((UUID new asString copyWithout:$-),(UUID new asString copyWithout:$-)).
        'instance'->(UUID new asString copyWithout:$-)} asDictionary.
    check value:((relay handle:hello from:ip) at:'ok') value:'register' ].
register value:'192.168.1.81'.
first := relay nodeForAgent:'Work'.
register value:'192.168.1.82'.
second := (Rewire nodesForAgent:'Work') detect:[:n|n ~~ first].
owner := second nodeId.
original := first mainSession executionProfile.
request := [:tls :id :body :status | | origin host req reply |
    host := tls ifTrue:[RwMcpServer browserAuthority] ifFalse:[RwMcpServer authority].
    origin := (tls ifTrue:['https://'] ifFalse:['http://']),host.
    req := body ifNil:[ZnRequest get:origin,'/node/sessions'] ifNotNil:[ZnRequest post:origin,'/node/sessions'].
    req headers at:'Host' put:host; at:ZnConstants remoteAddressHeader put:peer;
        at:'X-Rewire' put:'node-sessions'; at:'X-Rewire-View' put:'chat-controls-v1';
        at:'Sec-Fetch-Site' put:'same-origin'.
    id ifNotNil:[req headers at:'X-Rewire-Session' put:id].
    body ifNotNil:[req headers at:'Origin' put:origin. req entity:(ZnEntity json:(STONJSON toString:body))].
    reply := server browserRequest:req secure:tls.
    check value:(reply statusLine code = status) value:('expected ',status asString,' got ',reply statusLine code asString).
    status = 403 ifFalse:[ STONJSON fromString:reply contents ] ].
read := [:id|request value:true value:id value:nil value:200].
groupOf := [:data| (data at:'groups') detect:[:g| (g at:'sessions') anySatisfy:[:s|(s at:'id')=owner]]].
options := [:data | ((data at:'view') at:'execution') at:'options'].
relay executionPeers:#('192.168.1.81') webChat:'devices'.
directAccess := RwMcpServer allowsExecutionFrom:phone.
page := read value:owner.
check value:((groupOf value:page) includesKey:'agentVersion') not value:'no desktop version on read-only web'.
check value:((options value:page) isEmpty and:[((groupOf value:page) includesKey:'createBinding') not]) value:'read-only controls'.
peer := '192.168.1.81'.
check value:((options value:(read value:owner)) size=2) value:'enrolled desktop'.
peer := phone.
relay executionPeers:#('192.168.1.81') webChat:'lan'.
page := read value:nil.
binding := (groupOf value:page) at:'createBinding'.
check value:((groupOf value:page) includesKey:'agentVersion') not value:'no desktop version on writable web'.
creation := {'op'->'create-session'. 'binding'->binding. 'name'->'会话 02'. 'icon'->'compass'} asDictionary.
request value:true value:owner value:(creation copy at:'name' put:'会话 01'; yourself) value:409.
check value:(((request value:true value:first nodeId value:creation value:409) at:'reason')='reconnected') value:'different owner'.
request value:true value:nil value:creation value:409.
request value:true value:owner value:(creation copy at:'icon' put:'unknown'; yourself) value:409.
request value:true value:owner value:(creation copy at:'text' put:'unexpected'; yourself) value:409.
check value:(second sessions size=1 and:[first sessions size=1]) value:'rejected writes'.
page := request value:true value:owner value:creation value:200.
created := (page at:'view') at:'id'.
check value:(created ~= owner and:[second sessions size=2 and:[first sessions size=1]]) value:'target computer'.
check value:(((groupOf value:page) at:'sessions') anySatisfy:[:s|
    (s at:'id')=created and:[(s at:'name')='会话 02' and:[(s at:'icon')='compass']]]) value:'identity'.
check value:(((page at:'view') at:'turns') isEmpty and:[
    #('machine' 'instance' 'thread' 'localThread') noneSatisfy:[:k|(STONJSON toString:page) includesSubstring:('"',k,'":')]]) value:'sanitized new session'.
check value:(((request value:false value:owner value:creation value:409) at:'reason')='session-exists') value:'duplicate'.
request value:true value:created value:(creation copy at:'name' put:'wrong'; yourself) value:409.
check value:((options value:page) size=2) value:'LAN model choices'.
profile := {'model'->'gpt-6.2-sol'. 'effort'->'xhigh'. 'fast'->true} asDictionary.
serial := ((page at:'view') at:'execution') at:'serial'.
change := {'op'->'configure'.'settings'->profile. 'serial'->serial. 'binding'->((page at:'view') at:'binding')} asDictionary.
request value:true value:created value:(change copy at:'binding' put:'stale'; yourself) value:409.
request value:true value:created value:(change copy at:'settings' put:(profile copy at:'model' put:'unsupported';yourself); yourself) value:409.
request value:false value:created value:change value:200.
result := ((read value:created) at:'view') at:'execution'.
check value:((result at:'serial')= (serial+1) and:[(result at:'current')=profile]) value:'saved settings read back over TLS'.
check value:(((request value:true value:created value:change value:409) at:'reason')='stale-profile') value:'stale version'.
"Web write scope must neither enroll this phone nor change the separate direct LAN policy."
check value:((relay allowsExecutionFrom:phone) not and:[
    (RwMcpServer allowsExecutionFrom:phone) = directAccess and:[
    (RwMcpServer allowsExecutionFrom:'203.0.113.19') not ]]) value:'agent and MCP policy unchanged'.
relay executionPeers:#('192.168.1.81') webChat:'devices'.
request value:false value:owner value:creation value:403.
request value:true value:created value:change value:403.
page := read value:created.
check value:((options value:page) isEmpty and:[((groupOf value:page) includesKey:'createBinding') not and:[
    first mainSession executionProfile=original]]) value:'restored read-only state'.
check value:(second sessions size=2 and:[(relay instVarNamed:'jobs') isEmpty]) value:'no extra sessions or tasks'.
'PASS same-name computers, create, duplicates, binding, model, effort, Fast, stale edits, HTTP/HTTPS and read-only policy'
