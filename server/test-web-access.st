"Run in Check.image after the web release. No socket, production data or Codex calls."
| check server phone path relay request get packet inspect |
(Smalltalk imagePath = (FileLocator home resolve fullName , '/Rewire/incoming/r15/check/Check.image')
    or: [ Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image' ])
    ifFalse:[self error:'Isolated test image required'].
check := [:condition :why | condition ifFalse:[self error:why]].
check value:(RwMcpServer status='Rewire MCP stopped' and: [(Rewire status at:'online') isEmpty]) value:'Not isolated'.
phone := '192.168.1.83'.
path := '/node/sessions'.
relay := Rewire relay.
relay executionPeers: #('192.168.1.81') webChat: 'devices'.
check value:(RwMcpServer allowsExecutionFrom:phone) not value:'Unexpected initial test policy'.
server := RwMcpServer new.
request := [:tls :url :body | | host origin req |
    host := tls ifTrue:[RwMcpServer browserAuthority] ifFalse:[RwMcpServer authority].
    origin := (tls ifTrue:['https://'] ifFalse:['http://']),host.
    req := body ifNil:[ZnRequest get:origin,url] ifNotNil:[ZnRequest post:origin,url].
    req headers at:'Host' put:host; at:ZnConstants remoteAddressHeader put:phone;
        at:'X-Rewire' put:'node-sessions'; at:'Sec-Fetch-Site' put:'same-origin'.
    body ifNotNil:[req headers at:'Origin' put:origin. req entity:(ZnEntity json:body)].
    req ].
get := [:tls | server browserRequest:(request value:tls value:path value:nil) secure:tls].
packet := [:tls :mutate | | req |
    req := request value:tls value:path value:'[]'.
    mutate value:req headers.
    (server browserRequest:req secure:tls) statusLine code ].
inspect := [:open |
    #(false true) do:[:tls | | reply |
        reply:=get value:tls.
        check value:(reply statusLine code=200) value:'Directory unavailable'.
        check value:((reply headers at:'X-Rewire-Access')=(open ifTrue:['write'] ifFalse:['read'])) value:'Wrong access'.
        check value:((reply headers at:'X-Rewire-Chat-Scope')=(open ifTrue:['lan'] ifFalse:['devices'])) value:'Wrong scope'.
        check value:((packet value:tls value:[:h|h])=(open ifTrue:[400] ifFalse:[403])) value:'POST admission mismatch'.
        check value:((packet value:tls value:[:h|h at:'Origin' put:'https://example.invalid'])=403) value:'Wrong origin accepted'.
        check value:((packet value:tls value:[:h|h at:'Host' put:'example.invalid'])=403) value:'Wrong host accepted'.
        check value:((packet value:tls value:[:h|h at:'Sec-Fetch-Site' put:'cross-site'])=403) value:'Cross-site accepted'.
        check value:((packet value:tls value:[:h|h at:ZnConstants remoteAddressHeader put:'192.168.2.83'])=403) value:'Outside LAN'.
        check value:((packet value:tls value:[:h|h removeKey:'Origin'])=403) value:'No origin accepted'.
        check value:((packet value:tls value:[:h|h removeKey:'X-Rewire'])=403) value:'No client header' ].
    #('/agent' '/mcp' '/node/main') do:[:url| | req |
        req:=request value:false value:url value:'[]'.
        url = '/node/main' ifTrue:[req headers at:'X-Rewire' put:'node-main']
            ifFalse:[req headers removeKey:'Origin'].
        check value:((server handleRequest:req) statusLine code=403) value:'Non-chat device check changed' ] ].
inspect value:false.
[
    [relay executionPeers: #('192.168.1.81') webChat: 'invalid'. self error:'Unsupported scope']
        on: Error do: [:err | check value: (err messageText ~= 'Unsupported scope') value:'Invalid scope accepted'].
    inspect value:false.
    relay executionPeers: #('192.168.1.81') webChat: 'lan'.
    inspect value:true.
    check value:((RwMcpServer allowsExecutionFrom:phone) not) value:'Agent/MCP privileges changed'.
] ensure:[relay executionPeers: #('192.168.1.81') webChat: 'devices'].
inspect value:false.
'PASS LAN chat, devices fallback, HTTP/HTTPS POST validation, origin, LAN, agent/MCP isolation and live restore'
