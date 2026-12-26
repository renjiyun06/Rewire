"Run on the isolated image after loading r39. Verify upgrades in both directions."
[:base |
 | folder original boot modern check install previous reapply route start |
 Smalltalk imageDirectory basename = 'check' ifFalse:[self error:'Use an isolated check image'].
 folder := base / 'r40'.
 previous := base / 'r39'.
 reapply := Smalltalk compiler evaluate:(previous/'web-picker.st') contents.
 original := RwHomePage html.
 route := (RwMcpServer >> #browserRequest:secure:) sourceCode withUnixLineEndings.
 start := (RwMcpServer class >> #startBrowser) sourceCode withUnixLineEndings.
 check := [:ok :label| ok ifFalse:[self error:label]].
 boot := Smalltalk compiler evaluate:(folder/'load-release.st') contents.
 install := Smalltalk compiler evaluate:(folder/'web-design.st') contents.
 check value:(original includesSubstring:'局域网内均可读写') value:'Expected r39 first'.
 boot value:base.
 modern := RwHomePage html.
 check value:(modern = original) value:'Web UI changed'.
 2 timesRepeat:[
    Smalltalk garbageCollect.
    check value:((RwMcpServer class >> #startBrowser) sourceCode includesSubstring:'browserListenerOn:') value:'Missing Nginx listener'.
    check value:((RwMcpServer >> #browserRequest:secure:) sourceCode withUnixLineEndings = route) value:'Web access policy changed'.
    check value:(RwHomePage webResources size =
        ((base parent / 'nginx' / 'tls' / 'rewire-ca.cer') isFile ifTrue:[7] ifFalse:[6]))
        value:'Missing assets'.
    check value:((install value:folder value:true)=0) value:'Non-idempotent install'.
    check value:((reapply value:previous)>0) value:'r39 rollback failed'.
    check value:(RwHomePage html=original) value:'r39 page differs'.
    check value:((RwMcpServer class >> #startBrowser) sourceCode withUnixLineEndings = start)
        value:'r39 listener differs'.
    check value:((reapply value:previous)=0) value:'Non-idempotent r39 rollback'.
    boot value:base.
    check value:(RwHomePage html=modern) value:'Reinstall differs' ].
 'PASS r39 / r40 repeatable upgrade and rollback with the same UI and permissions' ]
