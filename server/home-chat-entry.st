"Navigation is available before the local agent reports its status. Reuse the node's existing main session.
Apply with true, undo with false. Build and compile the three replacements before installing any."
[:install |
    | cls edits before after |
    cls := RwHomePage class.
    (((cls >> #layout) sourceCode includesSubstring: 'class="chat-link"') = install)
        ifTrue: [ #unchanged ]
        ifFalse: [
            edits := {
                { #layout. '<a href="#top" aria-current="page">首页</a><a href="#updates">'. '<a href="#top" aria-current="page">首页</a><a class="chat-link" href="#session" title="打开本机主会话">对话</a><a href="#updates">' }.
                { #layout. '主页的「进入主会话」打开同一份主会话。'. '点主页顶部的「对话」，就能打开本机主会话。网页和代理共享这段对话的记录。' }.
                { #glossaryStyles. '.bar nav{display:flex;margin:0 0 0 18px}
  .bar nav>:not(.terms-link){display:none}'. '.bar nav{display:flex;margin:0 0 0 18px;gap:16px}
  .bar nav>:not(.terms-link,.chat-link){display:none}' }.
                { #glossaryStyles. '@media(max-width:360px){
  .bar nav{margin-left:10px;font-size:13px}'. '@media(max-width:389px){
  .bar nav{margin-left:12px;gap:12px;font-size:13px}
  .bar .presence{gap:5px;padding-inline:7px}
}
@media(max-width:360px){
  .bar nav{margin-left:10px;gap:10px}' }.
                { #glossaryStyles. '  .bar .presence{gap:5px;padding-inline:7px}
  .terms-head h1{font-size:24px}'. '  .terms-head h1{font-size:24px}' }.
                { #chatScript. 'if(!live)welcome("这是主页快照","请在接入节点的电脑上打开局域网主页。");'. 'if(!live){
    const link=el("connect-help");
    link.href=presence.dataset.base+"/#session";
    link.firstChild.textContent="打开局域网对话";
    welcome("这是主页快照","请在接入 Rewire 的电脑上打开局域网页面，继续本机主会话。",true);
  }' } }.
            before := Dictionary new.
            after := Dictionary new.
            (install ifTrue: [edits] ifFalse: [edits reversed]) do: [:each |
                | key from to source |
                key := each first.
                from := (install ifTrue: [each second] ifFalse: [each third]) withUnixLineEndings.
                to := (install ifTrue: [each third] ifFalse: [each second]) withUnixLineEndings.
                before at: key ifAbsentPut: [cls >> key].
                source := after at: key ifAbsent: [(before at: key) sourceCode withUnixLineEndings].
                (source allRangesOfSubstring: from) size = 1
                    ifFalse: [self error: 'Unexpected homepage source in ', key].
                after at: key put: (source copyReplaceAll: from with: to) ].
            after keysAndValuesDo: [:key :body |
                (cls compiler source: body; compile) selector = key
                    ifFalse: [self error: 'Unexpected homepage selector'] ].
            [
                #(glossaryStyles chatScript layout) do: [:key |
                    cls compile: (after at: key) classified: (before at: key) protocol name ]
            ] on: Error do: [:err |
                before valuesDo: [:m | cls compile: m sourceCode classified: m protocol name].
                err pass ].
            install ifTrue: [#installed] ifFalse: [#restored] ] ]
