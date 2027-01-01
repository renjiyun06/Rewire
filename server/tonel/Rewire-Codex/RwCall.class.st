Class {
	#name : 'RwCall',
	#superclass : 'Object',
	#instVars : [
		'id',
		'session',
		'question',
		'state',
		'answer',
		'failure',
		'turnId',
		'startedAt',
		'endedAt',
		'cancelRequested',
		'views',
		'uiPending',
		'output',
		'tools',
		'message',
		'callerMethod',
		'agent'
	],
	#category : 'Rewire-Codex',
	#package : 'Rewire-Codex'
}

{ #category : 'rewire-codex' }
RwCall class >> for: session prompt: text [
 ^ self new initializeSession: session prompt: text
]

{ #category : 'relay' }
RwCall >> agent [
    ^ agent
]

{ #category : 'relay' }
RwCall >> agent: identifier [
    agent := identifier
]

{ #category : 'rewire-codex' }
RwCall >> answer [
 ^ answer
]

{ #category : 'rewire-codex' }
RwCall >> append: delta [
 output nextPutAll: delta.
 self refresh
]

{ #category : 'relay' }
RwCall >> callerMethod [
    ^ callerMethod
]

{ #category : 'rewire-codex' }
RwCall >> cancel [
 self isDone ifFalse: [cancelRequested := true. self refresh].
 ^ self
]

{ #category : 'rewire-codex' }
RwCall >> cancelRequested [
 ^ cancelRequested
]

{ #category : 'rewire-codex' }
RwCall >> cancelled [
 self finish: #cancelled answer: nil error: 'Cancelled'
]

{ #category : 'rewire-codex' }
RwCall >> complete: text [
 self finish: #completed answer: text error: nil
]

{ #category : 'rewire-codex' }
RwCall >> displayText [
 | status live |
 self isSuccessful ifTrue: [^ answer].
 state = #cancelled ifTrue:[^ '已取消本次调用。'].
 failure ifNotNil:[^ '调用失败', String cr, failure].
 status := cancelRequested ifTrue:['正在取消…'] ifFalse:[
    state = #queued ifTrue:['已排队，等待调用…'] ifFalse:[
    state = #connecting ifTrue:['正在连接 Codex…'] ifFalse:[
    state = #opening ifTrue:['正在打开会话…'] ifFalse:[
    tools isEmpty ifTrue:['正在等待 Codex 回答…'] ifFalse:['正在处理，已调用 ', tools last, '…']]]]].
 live := output contents.
 ^ live isEmpty ifTrue:[status] ifFalse:[status, String cr, String cr, live]
]

{ #category : 'rewire-codex' }
RwCall >> endedAt [
 ^ endedAt
]

{ #category : 'relay' }
RwCall >> envelope [
    "Transport metadata only. All task content stays in the image."
    ^ { 'id' -> id. 'agent' -> agent. 'thread' -> session threadId.
        'protocol' -> 'object-v1' } asDictionary
]

{ #category : 'rewire-codex' }
RwCall >> errorMessage [
 ^ failure
]

{ #category : 'rewire-codex' }
RwCall >> fail: description [
 self finish: #failed answer: nil error: description
]

{ #category : 'node sessions' }
RwCall >> finish: aState answer: text error: description [
 self isDone ifTrue:[^ self].
 endedAt := DateAndTime now.
 answer := text.
 failure := description.
 state := aState.
 (RwRelay respondsTo: #journalFinished:) ifTrue: [ RwRelay journalFinished: self ].
 session callChanged: self.
 self refresh
]

{ #category : 'rewire-codex' }
RwCall >> id [
 ^ id
]

{ #category : 'rewire-codex' }
RwCall >> initializeSession: aSession prompt: text [
 id := UUID new asString.
 session := aSession.
 question := text copy.
 startedAt := DateAndTime now.
 state := #queued.
 views := WeakSet new.
 tools := OrderedCollection new.
 output := String new writeStream.
 uiPending := false.
 cancelRequested := false
]

{ #category : 'rewire-codex' }
RwCall >> inspectionAnswer: builder [
 <inspectorPresentationOrder: -50 title: 'Codex'>
 | text |
 text := builder newText beNotEditable; beWrapWord; yourself.
 self isDone ifFalse: [views add: text].
 text text: self displayText.
 ^ text
]

{ #category : 'rewire-codex' }
RwCall >> isDone [
 ^ #(#completed #failed #cancelled) includes: state
]

{ #category : 'rewire-codex' }
RwCall >> isSuccessful [
 ^ state = #completed
]

{ #category : 'relay' }
RwCall >> message [
    ^ message
]

{ #category : 'relay' }
RwCall >> message: aMessage from: aCompiledMethod [
    message := aMessage.
    callerMethod := aCompiledMethod
]

{ #category : 'rewire-codex' }
RwCall >> printOn: stream [
 stream nextPutAll: 'RwCall('; nextPutAll: session id asString; nextPutAll: ' / '; nextPutAll: state asString; nextPut: $).
 self isSuccessful ifTrue:[stream space; nextPutAll: (answer first: (answer size min: 100))]
]

{ #category : 'rewire-codex' }
RwCall >> question [
 ^ question
]

{ #category : 'rewire-codex' }
RwCall >> recordTool: name [
 tools add: name.
 self refresh
]

{ #category : 'rewire-codex' }
RwCall >> refresh [
 (uiPending or: [views isEmpty]) ifTrue: [^ self].
 uiPending := true.
 UIManager default defer: [
    uiPending := false.
    views asArray do: [:v | v ifNotNil: [[v text: self displayText] on: Error do: [:ignored | views remove: v ifAbsent: []]]].
    self isDone ifTrue:[views removeAll] ]
]

{ #category : 'rewire-codex' }
RwCall >> result [
 ^ answer
]

{ #category : 'rewire-codex' }
RwCall >> session [
 ^ session
]

{ #category : 'rewire-codex' }
RwCall >> startedAt [
 ^ startedAt
]

{ #category : 'rewire-codex' }
RwCall >> state [
 ^ state
]

{ #category : 'rewire-codex' }
RwCall >> status [
 ^ state
]

{ #category : 'rewire-codex' }
RwCall >> toolCalls [
 ^ tools asArray
]

{ #category : 'node sessions' }
RwCall >> transition: aState [
 self isDone ifTrue:[^ self].
 state := aState.
 (RwRelay respondsTo: #journalTransition:) ifTrue: [ RwRelay journalTransition: self ].
 session callChanged: self.
 self refresh
]

{ #category : 'rewire-codex' }
RwCall >> turnId [
 ^ turnId
]

{ #category : 'rewire-codex' }
RwCall >> turnId: anId [
 turnId := anId
]

{ #category : 'rewire-codex' }
RwCall >> value [
 self wait.
 self isSuccessful ifFalse: [self error: failure].
 ^ answer
]

{ #category : 'rewire-codex' }
RwCall >> wait [
 self isDone ifFalse:[Rewire assertCanWait].
 [self isDone] whileFalse: [(Delay forMilliseconds: 40) wait].
 ^ self
]
