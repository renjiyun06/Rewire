"Private relay and sessions with a local transcription stub and a disposable voice directory."
| rc |
(Smalltalk imageDirectory parent basename = 'sandbox' and: [
    RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse: [ self error: 'Sandbox only' ].
rc := RwRelay newAnonymousSubclass.
rc compile: 'startWatchdog ^self'.
rc compile: 'directoryEntries ^ online values asArray'.
rc compile: 'webGroupsFor: peer ^#()'.
rc compile: 'publishedSessionAt: id ^ profiles at: id ifAbsent: [nil]'.
rc compile: 'recordForSessionId: id ^ online at: id ifAbsent: [nil]'.
rc compile: 'transcribe: blob while: active ^ ''模拟语音'''.
rc compile: 'answerMixed: text using: session profiles at: #received put: (STONJSON fromString: text)'.

[ | relay session record id binding req base wav send post file voice text answer row parts bin packet check chunk baseData pending bad sc page ack |
check := [:ok :why| ok ifFalse:[self error: why]].
relay := rc new.
id:='node_', (String new:56 withAll:$a).
sc:=RwSession newAnonymousSubclass.
sc compile: 'canStartNewContext ^false'.
sc compile: 'executionProfile ^Dictionary new'.
session:=(sc identifiedBy:id) initializeNode: #mock key:'main'.
record:={#binding->'bound'. #node->#mock. #name->'mock'. #peer->'test'. #ready->true. #last->Time millisecondClockValue. #nodeId->id} asDictionary.
(relay instVarNamed:'profiles') at:id put:session.
(relay instVarNamed:'online') at:id put:record.
binding:='bound/', id.
req:=UUID new asString.
base:={'request'->req. 'binding'->binding} asDictionary.
post:=[:msg | relay webMedia: msg from: 'test' session:id].
send:=[:p :kind :bs |post value:(base copy at:'op' put:'web-block';at:'position' put:p;at:'kind' put:kind;at:'size' put:bs size;at:'offset' put:0;at:'data' put:(ZnBase64Encoder new encode:bs);yourself)].
wav:=ByteArray new:6444.
wav replaceFrom:1 to:44 with: #[82 73 70 70 36 25 0 0 87 65 86 69 102 109 116 32 16 0 0 0 1 0 1 0 128 62 0 0 0 125 0 0 2 0 16 0 100 97 116 97 0 25 0 0] startingAt:1.
text:={'kind'->'text'. 'text'->'文字'} asDictionary.
voice:={'kind'->'voice'. 'name'->'voice.wav'. 'size'->6444} asDictionary.
file:={'kind'->'file'. 'name'->'a.txt'. 'size'->3} asDictionary.
packet:=base copy at:'op' put:'web-send';at:'text' put:'文字';at:'parts' put:{voice. text. file};yourself.
check value:((post value:packet) at:'reason')='invalid-attachment' value:'must stage'.
check value:((relay chatControlsFor:'192.168.1.90' select:id since:nil sending:packet) at:'reason')='restricted' value:'read-only'.
check value:((post value:(packet copy at:'op' put:'web-media';at:'asset' put:'test';at:'offset' put:0;yourself)) at:'reason')='missing' value:'missing media'.
check value:((relay sendMain:(packet copy removeKey:'op';yourself) session:session record:(record copy at:#source put:'网页对话';yourself))='invalid-message') value:'no plain bypass'.
baseData:=base copy at:'op' put:'web-block';at:'position' put:1; at:'kind' put:'file';at:'size' put:8388609;at:'data' put:'';at:'offset' put:0;yourself.
check value:((post value:baseData) at:'reason')='invalid-attachment' value:'over limit'.
chunk:=ByteArray new:393216 withAll:33.
baseData at:'size' put:393218;at:'offset' put:393216;at:'data' put:'YWI='.
check value:((post value:baseData) at:'reason')='invalid-attachment' value:'gap'.
baseData at:'offset' put:0;at:'data' put:(ZnBase64Encoder new encode:chunk).
check value:((post value:baseData) at:'next')=393216 value:'full block'.
check value:((post value:packet) at:'reason')='invalid-attachment' value:'incomplete upload'.
check value:session turns isEmpty value:'incomplete state'.
post value:baseData.
baseData at:'offset' put:393216;at:'data' put:'YWI='.
check value:((post value:baseData) at:'next')=393218 value:'last block'.
check value:((post value:baseData) at:'reason')='invalid-attachment' value:'no double append'.
check value:((post value:(base copy at:'op' put:'web-discard';yourself)) at:'ok') value:'discard'.
send value:1 value:'file' value:#[1].
pending:=(record at:#webUploads) values first.
pending at:#updated put:Time millisecondClockValue - 300010.
relay expire.
check value:(record at:#webUploads) isEmpty value:'expiry'.
check value:session turns isEmpty value:'nothing sent'.
send value:1 value:'voice' value:(ByteArray new:6444).
bad:=packet copy at:'parts' put:{voice}; at:'text' put:''; yourself.
check value:((post value:bad) at:'reason')='invalid-attachment' value:'invalid wav'.
check value:session turns isEmpty value:'reject forged voice'.
check value:((post value:(packet copy at:'binding' put:'stale';yourself)) at:'reason')='reconnected' value:'binding'.
check value:((send value:1 value:'voice' value:wav) at:'next')=6444 value:'voice'.
check value:((send value:3 value:'file' value:#[97 98 99]) at:'next')=3 value:'file'.
check value:session turns isEmpty value:'no early send'.
check value:((relay webMedia:packet from:'other' session:id) at:'reason')='invalid-attachment' value:'peer'.
relay executionPeers: #('192.168.1.90') webChat:'devices'.
page:=[:msg | relay chatControlsFor:'192.168.1.90' select:id since:nil sending:msg].
check value:((page value:packet) at:'reason')='invalid-attachment' value:'request scoped to peer'.
post value:(base copy at:'op' put:'web-discard';yourself).
{1->wav. 3->#[97 98 99]} do:[:pair | | data |
 data:=base copy at:'op' put:'web-block';at:'position' put:pair key;at:'kind' put:(pair key=1 ifTrue:['voice'] ifFalse:['file']);at:'size' put:pair value size;at:'offset' put:0;at:'data' put:(ZnBase64Encoder new encode:pair value);yourself.
 check value:((page value:data) at:'ok') value:'browser block'].
answer:=page value:packet.
check value:(answer includesKey:'view') value:answer printString.
ack:=((answer at:'view') at:'turns') first.
check value:((ack at:'request')=req and:[(ack includesKey:'_blobs') not]) value:'receipt'.
check value:((page value:packet) includesKey:'view') value:'dedup'.
check value:session turns size=1 value:'one turn'.
100 timesRepeat:[ ((relay instVarNamed:'profiles') includesKey:#received)
    ifFalse:[(Delay forMilliseconds:5) wait] ].
parts:=(relay instVarNamed:'profiles') at:#received.
check value:((parts first at:'transcript')='模拟语音' and:[(parts second at:'text')='文字' and:[(parts last at:'name')='a.txt']]) value:'preserves mixed input'.
row:=session displayTurns first.
check value:(((row at:'parts') first includesKey:'transcript') not and:[((row at:'question') includesSubstring:'模拟语音') not]) value:'no transcript in chat'.
parts:=row at:'parts'.
check value:((parts first at:'millis')=200 and:[(row at:'phase')='processing']) value:'wav'.
check value:((row includesKey:'_blobs') not and:[(session mediaBytes:(parts first at:'id'))=wav]) value:'media'.
check value:(((session mediaBlob:(parts first at:'id')) includesKey:#bytes) not) value:'browser voice offloaded'.
bin:=page value:(base copy at:'op' put:'web-media';at:'asset' put:(parts first at:'id');at:'offset' put:0;yourself).
check value:((ZnBase64Encoder new decode:(bin at:'data'))=wav) value:'browser voice playback'.
bin:=page value:(base copy at:'op' put:'web-media';at:'asset' put:(parts last at:'id');at:'offset' put:0;yourself).
check value:(bin at:'data')='YWJj' value:'download'.
check value:(record at:#webUploads) isEmpty value:'cleanup'.
{#passed. row at:'question'. (relay instVarNamed:'jobs') first at:#source} ] value
