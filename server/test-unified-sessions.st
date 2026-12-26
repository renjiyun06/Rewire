"Run in a disposable 0.10.0 sandbox after install-unified-sessions.st. No actual worker."
| check relay peer hello node desktop program other fake models profile prefs packet read
  call take report view stable page nonce before detached saved handle |
((Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image') and: [
    RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse: [ self error: 'Sandbox only' ].
check := [ :test :label | test ifFalse: [ self error: 'FAIL ', label ] ].
"This process uses a fresh directory and relay, even if its source image contained sessions."
relay := RwRelay new.
Rewire classPool at: #Sessions put: Dictionary new; at: #Client put: relay.
peer := '192.168.1.87'.
models := { { 'id' -> 'gpt-6.3-astra'. 'efforts' -> #('low' 'high'). 'fast' -> true } asDictionary }.
hello := { 'op' -> 'hello'. 'machine' -> (String new: 64 withAll: $z).
    'instance' -> (UUID new asString copyWithout: $-). 'agent' -> 'Probe'. 'version' -> '0.10.0'.
    'ready' -> true. 'protocol' -> 'object-v1'. 'executionVersion' -> 1. 'models' -> models.
    'sessionControl' -> 1 } asDictionary.
handle := [ :data | relay handle: data from: peer ].
check value: ((handle value: hello) at: 'ok') value: 'register'.
node := relay nodeForAgent: 'Probe'.
desktop := node mainSession.
stable := desktop id asString.
program := Rewire session: #main.
other := node session: 'review'.
Rewire route: #main toNode: node.
check value: (program ~~ desktop and: [ program name = desktop name ]) value: 'same label'.
check value: (Rewire sessions size = 3 and: [ Rewire sessions allSatisfy: [ :s |
    s class == RwSession and: [ (Rewire sessionAt: s id) == s and: [ (Rewire session: s id asString) == s ] ] ] ])
    value: 'one directory and class'.
fake := 'node_', (String new: 56 withAll: $z).
check value: ((Rewire sessionAt: fake) isNil and: [ (Rewire sessionAt: 'unknown') isNil and: [
    [ Rewire session: fake. false ] on: Error do: [ :e | e messageText = 'Unknown session id' ] ] ]) value: 'unknown id'.
check value: (Rewire sessions size = 3) value: 'no phantom'.
read := [ (handle value: (hello copy at: 'op' put: 'browse'; at: 'id' put: stable; yourself)) at: 'view' ].
page := relay webSessionsFor: peer select: nil since: nil sending: nil.
check value: (((page at: 'groups') first at: 'sessions') size = 2) value: 'program stays private'.
check value: (desktop beginNewContext = 'no-context') value: 'no thread yet'.
prefs := { 'model' -> 'gpt-6.3-astra'. 'effort' -> 'low'. 'fast' -> true } asDictionary.
profile := desktop executionProfile.
check value: (desktop executionSettings: prefs ifVersion: (profile at: 'serial')) isNil value: 'configure'.
check value: ((read value at: 'execution') = desktop executionProfile) value: 'same desktop settings'.
check value: ((desktop executionSettings: prefs ifVersion: 0) = 'stale-profile') value: 'no stale write'.
check value: ((desktop executionSettings: (prefs copy at: 'model' put: 'bad'; yourself)) = 'invalid-profile')
    value: 'unsupported model'.
check value: (program executionSettings ~= prefs and: [ (program executionSettings: prefs) isNil ])
    value: 'separate profile on same worker'.
detached := desktop executionProfile.
(detached at: 'current') at: 'fast' put: false.
(detached at: 'options') first at: 'fast' put: false.
check value: ((desktop executionSettings at: 'fast') and: [ (desktop executionProfile at: 'options') first at: 'fast' ])
    value: 'detached settings'.
take := [ | result |
    50 timesRepeat: [ result ifNil: [ result := (relay instVarNamed: 'lock') critical: [ relay takeFor: node nodeId ].
        result ifNil: [ (Delay forMilliseconds: 3) wait ] ] ]. result ].
report := [ :lease :op :thread | (handle value: (hello copy at: 'op' put: op; at: 'id' put: ((lease at: 'call') at: 'id');
    at: 'lease' put: (lease at: 'lease'); at: 'thread' put: thread; at: 'turn' put: (lease at: 'lease'); yourself)) at: 'ok' ].
nonce := UUID new asString.
packet := { 'binding' -> (read value at: 'binding'). 'text' -> 'first'. 'request' -> nonce } asDictionary.
desktop pause.
view := (relay webSessionsFor: peer select: stable since: nil sending: packet) at: 'view'.
call := (Rewire session: stable) askAsync: 'second'.
check value: (desktop waitingCalls size = 2 and: [ desktop waitingCalls last == call ]) value: 'shared FIFO'.
check value: (desktop beginNewContext = 'busy' and: [ desktop turns size = 2 ]) value: 'paused queue guarded'.
desktop resume.
{ desktop. desktop. program } do: [ :s |
    s == program ifTrue: [ call := s askAsync: 'program' ].
    saved := take value.
    check value: ((saved at: 'execution') = prefs and: [ s currentCall id = ((saved at: 'call') at: 'id') ]) value: 'lease'.
    check value: (report value: saved value: 'started' value: s id asString) value: 'start'.
    check value: (s beginNewContext = 'busy') value: 'running'.
    s currentCall return: 'done'.
    check value: (s beginNewContext = 'busy') value: 'finishing'.
    check value: (report value: saved value: 'done' value: nil) value: 'done' ].
before := read value.
check value: (desktop canStartNewContext and: [ program canStartNewContext ]) value: 'idle'.
check value: ((before at: 'turns') = desktop turns and: [ program turns size = 1 ]) value: 'unified history'.
detached := desktop turns.
detached first at: 'state' put: 'fake'.
(detached last at: 'answer') at: 1 put: $x.
check value: ((desktop turns first at: 'state') = 'completed' and: [ (desktop turns last at: 'answer') = 'done' ])
    value: 'detached history'.
check value: (desktop beginNewContext isNil and: [ desktop threadId isNil and: [ desktop turns last at: 'contextAfter' ] ])
    value: 'direct context'.
check value: ((read value at: 'binding') ~= (before at: 'binding') and: [ program threadId notNil ]) value: 'boundary isolation'.
check value: ((relay webSessionsFor: peer select: stable since: nil sending: packet) at: 'reason') = 'reconnected'
    value: 'stale tab'.
check value: ((handle value: (hello copy at: 'op' put: 'leave'; yourself)) at: 'ok') value: 'leave'.
check value: ((Rewire sessionAt: stable) == desktop and: [ program beginNewContext = 'not-ready' and: [
    (desktop executionSettings: prefs) = 'not-ready' and: [ desktop executionSettings = prefs ] ] ]) value: 'offline'.
hello at: 'instance' put: (UUID new asString copyWithout: $-); at: 'agent' put: 'Renamed'.
check value: ((handle value: hello) at: 'ok') value: 'reconnect'.
check value: ((relay nodeForAgent: 'Renamed') mainSession == desktop and: [ program beginNewContext isNil
    and: [ program turns last at: 'contextAfter' ] ]) value: 'same object after reconnect'.
'PASS unified sessions, directory, access, mixed FIFO, settings, history, context and reconnect'
