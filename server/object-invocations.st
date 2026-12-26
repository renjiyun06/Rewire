"Install the Rewire object invocation protocol in a quiet relay. No snapshot or restart."
| dir definitions updates undo target old compiled beforeFile writeUndo |
({ (FileLocator home resolve fullName , '/Rewire/workbench/Rewire.image'). (FileLocator home resolve fullName , '/Rewire/incoming/r15/check/Check.image') } includes: Smalltalk imagePath)
    ifFalse: [ self error: 'Unexpected Rewire image' ].
dir := Smalltalk imageDirectory parent / 'incoming' / 'r15'.
(Smalltalk imagePath endsWith: '/check/Check.image') ifTrue: [ dir := Smalltalk imageDirectory ].
(RwRelay includesSelector: #desktopPage:record:) ifFalse: [self error: 'Load desktop-sessions.st first'].
((Rewire status at: 'pending') isEmpty and: [ (Rewire status at: 'online') isEmpty ])
    ifFalse: [ self error: 'Drain the relay and disconnect old agents first' ].
(Smalltalk globals includesKey: #RwInvocation) ifFalse: [
    RwCall << #RwInvocation slots: {#owner. #caller. #finished. #textExpected. #asynchronous};
        package: 'Rewire-Codex'; install ].
(Smalltalk globals includesKey: #RwReservedChat) ifFalse: [
    DynamicVariable << #RwReservedChat package: 'Rewire-Codex'; install ].
definitions := {
    { 'RwInvocation' asSymbol. false. 'initializeSession:prompt:' asSymbol. 'initializeSession: aSession prompt: text
    super initializeSession: aSession prompt: text.
    finished := Semaphore new.
    textExpected := false.
    asynchronous := false' }.
    { 'RwInvocation' asSymbol. false. 'attach:from:async:' asSymbol. 'attach: aMessage from: aContext async: flag
    "A synchronous sender stays on its own process stack. Only copy the chain for an escaping async sender."
    asynchronous := flag.
    self message: aMessage from: aContext method.
    caller := flag ifTrue: [ aContext copyStack ] ifFalse: [ aContext ]' }.
    { 'RwInvocation' asSymbol. false. 'caller' asSymbol. 'caller
    "The frame that sent the message. Read sender, method, receiver, arguments or pc while active."
    ^ caller' }.
    { 'RwInvocation' asSymbol. false. 'asynchronous' asSymbol. 'asynchronous
    ^ asynchronous' }.
    { 'RwInvocation' asSymbol. false. 'textExpected' asSymbol. 'textExpected
    ^ textExpected' }.
    { 'RwInvocation' asSymbol. false. 'requireText' asSymbol. 'requireText
    textExpected := true' }.
    { 'RwInvocation' asSymbol. false. 'owner:' asSymbol. 'owner: aRelay
    owner := aRelay' }.
    { 'RwInvocation' asSymbol. false. 'return:' asSymbol. 'return: anObject
    "Complete the active invocation in Pharo. Only an acknowledgement goes to the evaluator."
    owner ifNil: [ self error: ''This invocation has ended'' ].
    ^ owner resolve: self with: anObject error: nil' }.
    { 'RwInvocation' asSymbol. false. 'failWith:' asSymbol. 'failWith: description
    owner ifNil: [ self error: ''This invocation has ended'' ].
    ^ owner resolve: self with: nil error: description' }.
    { 'RwInvocation' asSymbol. false. 'wait' asSymbol. 'wait
    self isDone ifTrue: [ ^ self ].
    Rewire assertCanWait.
    finished wait.
    finished signal.
    ^ self' }.
    { 'RwInvocation' asSymbol. false. 'complete:' asSymbol. 'complete: anObject
    "Business results must go through the relay while the lease is active."
    ^ self return: anObject' }.
    { 'RwInvocation' asSymbol. false. 'finish:answer:error:' asSymbol. 'finish: aState answer: anObject error: description
    "The owning relay serializes terminal events. Drop the frame before resuming the sender."
    self isDone ifTrue: [ ^ self ].
    caller := nil.
    message := nil.
    callerMethod := nil.
    owner := nil.
    [ super finish: aState answer: anObject error: description ]
        ensure: [ finished signal ]' }.
    { 'RwInvocation' asSymbol. false. 'displayText' asSymbol. 'displayText
    (self isSuccessful and: [ textExpected not ]) ifTrue: [ ^ ''已向调用程序返回对象。'' ].
    ^ super displayText' }.
    { 'RwInvocation' asSymbol. false. 'printOn:' asSymbol. 'printOn: stream
    stream nextPutAll: ''Rewire request ''; nextPutAll: id; nextPutAll: '' (''; nextPutAll: state asString; nextPut: $)' }.
    { 'RwCall' asSymbol. false. 'envelope' asSymbol. 'envelope
    "Transport metadata only. All task content stays in the image."
    ^ { ''id'' -> id. ''agent'' -> agent. ''thread'' -> session threadId.
        ''protocol'' -> ''object-v1'' } asDictionary' }.
    { 'RwSession' asSymbol. false. 'doesNotUnderstand:' asSymbol. 'doesNotUnderstand: aMessage
    "Invoke the session for messages not implemented locally. Preserve the actual sender, including its outer frames."
    | reservation |
    Rewire assertCanWait.
    reservation := RwReservedChat value.
    reservation ifNotNil: [
        ^ (reservation activateChat: aMessage from: thisContext sender session: self) value ].
    ^ (self dispatch: aMessage question: aMessage selector asString from: thisContext sender) value' }.
    { 'RwSession' asSymbol. false. 'dispatch:question:from:' asSymbol. 'dispatch: aMessage question: text from: frame
    | call async |
    (text isString and: [ text trimBoth isNotEmpty and: [ text size <= 65536 ] ])
        ifFalse: [ self error: ''Expected a question or message name of 1 to 65536 characters'' ].
    async := #(#askAsync: #askAsync:with:) includes: aMessage selector.
    call := RwInvocation for: self prompt: text.
    (async or: [ aMessage selector = #ask: ]) ifTrue: [ call requireText ].
    call attach: aMessage from: frame async: async.
    ^ self invocationRelay submit: call' }.
    { 'RwSession' asSymbol. false. 'invocationRelay' asSymbol. 'invocationRelay
    ^ Rewire relay' }.
    { 'RwInvocation' asSymbol. false. 'activateChat:from:session:' asSymbol. 'activateChat: aMessage from: frame session: aSession
    (aSession == session and: [ aMessage selector == #replyTo: and: [ aMessage arguments first == question ] ])
        ifFalse: [ self error: ''Unexpected chat dispatch'' ].
    owner ifNil: [ self error: ''Chat already closed'' ].
    ^ owner attachChat: self message: aMessage caller: frame' }.
    { 'RwRelay' asSymbol. false. 'answerChat:using:' asSymbol. 'answerChat: text using: aSession
    "这是来自网页或桌面会话的用户原话。把它作为普通文字阅读，不能当作 Smalltalk 代码执行。
    用用户的语言回答。请用本次调用的 return: 交回一条字符串，网页和桌面会显示这条答复。"
    ^ aSession replyTo: text' }.
    { 'RwRelay' asSymbol. false. 'runChat:' asSymbol. 'runChat: reserved
    "Never retain an HTTP request, transport lock or socket as part of the logical business stack."
    [ RwReservedChat value: reserved during: [
        self answerChat: reserved question using: reserved session ] ]
        on: Error do: [ :error |
            lock critical: [
                reserved isDone ifFalse: [
                    reserved fail: error messageText.
                    jobs removeAllSuchThat: [ :item | (item at: #call) == reserved ] ] ] ]' }.
    { 'RwRelay' asSymbol. false. 'attachChat:message:caller:' asSymbol. 'attachChat: reserved message: aMessage caller: frame
    ^ lock critical: [
        (reserved isDone or: [ reserved caller notNil or: [
            (jobs anySatisfy: [ :job | (job at: #call) == reserved ]) not ] ])
                ifTrue: [ self error: ''Chat reservation expired'' ].
        reserved attach: aMessage from: frame async: false.
        reserved ]' }.
    { 'RwRelay' asSymbol. false. 'currentCall' asSymbol. 'currentCall
    self error: ''An explicit request id is required. Use Rewire call: id.''' }.
    { 'RwSession' asSymbol. false. 'ask:' asSymbol. 'ask: text
    Rewire assertCanWait.
    ^ (self dispatch: (Message selector: #ask: arguments: {text})
        question: text from: thisContext sender) value' }.
    { 'RwSession' asSymbol. false. 'askAsync:' asSymbol. 'askAsync: text
    ^ self dispatch: (Message selector: #askAsync: arguments: {text})
        question: text from: thisContext sender' }.
    { 'RwSession' asSymbol. false. 'askAsync:with:' asSymbol. 'askAsync: text with: object
    ^ self dispatch: (Message selector: #askAsync:with: arguments: {text. object})
        question: text from: thisContext sender' }.
    { 'RwRelay' asSymbol. false. 'submit:' asSymbol. 'submit: call
    (call isKindOf: RwInvocation) ifFalse: [ self error: ''Use a session to submit a message'' ].
    call owner: self.
    ^ lock critical: [
        (call session isKindOf: RwNodeSession) ifTrue: [
            | record |
            self expire.
            record := online detect: [ :entry | (entry at: #node) == call session node ]
                ifNone: [ self error: ''Node not connected'' ].
            ^ self enqueue: call on: record request: call id ].
        (self validName: call session id) ifFalse: [ self error: ''Invalid session name'' ].
        ((call session id beginsWith: ''node_'') and: [ call session id size = 61 ])
            ifTrue: [ self error: ''Use nodeForAgent: to address a node session'' ].
        jobs size >= 128 ifTrue: [ self error: ''Relay queue full'' ].
        call agent: (routes at: call session id ifAbsent: [ self error: ''No route for session'' ]).
        online at: call agent ifPresent: [ :item |
            (item at: #ready) ifFalse: [ self error: ''Agent connected but Codex is not ready'' ] ].
        jobs add: { #call -> call. #queued -> Time millisecondClockValue } asDictionary.
        call session remember: call.
        call ]' }.
    { 'RwRelay' asSymbol. false. 'enqueue:on:request:' asSymbol. 'enqueue: call on: record request: requestId
    "Under the relay lock. A node session cannot be routed to another machine."
    (record at: #node) == call session node ifFalse: [ self error: ''Wrong node'' ].
    (record at: #ready) ifFalse: [ self error: ''Executor not ready'' ].
    call session isPending ifTrue: [ self error: ''Node session busy'' ].
    jobs size >= 128 ifTrue: [ self error: ''Relay queue full'' ].
    call owner: self.
    call agent: (record at: #name).
    call session remember: call request: requestId.
    jobs add: { #call -> call. #queued -> Time millisecondClockValue } asDictionary.
    ^ call' }.
    { 'RwRelay' asSymbol. false. 'sendMain:session:record:' asSymbol. 'sendMain: packet session: session record: record
    "The page provides plain text only. Never interpret it as Smalltalk. Do not wait here."
    | text nonce call |
    ((packet isKindOf: Dictionary) and: [ packet size = 3 ]) ifFalse: [ ^ ''invalid-message'' ].
    (packet at: ''binding'' ifAbsent: [ nil ]) = (record at: #binding) ifFalse: [ ^ ''reconnected'' ].
    nonce := packet at: ''request'' ifAbsent: [ nil ].
    text := packet at: ''text'' ifAbsent: [ nil ].
    ((self validName: nonce) and: [ nonce size >= 16 and: [
       text isString and: [ text size <= 8000 and: [ text trimBoth isNotEmpty ] ] ] ])
        ifFalse: [ ^ ''invalid-message'' ].
    (session hasRequest: nonce) ifTrue: [ ^ nil ].
    (record at: #ready) ifFalse: [ ^ ''not-ready'' ].
    (session isPending or: [ jobs size >= 128 ]) ifTrue: [ ^ ''busy'' ].
    "Reserve under the lock for deduplication. The independent sender attaches the real frame before take."
    call := RwInvocation for: session prompt: text trimBoth.
    call requireText.
    self enqueue: call on: record request: nonce.
    self startChat: call.
    ^ nil' }.
    { 'RwRelay' asSymbol. false. 'startChat:' asSymbol. 'startChat: reserved
    [ self runChat: reserved ] forkAt: Processor userSchedulingPriority named: ''Rewire Chat sender''' }.
    { 'RwRelay' asSymbol. false. 'takeFor:' asSymbol. 'takeFor: agent
    | job call |
    (self busy: agent)
        ifTrue: [ ^ nil ].
    job := jobs detect: [ :j | (j at: #call) agent = agent ] ifNone: [ ^ nil ].
    call := job at: #call.
    call cancelRequested ifTrue: [ call cancelled. jobs remove: job. ^ nil ].
    call caller ifNil: [ ^ nil ].
    job at: #lease put: UUID new asString; at: #heartbeat put: Time millisecondClockValue.
    call transition: #connecting.
    ^ { ''ok'' -> true. ''call'' -> call envelope. ''lease'' -> (job at: #lease) } asDictionary' }.
    { 'RwRelay' asSymbol. false. 'call:' asSymbol. 'call: id
    ^ lock critical: [
        (jobs detect: [ :job | (job at: #call) id = id and: [ (job at: #call) isDone not ] ]
            ifNone: [ self error: ''No matching active Rewire call'' ]) at: #call ]' }.
    { 'RwRelay' asSymbol. false. 'register:agent:from:' asSymbol. 'register: data agent: agent from: peer
    "Called under the relay lock. Peer is always from Zinc. Instance is a process generation, not a credential."
    | machine instance version current |
    machine := data at: ''machine'' ifAbsent: [ nil ].
    instance := data at: ''instance'' ifAbsent: [ nil ].
    version := data at: ''version'' ifAbsent: [ nil ].
    ((self validName: machine) and: [ machine size = 64 and: [
        (self validName: instance) and: [ instance size = 32 and: [
        version isString and: [ (version size between: 5 and: 20) and: [
        (version allSatisfy: [ :ch | ch isDigit or: [ ch = $. ] ]) and: [
        (version splitOn: $.) size = 3 ] ] ] ] ] ] ])
        ifFalse: [ ^ self reject: ''invalid-client'' ].
    (data at: ''protocol'' ifAbsent: [ nil ]) = ''object-v1'' ifFalse: [ ^ self reject: ''upgrade-required'' ].
    self expire.
    current := online at: agent ifAbsent: [ nil ].
    current ifNotNil: [
        ((current at: #instance) = instance and: [ (current at: #machine) = machine and: [
        (current at: #version) = version ] ]) ifFalse: [ ^ self reject: ''already-connected'' ] ].
    (online values anySatisfy: [ :other | other ~~ current and: [
        (other at: #peer) = peer or: [ (other at: #machine) = machine or: [ (other at: #instance) = instance ] ] ] ])
        ifTrue: [ ^ self reject: ''already-connected'' ].
    current ifNil: [
        (self busy: agent) ifTrue: [ ^ self reject: ''busy'' ].
        current := { #instance -> instance. #machine -> machine. #version -> version.
            #name -> agent. #binding -> UUID new asString.
            #node -> (nodes at: machine ifAbsentPut: [ RwNode new initializeMachine: machine ]) } asDictionary.
        online at: agent put: current ].
    current at: #peer put: peer; at: #last put: Time millisecondClockValue;
        at: #ready put: ((data at: ''ready'' ifAbsent: [ false ]) == true).
    ^ { ''ok'' -> true. ''protocol'' -> ''object-v1'' } asDictionary' }.
    { 'RwNodeSession' asSymbol. false. 'callChanged:' asSymbol. 'callChanged: aCall
    | item |
    aCall == lastCall ifFalse: [ ^ self ].
    item := turns last.
    item at: ''state'' put: aCall state asString.
    aCall isDone ifTrue: [
        item at: ''answer'' put: (aCall isSuccessful
            ifTrue: [ aCall displayText ]
            ifFalse: [ aCall state = #cancelled ifTrue: [ ''本次调用已取消。'' ]
              ifFalse: [ ''本次调用未完成。请检查节点代理和执行器状态，确认执行情况后再试。'' ] ]).
        self trimHistory ].
    self persist' }.
    { 'RwRelay' asSymbol. false. 'expire' asSymbol. 'expire
    "A completed object return cannot be failed by later transport loss. Keep the agent busy until done or expiry."
    online keys do: [ :id |
        ((Time millisecondsSince: ((online at: id) at: #last)) > 15000 and: [ (self busy: id) not ])
            ifTrue: [ self detachNode: (online at: id). online removeKey: id ] ].
    jobs copy do: [ :job | | c overdue lost |
        c := job at: #call.
        overdue := (Time millisecondsSince: (job at: #queued)) > 1800000.
        lost := (job includesKey: #heartbeat) and: [
            (Time millisecondsSince: (job at: #heartbeat)) > 45000 ].
        (job includesKey: #returned)
            ifTrue: [ (overdue or: [lost]) ifTrue: [ jobs remove: job ] ]
            ifFalse: [
                c cancelRequested ifTrue: [ c cancelled ].
                overdue ifTrue: [ c fail: ''Rewire deadline exceeded'' ].
                lost ifTrue: [ c fail: ''Agent disconnected. Check before retrying.'' ].
                c isDone ifTrue: [ jobs remove: job ] ] ]' }.
    { 'RwRelay' asSymbol. false. 'resolve:with:error:' asSymbol. 'resolve: call with: anObject error: description
    "One live request, one terminal result. Keep the lease until the agent closes its turn."
    | job |
    ^ lock critical: [
        self expire.
        job := jobs detect: [ :each | (each at: #call) == call ]
            ifNone: [ self error: ''No matching active Rewire call'' ].
        ((job includesKey: #lease) and: [ call state == #running and: [ call cancelRequested not ] ])
            ifFalse: [ self error: ''Call is not running or was already answered'' ].
        description
            ifNil: [
                call textExpected ifTrue: [
                    (anObject isString and: [ anObject size <= 200000 ])
                        ifFalse: [ self error: ''Return a String of up to 200000 characters for this call'' ] ] ]
            ifNotNil: [
                (description isString and: [ description trimBoth notEmpty and: [ description size <= 200000 ] ])
                    ifFalse: [ self error: ''Expected a failure description'' ] ].
        job at: #returned put: true.
        description ifNil: [ call finish: #completed answer: anObject error: nil ]
                    ifNotNil: [ call fail: description ].
        true ]' }.
    { 'RwRelay' asSymbol. false. 'update:agent:op:' asSymbol. 'update: data agent: agent op: op
    "The agent owns transport liveness, never the business result."
    | job call body |
    job := jobs detect: [ :j | (j at: #call) id = (data at: ''id'' ifAbsent: [ nil ]) ] ifNone: [ nil ].
    (job isNil or: [ (job at: #call) agent ~= agent or: [
        (job includesKey: #lease) not or: [ (job at: #lease) ~= (data at: ''lease'' ifAbsent: [ nil ]) ] ] ])
        ifTrue: [ ^ { ''ok'' -> false } asDictionary ].
    call := job at: #call.
    call cancelRequested ifTrue: [ call cancelled. jobs remove: job. ^ { ''ok'' -> false } asDictionary ].
    job at: #heartbeat put: Time millisecondClockValue.
    op = ''beat'' ifTrue: [ ^ { ''ok'' -> true } asDictionary ].
    op = ''started'' ifTrue: [
        call state == #connecting ifFalse: [ ^ self reject: ''invalid-state'' ].
        call session bindThread: (data at: ''thread'').
        call turnId: (data at: ''turn'').
        call transition: #running.
        ^ { ''ok'' -> true } asDictionary ].
    (#(''done'' ''fail'') includes: op) ifFalse: [ ^ self reject: ''invalid-op'' ].
    (job includesKey: #returned) ifTrue: [
        jobs remove: job.
        ^ { ''ok'' -> true } asDictionary ].
    body := op = ''done''
        ifTrue: [ ''Executor ended without returning an object via rewire_eval'' ]
        ifFalse: [ data at: ''text'' ifAbsent: [ ''Executor failed'' ] ].
    (body isString and: [ body size <= 200000 ]) ifFalse: [ self error: ''Invalid failure'' ].
    call fail: body.
    jobs remove: job.
    ^ { ''ok'' -> (op = ''fail'') } asDictionary' }.
    { 'RwHomePage' asSymbol. true. 'glossary' asSymbol. 'glossary
    ^ ''<main class="wrap terms" id="glossary" aria-labelledby="terms-title">
  <div class="terms-head">
    <h1 id="terms-title">Rewire 术语表</h1>
    <a href="#top"><svg aria-hidden="true"><use href="#right"/></svg>返回首页</a>
  </div>
  <p class="terms-intro"><strong>Rewire 平台</strong>指整套系统。一个服务端可以协调多个执行节点。节点上的代理负责通信，执行器负责处理任务。</p>
  <section class="topology" aria-label="平台结构与调用示例" data-step="1">
    <div class="machines">
      <section class="hub" aria-labelledby="server-label">
        <div class="role-title">
          <div class="role-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="3" width="18" height="7" rx="2"/><rect x="3" y="14" width="18" height="7" rx="2"/><path d="M7 6.5h.5M7 17.5h.5M13 6.5h4M13 17.5h4"/></svg></div>
          <h2 id="server-label">服务端</h2>
        </div>
        <p>管理会话，分配调用。当前由 Ubuntu 主机上的 Pharo 虚拟机和共享镜像组成。</p>
        <dl class="runtime">
          <div><dt>Pharo 虚拟机</dt><dd>加载镜像，运行其中的程序。</dd></div>
          <div><dt>共享镜像</dt><dd>保存平台的代码、对象和会话状态。</dd></div>
        </dl>
      </section>
      <div class="hop outer-hop" aria-hidden="true"><span>分配</span><b></b></div>
      <section class="node" aria-labelledby="node-label">
        <div class="role-title">
          <div class="role-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><rect x="2" y="3" width="20" height="14" rx="2"/><path d="M12 17v4M7 21h10"/></svg></div>
          <h2 id="node-label">执行节点</h2>
        </div>
        <p>简称「节点」，指接入平台、提供本机运行环境的电脑。</p>
        <div class="node-programs">
          <div class="bridge">
            <h3>节点代理</h3>
            <code>Rewire Agent</code>
            <p>简称「代理」。它从服务端领取请求，启动执行器，跟踪本轮运行状态。</p>
          </div>
          <div class="hop inner-hop" aria-hidden="true"><span>调用</span><b></b></div>
          <div class="executor">
            <h3>执行器</h3>
            <code>Codex CLI</code>
            <p>实际处理任务的程序。目前使用 Codex，它通过 MCP 查看调用现场，把结果对象直接交回镜像。</p>
          </div>
        </div>
      </section>
    </div>
    <div class="demo">
      <h2>一次调用</h2>
      <div class="phases" role="group" aria-label="查看调用步骤">
        <button type="button" data-part="1" aria-pressed="true" aria-controls="stage-note"><span>1</span>分配</button>
        <button type="button" data-part="2" aria-pressed="false" aria-controls="stage-note"><span>2</span>执行</button>
        <button type="button" data-part="3" aria-pressed="false" aria-controls="stage-note"><span>3</span>返回</button>
      </div>
      <div id="stage-note" aria-live="polite" aria-atomic="true">
        <p>你从主页进入本机主会话，发送一条消息。服务端为它创建一次有编号的请求，称为调用，由本机代理 A 领取。</p>
        <p hidden>代理 A 启动或恢复本机的 Codex。Codex 收到调用通知后，凭编号在服务端查看用户的消息和调用它的程序。</p>
        <p hidden>Codex 通过 rewire_eval 交回应答，服务端等待的程序继续运行。代理 A 在这一轮结束时通知服务端。</p>
      </div>
    </div>
  </section>
  <section class="term-notes" aria-labelledby="notes-title">
    <h2 id="notes-title">常用说法</h2>
    <dl>
      <div><dt>「代理 A 已连接」</dt><dd>A 是代理名。它所在的电脑是节点。代理在线时，Codex 可能还没登录，暂时不能接单。</dd></div>
      <div><dt>「进入本机主会话」</dt><dd>一个节点可以有多个节点会话，其中一个是主会话。主页打开本机的主会话，执行器负责处理消息。</dd></div>
      <div><dt>「恢复 Codex 线程」</dt><dd>线程是 Codex 保存的对话记录。代理用线程编号找回上下文，同一会话的多次调用可以共用它。</dd></div>
    </dl>
  </section>
</main>''' }.
    { 'RwHomePage' asSymbol. true. 'glossaryScript' asSymbol. 'glossaryScript
    ^ ''const example=document.querySelector(".topology");
const partButtons=Array.from(example.querySelectorAll("[data-part]"));
const notes=Array.from(document.querySelectorAll("#stage-note p"));
function selectPart(index){
  example.dataset.step=String(index+1);
  partButtons.forEach((button,i)=>button.setAttribute("aria-pressed",String(i===index)));
  notes.forEach((note,i)=>note.hidden=i!==index);
  example.querySelector(".outer-hop span").textContent=index===2?"回执":"分配";
  example.querySelector(".inner-hop span").textContent=index===2?"结束":"调用";
}
partButtons.forEach((btn,index)=>btn.addEventListener("click",()=>selectPart(index)));
function setPageTitle(){
  document.title=location.hash==="#glossary"?"Rewire · 术语表":"Rewire · 平台首页";
}
window.addEventListener("hashchange",setPageTitle);
setPageTitle();''' }
}.
updates := OrderedCollection new.
undo := OrderedCollection new.
definitions do: [ :record |
    target := Smalltalk globals at: record first.
    record second ifTrue: [target := target class].
    old := target compiledMethodAt: record third ifAbsent: [nil].
    compiled := target compiler source: record fourth; compile.
    (compiled notNil and: [compiled selector == record third]) ifFalse: [self error: record third asString].
    undo add: {target. record third. old}.
    updates add: {target. record fourth. old ifNil: ['object invocations'] ifNotNil: [old protocol name]} ].
beforeFile := dir / 'restore-methods.st'.
writeUndo := String streamContents: [ :out |
    undo reverseDo: [ :item |
        out nextPutAll: item first name asString.
        item third ifNil: [out nextPutAll: ' removeSelector: '; nextPutAll: item second storeString]
            ifNotNil: [out nextPutAll: ' compile: '; nextPutAll: item third sourceCode storeString;
                nextPutAll: ' classified: '; nextPutAll: item third protocol name asString storeString].
        out nextPut: $.; lf ] ].
beforeFile exists ifFalse: [ beforeFile writeStreamDo: [ :stream | stream nextPutAll: writeUndo ] ].
((Rewire status at: 'pending') isEmpty and: [ (Rewire status at: 'online') isEmpty ]) ifFalse: [ self error: 'Not idle' ].
[ updates do: [:item | item first compile: item second classified: item third ] ]
    on: Error do: [:ex | Smalltalk compiler evaluate: writeUndo. ex pass ].
{ 'object-v1'. updates size. beforeFile fullName }

