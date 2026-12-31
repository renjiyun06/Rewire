"Run only in an isolated, headless copy with no listeners, after install-session-control.st."
| relay check peer hello node session id read send take report started a b c first second packet
  empty file voice parts mixed wav row asset get retry newWave long marker piece sender |
(Smalltalk imagePath includesSubstring: '/sandbox/workbench/') ifFalse: [self error:'Isolated image only'].
RwMcpServer status = 'Rewire MCP stopped' ifFalse: [ self error: 'stop listeners' ].
relay := RwRelay new.
Rewire classPool at: #Client put: relay.
check := [:ok :why | ok ifFalse: [self error: 'FAIL ',why]].
peer := '192.168.1.81'.
hello := {'op'->'hello'. 'agent'->'QueueProbe'. 'version'->'0.10.0'. 'protocol'->'object-v1'.
    'sessionControl'->1. 'ready'->true. 'machine'->(String new:64 withAll:$q).
    'instance'->(String new:32 withAll:$w)} asDictionary.
check value: ((relay handle:hello from:peer) at:'ok') value:'hello'.
node := relay nodeForAgent:'QueueProbe'.
session := node mainSession. id := session id asString.
read := [ (relay webSessionsFor: peer select:id since:nil sending:nil) at:'view' ].
send := [:text | | msg result |
    msg := {'binding'->(read value at:'binding'). 'text'->text. 'request'->UUID new asString} asDictionary.
    2 timesRepeat:[result := relay webSessionsFor:peer select:id since:nil sending:msg.
        check value:(result includesKey:'view') value:'chat admission'].
    session lastCall ].
take := [ | r | 50 timesRepeat:[r ifNil:[r := (relay instVarNamed:'lock') critical:[relay takeFor:node nodeId].
    r ifNil:[(Delay forMilliseconds:3) wait]]]. r ].
report := [:lease :op :extra | | data |
    data := hello copy at:'op' put:op; at:'id' put:((lease at:'call') at:'id');at:'lease' put:(lease at:'lease');addAll:extra;yourself.
    (relay handle:data from:peer) ].
