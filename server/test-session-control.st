"Run only in an isolated, headless copy with no listeners, after install-session-control.st."
| relay check peer hello node session id read control send view take report started pause resume old a b c d
  other first second packet job worker empty snapshot value |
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
control := [:op | | v | v := read value.
    {'op'->op. 'binding'->(v at:'binding'). 'controlVersion'->((v at:'control') at:'version')} asDictionary ].
pause := [relay webSessionsFor:peer select:id since:nil sending:(control value:'pause')].
resume := [relay handle:(hello copy at:'op' put:'resume';at:'id' put:id;at:'binding' put:(read value at:'binding');
            at:'controlVersion' put:((read value at:'control') at:'version');removeKey:'machine';removeKey:'version';
            removeKey:'protocol';removeKey:'ready';removeKey:'sessionControl' ifAbsent:[];yourself) from:peer].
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
check value:(session isOnline and:[session isIdle and:[session isPaused not]]) value:'initial'.
old := control value:'pause'.
a := send value:'A'. first := take value.
check value: ((session turns first at: 'at') = a startedAt asUnixTime and: [
    (session turns first includesKey: 'answeredAt') not ]) value: 'admission has no reply time'.
check value: ((started value:first value:'one') at:'ok') value:'start'.
b := send value:'B'. c := send value:'C'.
check value:(session turns size=3 and:[session waitingCalls = {b.c}]) value:'FIFO and nonce'.
check value:((((pause value at:'view') at:'control') at:'paused') and:[session isPaused]) value:'pause'.
check value:((relay webSessionsFor:peer select:id since:nil sending:old) at:'reason') = 'stale-control' value:'stale control'.
d := send value:'D'.
check value:((report value:first value:'beat' value:empty) at:'pause') value:'interrupt requested'.
check value:((report value:first value:'paused' value:{'thread'->'T'.'turn'->'wrong'} asDictionary) at:'ok') not value:'wrong receipt'.
snapshot := (read value at:'control').
check value:(((snapshot at:'currentCall') at:'state')='pausing' and:[(snapshot at:'waitingCalls') size=3]) value:'visible queue'.
check value:((report value:first value:'paused' value:{'thread'->'T'.'turn'->'one'} asDictionary) at:'ok') value:'ack'.
check value:(session currentCall == a and:[a state = #suspended and:[session isBusy and:[a caller notNil and:[session waitingCalls = {b.c.d}]]]]) value:'frame kept'.
check value:(session sessionStatus at:#currentCall)==a value:'snapshot'.
check value:(session lastCall == d and:[take value isNil]) value:'no work while paused'.
other := node session:'other'. worker := other askAsync:'other'.
packet := take value. check value:((packet at:'call') at:'id')=worker id value:'unrelated session'.
report value:packet value:'fail' value:{'text'->'expected test failure'} asDictionary.
check value:((resume value at:'ok') and:[session isPaused not]) value:'desktop resume'.
second := take value.
check value:((second at:'resume') and:[((second at:'call') at:'id')=a id and:[((second at:'call') at:'thread')='T']]) value:'same call thread'.
check value:((report value:first value:'done' value:empty) at:'ok') not value:'ignore old completion'.
started value:second value:'two'.
a return:'A answer'.
check value: (((read value at: 'turns') first at: 'answeredAt') = a endedAt asUnixTime and: [
    (session turns allButFirst noneSatisfy: [:t | t includesKey: 'answeredAt']) ]) value: 'stamp only the delivered reply'.
check value:(take value isNil and:[a value='A answer']) value:'no overlap during shutdown'.
check value:((session turns first at:'answer')='A answer' and:[(session turns last at:'state')='queued']) value:'response to correct turn'.
report value:second value:'done' value:empty.
check value:session currentCall isNil value:'current cleared'.
{b.c.d} do:[:each | | lease |
    lease := take value.
    check value:(((lease at:'call') at:'id')=each id and:[(lease includesKey:'resume') not]) value:'order after resume'.
    started value:lease value:each id.
    each return:each question.
    report value:lease value:'done' value:empty ].
check value:(session isIdle and:[session isPending not]) value:'drained'.
session pause.
b := send value:'idle pause'.
job := (relay instVarNamed:'jobs') first.
job at:#queued put: (job at:#queued)-2000000.
job at:#pausedAt put:(job at:#pausedAt)-2000000.
check value:(session currentCall isNil and:[session waitingCalls={b} and:[b isDone not]]) value:'pause freezes deadline'.
session resume. first := take value.
check value:(first includesKey:'resume') not value:'idle pause sends fresh input'.
session pause. session resume.
check value:((report value:first value:'held' value:empty) at:'ok') value:'hold before turn'.
second := take value. check value:(second includesKey:'resume') not value:'no fake continuation'.
started value:second value:'three'.
session pause. session resume.
check value:((report value:second value:'beat' value:empty) at:'pause') value:'fast resume retains interrupt'.
check value:take value isNil value:'wait for ack'.
b return:'winning result'.
report value:second value:'paused' value:{'thread'->'T'.'turn'->'three'} asDictionary.
check value:(session isIdle and:[b value='winning result']) value:'result wins'.
session pause. c := send value:'saved'.
check value:((relay handle:(hello copy at:'op' put:'leave';yourself) from:peer) at:'ok') value:'leave'.
view := read value.
check value:(session isOnline not and:[(view at:'turns') size = 6 and:[(view at:'control') at:'paused']]) value:'offline history'.
relay handle:hello from:peer.
check value:(session isOnline and:[session isPaused and:[take value isNil]]) value:'reconnect stays paused'.
c cancel. check value:session isIdle value:'cancel queued during pause'.
check value: ((session turns last at: 'answeredAt') = c endedAt asUnixTime)
    value: 'cancellation notice has its own timestamp'.
session resume.
Rewire route:#programProbe toNode:node.
worker := Rewire session:#programProbe.
worker pause.
[ value := worker ask: 'program call' ] fork.
(Delay forMilliseconds:40) wait.
check value:(value isNil and:[worker waitingCalls size=1]) value:'blocking caller'.
worker resume. first := take value. started value:first value:'four'.
worker pause.
report value:first value:'paused' value:{'thread'->'T'.'turn'->'four'} asDictionary.
check value:(worker currentCall caller notNil and:[value isNil]) value:'caller still blocked'.
worker resume. second := take value. started value:second value:'five'.
worker currentCall return:'delivered'.
report value:second value:'done' value:empty.
(Delay forMilliseconds:40) wait.
check value:(value='delivered' and:[worker isIdle]) value:'blocking caller got exactly one result'.
"A legacy executor can honor an idle pause because it has no lease to interrupt."
hello removeKey:'sessionControl'.
check value:((relay handle:hello from:peer) at:'ok') value:'legacy hello'.
check value:((read value at:'control') at:'supported') value:'legacy idle gate'.
check value:(((pause value at:'view') at:'control') at:'paused') value:'legacy idle pause'.
b := send value:'old client queue'.
check value:(take value isNil and:[session waitingCalls={b}]) value:'legacy queue held'.
check value:(resume value at:'ok') value:'legacy resume'.
first := take value.
check value:((first at:'call') at:'id')=b id value:'legacy take'.
check value:((pause value at:'reason')='upgrade-required' and:[session isPaused not]) value:'legacy leased gate'.
report value:first value:'fail' value:{'text'->'done with legacy test'} asDictionary.
check value:(session isIdle and:[(read value at:'control') at:'supported']) value:'legacy idle again'.
check value: ((session turns last at:'answeredAt') = b endedAt asUnixTime) value: 'failed call time'.
[ | probe completed pending before |
    probe := RwSession new initializeId: #timeProbe.
    completed := RwCall for: probe prompt: 'first'.
    completed instVarNamed: 'startedAt' put: (DateAndTime now - 1 day).
    probe remember: completed.
    completed complete: 'delivered'.
    before := probe turns first.
    check value: ((before at:'at') = completed startedAt asUnixTime and: [
        (before at:'answeredAt') > (before at:'at') ]) value: 'independent send and reply dates'.
    pending := RwCall for: probe prompt: 'pending'.
    probe remember: pending.
    probe afterRestart.
    check value: (probe turns first = before and: [
        (probe turns last at:'state') = 'failed' and: [
        (probe turns last at:'answeredAt') >= pending startedAt asUnixTime ] ]) value: 'restart timestamps only its notice'
] value.
'PASS session controls, interrupted FIFO, stale receipt, paused time, synchronous caller, offline history, legacy gate, message times'
