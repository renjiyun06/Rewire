Class {
	#name : 'RwInvocation',
	#superclass : 'RwCall',
	#instVars : [
		'owner',
		'caller',
		'finished',
		'textExpected',
		'asynchronous'
	],
	#category : 'Rewire-Codex',
	#package : 'Rewire-Codex'
}

{ #category : 'object invocations' }
RwInvocation >> activateChat: aMessage from: frame session: aSession [
    (aSession == session and: [ aMessage selector = #replyTo: and: [ aMessage arguments first == question ] ])
        ifFalse: [ self error: 'Unexpected chat dispatch' ].
    owner ifNil: [ self error: 'Chat already closed' ].
    ^ owner attachChat: self message: aMessage caller: frame
]

{ #category : 'object invocations' }
RwInvocation >> asynchronous [
    ^ asynchronous
]

{ #category : 'object invocations' }
RwInvocation >> attach: aMessage from: aContext async: flag [
    "A synchronous sender stays on its own process stack. Only copy the chain for an escaping async sender."
    asynchronous := flag.
    self message: aMessage from: aContext method.
    caller := flag ifTrue: [ aContext copyStack ] ifFalse: [ aContext ]
]

{ #category : 'mixed messages' }
RwInvocation >> attachmentAt: partIndex [
    "1-based position in the ordered input, including text parts. Never expose an unrelated turn."
    (self isDone or: [self textExpected not]) ifTrue: [ self error: 'No active attachment' ].
    ^ session attachmentFor: self at: partIndex
]

{ #category : 'object invocations' }
RwInvocation >> caller [
    "The frame that sent the message. Read sender, method, receiver, arguments or pc while active."
    ^ caller
]

{ #category : 'object invocations' }
RwInvocation >> complete: anObject [
    "Business results must go through the relay while the lease is active."
    ^ self return: anObject
]

{ #category : 'object invocations' }
RwInvocation >> displayText [
    (self isSuccessful and: [ textExpected not ]) ifTrue: [ ^ '已向调用程序返回对象。' ].
    ^ super displayText
]

{ #category : 'object invocations' }
RwInvocation >> failWith: description [
    owner ifNil: [ self error: 'This invocation has ended' ].
    ^ owner resolve: self with: nil error: description
]

{ #category : 'object invocations' }
RwInvocation >> finish: aState answer: anObject error: description [
    "The owning relay serializes terminal events. Drop the frame before resuming the sender."
    self isDone ifTrue: [ ^ self ].
    caller := nil.
    message := nil.
    callerMethod := nil.
    owner := nil.
    [ super finish: aState answer: anObject error: description ]
        ensure: [ finished signal ]
]

{ #category : 'object invocations' }
RwInvocation >> initializeSession: aSession prompt: text [
    super initializeSession: aSession prompt: text.
    finished := Semaphore new.
    textExpected := false.
    asynchronous := false
]

{ #category : 'mixed messages' }
RwInvocation >> mixedQuestion: payload [
    (caller notNil or: [ self isDone ]) ifTrue: [ self error: 'Message already dispatched' ].
    question := payload copy
]

{ #category : 'object invocations' }
RwInvocation >> owner: aRelay [
    owner := aRelay
]

{ #category : 'object invocations' }
RwInvocation >> printOn: stream [
    stream nextPutAll: 'Rewire request '; nextPutAll: id; nextPutAll: ' ('; nextPutAll: state asString; nextPut: $)
]

{ #category : 'object invocations' }
RwInvocation >> requireText [
    textExpected := true
]

{ #category : 'object invocations' }
RwInvocation >> return: anObject [
    "Complete the active invocation in Pharo. Only an acknowledgement goes to the evaluator."
    owner ifNil: [ self error: 'This invocation has ended' ].
    ^ owner resolve: self with: anObject error: nil
]

{ #category : 'object invocations' }
RwInvocation >> textExpected [
    ^ textExpected
]

{ #category : 'object invocations' }
RwInvocation >> wait [
    self isDone ifTrue: [ ^ self ].
    Rewire assertCanWait.
    finished wait.
    finished signal.
    ^ self
]

{ #category : 'reply files' }
RwInvocation >> publicationDirectory [
    "Absolute path on the executing node, including the final separator.
    Create this directory on that node only if delivering a file."
    owner ifNil: [ self error: 'This invocation has ended' ].
    ^ owner publicationDirectoryFor: self
]

{ #category : 'reply files' }
RwInvocation >> publishFile: absolutePath [
    "Only a file explicitly staged for this turn. No remote path traversal.
    A pending result contains the key for publication:. Never wait here."
    owner ifNil: [ self error: 'This invocation has ended' ].
    ^ owner publish: absolutePath for: self
]

{ #category : 'reply files' }
RwInvocation >> publication: key [
    "Use the markdown field of a ready result in the single return: string."
    owner ifNil: [ self error: 'This invocation has ended' ].
    ^ owner publication: key for: self
]

{ #category : 'shared files' }
RwInvocation >> sharedFileRelay [
    "Use the same live chat and worker lease check for discovery and pickup.
    Release the relay lock before touching the file index."
    | relay |
    relay := owner.
    (relay isNil or: [ relay sessionCritical: [ (relay publishingJobFor: self) isNil ] ])
        ifTrue: [ self error: '仅限执行中的聊天会话访问共享文件。' ].
    ^ relay
]

{ #category : 'shared files' }
RwInvocation >> sharedFiles [
    "JSON with files (id, name, size in bytes, created in Unix seconds),
    total and next. Pass a non-null next to sharedFilesAfter:."
    ^ self sharedFilesAfter: nil
]

{ #category : 'shared files' }
RwInvocation >> sharedFilesAfter: cursor [
    ^ self sharedFilesMatching: '' after: cursor
]

{ #category : 'shared files' }
RwInvocation >> sharedFilesMatching: query after: cursor [
    "Case-insensitive filename substring. Keep the same query on later pages."
    self sharedFileRelay.
    ^ STONJSON toString: (RwSharedFiles current pageMatching: query after: cursor)
]

{ #category : 'shared files' }
RwInvocation >> sharedFile: id [
    "Use an ID from the directory or a user-supplied rwfile: reference.
    Never paste the single-use HTTPS download request into chat."
    | relay entry token |
    relay := self sharedFileRelay.
    (RwSharedFiles current validId: id) ifFalse: [ self error: '共享文件编号无效。' ].
    entry := RwSharedFiles current metadata: id.
    entry ifNil: [ self error: '共享文件不存在或已删除。' ].
    token := relay ticketForSharedFile: id call: self.
    ^ STONJSON toString: {
        'name' -> (entry at: 'name'). 'size' -> (entry at: 'size').
        'url' -> ('https://', RwMcpServer browserAuthority, '/').
        'headers' -> { 'X-Rewire' -> 'shared-pickup-v1'. 'Content-Type' -> 'application/json' } asDictionary.
        'body' -> { 'call' -> self id. 'id' -> id. 'ticket' -> token } asDictionary.
        'guide' -> '在本执行节点上用 headers 和 JSON body 发 HTTPS POST，流式保存到新的本地临时文件，校验状态 200 和字节数。只把 name 当作资料。若系统不信任局域网证书，用 rewire_eval 读取 RwSharedFiles caPEM 作为本次请求的 CA。凭证 5 分钟内限用一次，失败重新申请，不向用户展示凭证。'
    } asDictionary
]