empty := Dictionary new.
started := [:lease :turn | report value:lease value:'started' value:{'thread'->'T'. 'turn'->turn} asDictionary].
"The test replaces only the provider boundary in a disposable VM."
wav := ByteArray new: 6444.
wav replaceFrom: 1 to: 44 with: #[82 73 70 70 36 25 0 0 87 65 86 69 102 109 116 32 16 0 0 0 1 0 1 0 128 62 0 0 0 125 0 0 2 0 16 0 100 97 116 97 0 25 0 0] startingAt: 1.
RwRelay compile: 'transcribe: blob while: active
    ^ ''你好，三点开会。''' classified: 'speech'.
file := { 'kind'->'file'. 'name'->'备注.mp3'. 'data'->'YWJj' } asDictionary.
voice := { 'kind'->'voice'. 'name'->'voice.wav'. 'data'->(ZnBase64Encoder new encode: wav) } asDictionary.
parts := { {'kind'->'text'. 'text'->'前'} asDictionary. file. voice. {'kind'->'text'.'text'->'后'} asDictionary. voice }.
mixed := [:list :text :nonce | | msg |
    msg := {'binding'->(read value at:'binding'). 'text'->text. 'parts'->list. 'request'->nonce} asDictionary.
    relay handle:(hello copy at:'op' put:'browse'; at:'id' put:id; at:'message' put:msg;yourself) from:peer ].
check value: (((mixed value:{ file copy at:'kind' put:'voice';yourself } value:'' value:UUID new asString) at:'ok') not) value:'forged voice'.
packet := UUID new asString.
2 timesRepeat: [check value:((mixed value:parts value:'前后' value:packet) includesKey:'view') value:'admission'].
a := session lastCall. b := send value:'B'.
check value:(session turns size=2) value:'dedup'.
first := take value.
check value:(((first at:'call') at:'id') = a id) value:'position'.
check value:((started value:first value:'first') at:'ok') value:'start'.
check value:(a textExpected and:[a message selector = #replyTo: and:[a caller method selector = #answerMixed:using:]]) value:'single reply contract'.
check value:((a caller method sourceCode includesSubstring:'原始转录') and:[a caller method sourceCode includesSubstring:'专有名词']) value:'caller guidance'.
c := STONJSON fromString:a message arguments first.
check value:((c collect: [:p| p at:'kind']) asArray = #('text' 'file' 'voice' 'text' 'voice')) value:'argument order'.
check value:((c first at:'text')='前' and:[(c fourth at:'text')='后' and:[(c second at:'name')='备注.mp3']]) value:'text and file'.
check value:((c third at:'transcript')='你好，三点开会。' and:[(c fifth at:'transcript')='你好，三点开会。']) value:'raw transcripts'.
check value:(c noneSatisfy: [:p| #('id' 'corrected' 'data' '_blobs') anySatisfy: [:k| p includesKey:k]]) value:'only message metadata'.
check value: ([a return:#('one' 'two').false] on: Error do:[:e| true]) value:'no correction array'.
row := session turns first.
check value:((row includesKey:'_blobs') not and:[((STONJSON toString:row) includesSubstring:'YWJj') not]) value:'no raw files'.
check value:(((row at:'parts') collect: [:p| p at:'kind']) = #('text' 'file' 'voice' 'text' 'voice')) value:'order'.
check value:(((row at:'parts') third at:'transcript')='你好，三点开会。' and:[((row at:'parts') third includesKey:'corrected') not]) value:'original only'.
row := session displayTurns first.
check value:((row at:'question')='前【附件 · 备注.mp3】【语音】后【语音】') value:'display fallback order'.
check value:(((STONJSON toString:row) includesSubstring:'你好') not) value:'display excludes speech text'.
check value:(((relay publicCallFor: (relay instVarNamed:'jobs') first) at:'summary')=(row at:'question')) value:'safe queue preview'.
check value:((a attachmentAt:2) = 'abc' asByteArray) value:'file access'.
asset := ((row at:'parts') third at:'id').
check value:(((session mediaBlob:asset) includesKey:#bytes) not and:[
    (session mediaBlob:asset) at:#voiceFile ifPresent:[:key|key=asset] ifAbsent:[false]]) value:'desktop voice offloaded'.
check value:((a attachmentAt:3) = wav) value:'voice attachment access'.
get := hello copy at:'op' put:'media'; at:'id' put:id; at:'asset' put:asset; yourself.
check value:((ZnBase64Encoder new decode:((relay handle:get from:peer) at:'data')) = wav) value:'playback'.
check value:(((relay handle:get from:'192.168.1.99') at:'ok') not) value:'peer gate'.
a return:'答复'.
check value:(((relay instVarNamed:'lock') critical:[relay takeFor:node nodeId]) isNil) value:'lease held'.
report value:first value:'done' value:empty.
((session mixedRow:a id) at:'parts') third at:'corrected' put:'历史纠正内容'.
check value:(((STONJSON toString:session displayTurns) includesSubstring:'历史纠正内容') not) value:'hide legacy correction'.
check value:((((session turns first at:'parts') third at:'corrected')='历史纠正内容') and:[((session turns first at:'parts') third at:'transcript')='你好，三点开会。']) value:'keep internal records'.
check value:((session turns first at:'answer')='答复' and:[session turns size=2]) value:'one response'.
second := take value.
check value:(((second at:'call') at:'id') = b id) value:'next is B without extra turn'.
started value:second value:'second'.
b return:'ok'. report value:second value:'done' value:empty.
mixed value:{file} value:'' value:UUID new asString.
first := take value. started value:first value:'files'.
check value:(session lastCall message selector = #replyTo:) value:'manual mp3 skips ASR'.
session lastCall return:'ok'. report value:first value:'done' value:empty.
RwRelay compile: 'transcribe: blob while: active self error: ''mock offline''' classified:'speech'.
mixed value:{voice} value:'' value:UUID new asString.
20 timesRepeat:[session lastCall isDone ifFalse:[(Delay forMilliseconds:10) wait]].
check value:((session turns last at:'phase') = 'retry' and:[session lastCall isDone]) value:'stop on ASR error'.
RwRelay compile: 'transcribe: blob while: active
    ((blob includesKey:#bytes) or:[(RwSession mediaContents:blob) size ~= 6444])
        ifTrue:[self error: ''Expected the original from disk''].
    ^ ''好''' classified:'speech'.
retry := hello copy at:'op' put:'retry-speech'; at:'id' put:id;at:'turn' put:session lastCall id;at:'binding' put:(read value at:'binding');yourself.
check value:((relay handle:retry from:peer) at:'ok') value:'retry'.
check value:((relay handle:retry from:peer) at:'ok') not value:'stale retry'.
first := take value. started value:first value:'retry'.
check value:(session lastCall message selector=#replyTo: and:[(session lastCall question includesSubstring:'好') and:[session lastCall textExpected]]) value:'retry directly answers'.
session lastCall failWith:'business failed'. report value:first value:'done' value:empty.
check value:(session turns size=4 and:[(session turns last at:'phase')='failed']) value:'failure after dispatch does not retry ASR'.
retry at:'turn' put:session lastCall id.
check value:((relay handle:retry from:peer) at:'ok') not value:'no replay after dispatch'.
RwRelay compile:'transcribe: blob while: active ^ String new:40000 withAll:$好' classified:'speech'.
"Use synthetic audio, never dispatch a real upload. Match the desktop's block protocol."
newWave := [ :size :low | | samples |
    samples := ByteArray new: size.
    samples replaceFrom: 1 to: 44 with: wav startingAt: 1.
    low ifTrue: [ samples replaceFrom: 25 to: 32 with: #[64 31 0 0 128 62 0 0] startingAt: 1 ].
    samples unsignedLongAt: 5 put: size - 8 bigEndian: false.
    samples unsignedLongAt: 41 put: size - 44 bigEndian: false.
    samples at: size put: 91.
    samples ].
check value: ((relay validateVoice: (newWave value: 288000044 value: true)) = 18000000) value: 'exact five hours'.
check value: ([relay validateVoice: (newWave value: 288000046 value: true). false] on: Error do:[:e|true]) value: 'extra sample'.
check value: ((relay validateVoice: (newWave value: 500000000 value: false)) = 15624998) value: '500 MB exact'.
check value: ([relay validateVoice: (newWave value: 500000002 value: false). false] on: Error do:[:e|true]) value: 'oversized WAV'.
long := newWave value: 9600044 value: false.
packet := UUID new asString.
marker := { 'kind'->'voice'. 'name'->'voice.wav'. 'upload'->true. 'size'->long size } asDictionary.
parts := {file. marker}.
piece := [ :offset | | stop |
    stop := offset + 786432 min: long size.
    hello copy at:'op' put:'voice-block'; at:'id' put:id; at:'binding' put:(read value at:'binding');
        at:'request' put:packet; at:'position' put:2; at:'size' put:long size; at:'offset' put:offset;
        at:'data' put:(ZnBase64Encoder new encode: (long copyFrom: offset+1 to: stop)); yourself ].
check value: (((relay handle:(piece value:786432) from:peer) at:'ok') not) value:'out of order'.
check value: (((relay handle:(piece value:0) from:'192.168.1.99') at:'ok') not) value:'peer mismatch'.
check value: (((relay handle:((piece value:0) at:'binding' put:'stale';yourself) from:peer) at:'ok') not) value:'wrong binding'.
check value: (((relay handle:((piece value:0) at:'size' put:500000002;yourself) from:peer) at:'ok') not) value:'too large'.
check value: ((relay handle:(piece value:0) from:peer) at:'ok') value:'partial'.
check value: (((mixed value:parts value:'' value:packet) at:'ok') not) value:'incomplete file'.
check value: (((relay handle:(piece value:1572864) from:peer) at:'ok') not) value:'gap'.
check value: (session turns size=4) value:'no partial turn'.
sender := (relay instVarNamed:'online') at: node nodeId.
(sender at: #voiceUpload) at: #updated put: Time millisecondClockValue - 301000.
relay expire.
check value: ((sender includesKey: #voiceUpload) not) value:'expire partial'.
0 to: long size - 1 by: 786432 do: [ :offset |
    check value: (((relay handle:(piece value:offset) from:peer) at:'next') = (offset+786432 min: long size)) value:'ack' ].
check value: (((mixed value:parts value:'' value:UUID new asString) at:'ok') not) value:'wrong request'.
check value: (((mixed value:{marker. file} value:'' value:packet) at:'ok') not) value:'wrong position'.
2 timesRepeat: [check value:((mixed value:parts value:'' value:packet) includesKey:'view') value:'long admission'].
check value: ((sender includesKey:#voiceUpload) not and:[session turns size=5]) value:'consumed once'.
first := take value. started value:first value:'long'.
row := session turns last.
check value: (((row at:'parts') second at:'millis')=300000) value:'five minutes'.
asset := ((row at:'parts') second at:'id').
check value:(((session mediaBlob:asset) at:#size)=long size) value:'long audio file'.
get := hello copy at:'op' put:'media'; at:'id' put:id; at:'asset' put:asset; yourself.
check value: (((relay handle:get from:peer) at:'ok') not) value:'no huge response'.
0 to: long size - 1 by: 786432 do: [ :offset | | slice |
    slice := relay handle:(get copy at:'offset' put:offset;yourself) from:peer.
    check value: ((slice at:'size')=long size and:[(slice at:'offset')=offset]) value:'bounds'.
    check value: ((ZnBase64Encoder new decode:(slice at:'data')) = (long copyFrom:offset+1 to:(offset+786432 min:long size))) value:'lossless playback' ].
check value:(session currentCall question size>40000 and:[session currentCall message selector=#replyTo:]) value:'long raw transcript'.
session currentCall return:'done'. report value:first value:'done' value:empty.
check value:(take value isNil) value:'no second call'.
'PASS five-hour and 500 MB boundaries, staged upload, lost ack, playback, expiry, long raw transcript, one ordered reply and retries'
