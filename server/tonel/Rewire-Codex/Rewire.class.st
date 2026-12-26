Class {
	#name : 'Rewire',
	#superclass : 'Object',
	#classVars : [
		'Client',
		'Guard',
		'Sessions'
	],
	#category : 'Rewire-Codex',
	#package : 'Rewire-Codex'
}

{ #category : 'relay' }
Rewire class >> agentRequest: request [
    ^ self relay handle: request
]

{ #category : 'agents' }
Rewire class >> agentRequest: data from: peer [
    ^ self relay handle: data from: peer
]

{ #category : 'rewire-codex' }
Rewire class >> assertCanWait [
 | process |
 process := Processor activeProcess.
 (process == UIManager default uiProcess or: [(process name ifNil:['']) beginsWith: 'Rewire MCP'])
     ifTrue: [self error:'Use askAsync: here to keep Playground and rewire_eval responsive']
]

{ #category : 'relay' }
Rewire class >> call: callId [
    ^ self relay call: callId
]

{ #category : 'relay' }
Rewire class >> currentCall [
    ^ self relay currentCall
]

{ #category : 'relay' }
Rewire class >> disconnect [
    "Disconnect transports only. The relay keeps its in-memory state."
    RwMcpServer stop.
    Client ifNotNil: [ Client stop ]
]

{ #category : 'rewire-codex' }
Rewire class >> initialize [
 Sessions ifNil:[Sessions := Dictionary new].
 Guard ifNil:[Guard := Mutex new].
 (SessionManager default hasRegistered: self name) ifFalse:[SessionManager default registerUserClassNamed: self name]
]

{ #category : 'node sessions' }
Rewire class >> nodeForAgent: agentName [
    ^ self relay nodeForAgent: agentName
]

{ #category : 'node routing' }
Rewire class >> nodeForId: nodeId [
    ^ self relay nodeForId: nodeId
]

{ #category : 'node routing' }
Rewire class >> nodesForAgent: name [
    ^ self relay nodesForAgent: name
]

{ #category : 'relay' }
Rewire class >> relay [
    ^ Client ifNil: [ self error: 'Start the Rewire relay first' ]
]

{ #category : 'relay' }
Rewire class >> route: sessionId to: agentId [
    ^ self relay route: (self session: sessionId) to: agentId
]

{ #category : 'node routing' }
Rewire class >> route: sessionId toNode: node [
    ^ self relay route: (self session: sessionId) toNode: node
]

{ #category : 'sessions' }
Rewire class >> session: identifier [
    "Fetch by stable id. Only a new program name may create a session here."
    | key |
    key := self sessionKey: identifier.
    ^ Guard critical: [ Sessions at: key ifAbsentPut: [
        ((key beginsWith: 'node_') and: [ key size = 61 ])
            ifTrue: [ self error: 'Unknown session id' ].
        RwSession identifiedBy: key ] ]
]

{ #category : 'sessions' }
Rewire class >> sessionAt: identifier [
    "Read-only lookup. A stale link must never allocate a second conversation."
    | key |
    key := self sessionKey: identifier.
    ^ Guard critical: [ Sessions at: key ifAbsent: [ nil ] ]
]

{ #category : 'private' }
Rewire class >> sessionFor: node key: local [
    "The node index and the directory refer to the same session. Names are local."
    | id |
    id := node identifierFor: local.
    ^ Guard critical: [ | session |
        session := Sessions at: id ifAbsentPut: [
            (RwSession identifiedBy: id) initializeNode: node key: local ].
        (session node == node and: [ session key = local ])
            ifFalse: [ self error: 'Session id collision' ].
        session ]
]

{ #category : 'private' }
Rewire class >> sessionKey: identifier [
    | key |
    identifier isString ifFalse: [ self error: 'Use a session name or symbol' ].
    key := identifier asString trimBoth.
    key isEmpty ifTrue: [ self error: 'Empty session id' ].
    ^ key asSymbol
]

{ #category : 'sessions' }
Rewire class >> sessions [
    "The complete directory, including offline sessions. LAN visibility is independent."
    ^ Guard critical: [ Sessions values asArray ]
]

{ #category : 'relay' }
Rewire class >> shutDown: quitting [
    quitting ifTrue: [ RwMcpServer stop ]
]

{ #category : 'relay' }
Rewire class >> start [
    Guard critical: [ Client ifNil: [ Client := RwRelay new ] ].
    Client startWatchdog.
    ^ RwMcpServer start
]

{ #category : 'relay' }
Rewire class >> startUp: resuming [
    resuming ifFalse: [ ^ self ].
    "Before the command line opens fresh listeners, discard suspended requests
    and timers from the old VM. Never finish an obsolete HTTP or MCP operation."
    RwMcpServer discardOldProcesses.
    Guard := Mutex new.
    Sessions valuesDo: [ :session | session afterRestart ].
    Client ifNotNil: [ Client afterRestart ]
]

{ #category : 'relay' }
Rewire class >> status [
    ^ Client ifNil: [ #offline ] ifNotNil: [ Client status ]
]

{ #category : 'relay' }
Rewire class >> submit: call [
    ^ self relay submit: call
]
