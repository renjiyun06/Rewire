"The main endpoint uses Zinc socket peers. The dedicated loopback listener authenticates Nginx first."
{
{RwMcpServer. #browserRequest:secure:. 'browserRequest: request secure: secure
    | path peer headers host origin permitted node page asset download result lanChat |
    path := request uri pathPrintString.
    node := path = ''/node/sessions''.
    page := path = ''/''.
    asset := RwHomePage webResources at: path ifAbsent: [nil].
    download := path = RwAgentExecutable path.
    (secure or:[node or:[page or:[asset notNil]]]) ifFalse:[^ self dispatch:request].
    headers := request headers.
    peer := headers at:ZnConstants remoteAddressHeader ifAbsent:[nil].
    (self class allowsPeer:peer) ifFalse:[^ self reply:nil status:403].
    host := secure ifTrue:[self class browserAuthority] ifFalse:[self class authority].
    (headers at:''Host'' ifAbsent:[nil]) = host ifFalse:[^ self reply:nil status:403].
    origin := headers at:''Origin'' ifAbsent:[nil].
    (origin notNil and:[origin ~= ((secure ifTrue:[''https://''] ifFalse:[''http://'']),host)])
        ifTrue:[^ self reply:nil status:403].
    "Development opt-in only on the LAN chat endpoint. Keep the device list for
     agent registration, MCP, legacy calls and the default restricted mode."
    lanChat := node and:[
        [ | flag |
          flag := Smalltalk imageDirectory parent / ''node-data'' / ''web-chat-access.txt''.
          flag isFile and:[flag contents trimBoth = ''lan''] ] on:Error do:[:ex|false] ].
    permitted := lanChat or:[
        (node or:[request method = #POST]) and:[self class allowsExecutionFrom:peer] ].
    (request method = #POST and:[permitted not]) ifTrue:[^ self reply:nil status:403].
    node ifTrue:[
        "Normalize only the validated TLS origin for the existing same-origin handler.
        The listener already populated the original socket address. All session checks still apply."
        secure ifTrue:[
            headers at:''Host'' put:self class authority.
            origin ifNotNil:[headers at:''Origin'' put:RwHomePage baseUrl] ].
        result := self nodeMain:request peer:peer.
        result headers
            at:''X-Rewire-Access'' put:(permitted ifTrue:[''write''] ifFalse:[''read'']);
            at:''X-Rewire-Chat-Scope'' put:(lanChat ifTrue:[''lan''] ifFalse:[''devices'']);
            at:''Cache-Control'' put:''no-store''.
        ^ result ].
    asset ifNotNil:[ ^ RwHomePage resource:asset method:request method ].
    origin ifNotNil:[^ self reply:nil status:403].
    page ifTrue:[
        request method = #GET ifTrue:[^ RwHomePage responseFor:nil].
        result := self reply:nil status:405.
        result headers at:''Allow'' put:''GET''.
        ^ result ].
    download ifTrue:[^ RwAgentExecutable responseFor: request method].
    "The TLS listener serves only the chat application and current desktop download."
    ^ self reply:nil status:404'}.
{RwMcpServer class. #browserAuthority. 'browserAuthority
    ^ (ZnNetworkingUtils ipAddressToString:self bindingAddress), '':'', (self port + 1) asString'}.
{RwMcpServer class. #startBrowser. 'startBrowser
    | listener key secret |
    self isTarget ifFalse:[self error:''Wrong Rewire image''].
    listener := self propertyAt:#chatHttps ifAbsent:[nil].
    (listener notNil and:[listener isListening]) ifTrue:[^ true].
    key := Smalltalk imageDirectory parent / ''nginx'' / ''tls'' / ''relay.key''.
    key isFile ifFalse:[^ false].
    secret := key contents.
    (self validBrowserKey:secret) ifFalse:[^ false].
    listener := Active browserListenerOn:self port + 2 bridgeKey:secret.
    [ listener start.
      100 timesRepeat:[
         listener isListening ifTrue:[ self propertyAt:#chatHttps put:listener. ^ true ].
         (Delay forMilliseconds:20) wait ].
      self error:''Rewire HTTPS loopback bridge could not start '' , self browserAuthority
    ] on:Error do:[:ex| listener stop. ex pass ]'}.
{RwMcpServer class. #stopBrowser. 'stopBrowser
    (self propertyAt:#chatHttps ifAbsent:[nil]) ifNotNil:[:s | s stop].
    self removeProperty:#chatHttps ifAbsent:[]'}.
{RwMcpServer class. #stop. 'stop
    self stopBrowser.
    Active ifNotNil:[Active stop. Active := nil].
    ^ self status'}.
{RwMcpServer class. #start. 'start
    | fresh |
    self isTarget ifFalse: [ self error: ''Wrong Rewire image. Not starting MCP.'' ].
    (Active notNil and:[Active isListening])
        ifTrue:[ Active installReader ]
        ifFalse:[ fresh := self new. fresh start. Active := fresh ].
    [ self startBrowser ] on:Error do:[:e | Stdio stderr nextPutAll:''Rewire HTTPS failed to start''; lf].
    ^ self status'}.
{RwHomePage class. #previousWebSources. 'previousWebSources
    "The owning class is a stable key even after removing the web methods on rollback."
    ^ self propertyAt:RwMcpServer ifAbsent:[nil]'}.
{RwHomePage class. #webResources. 'webResources
    ^ self propertyAt:#chatResources38'}.
{RwHomePage class. #resource:method:. 'resource: item method: verb
    | response |
    (#(GET HEAD) includes:verb) ifFalse:[
        response := ZnResponse statusCode:405.
        response headers at:''Allow'' put:''GET, HEAD''; contentLength:0.
        ^ response].
    response := ZnResponse statusCode:200.
    verb = #GET ifTrue:[response entity:(ZnEntity bytes:item second)].
    response headers at:''Content-Type'' put:item first; contentLength:item second size;
        at:''Cache-Control'' put:''no-cache'';
        at:''Cross-Origin-Resource-Policy'' put:''same-origin'';
        at:''X-Content-Type-Options'' put:''nosniff'';
        at:''Content-Security-Policy'' put:''default-src ''''none''''; connect-src ''''self''''; script-src ''''self''''''.
    ^ response'}.
{RwHomePage class. #responseFor:. 'responseFor: info
    | response |
    response := ZnResponse ok:(ZnEntity html:self html).
    response headers at:''Cache-Control'' put:''no-store'';
        at:''X-Content-Type-Options'' put:''nosniff'';
        at:''Referrer-Policy'' put:''no-referrer'';
        at:''Content-Security-Policy'' put:''default-src ''''none''''; connect-src ''''self''''; worker-src ''''self''''; manifest-src ''''self''''; style-src ''''unsafe-inline''''; script-src ''''unsafe-inline''''; img-src ''''self'''' data:; base-uri ''''none''''; frame-ancestors ''''none''''; form-action ''''none''''''.
    ^ response'}.
{RwHomePage class. #html. 'html
    | page |
    page := self layout copyReplaceAll:''@CHAT@'' with:self chatLayout.
    page := page copyReplaceAll:''@SECURE@'' with:(''https://'',RwMcpServer browserAuthority,''/'').
    page := page copyReplaceAll:''@DOWNLOAD@'' with:RwAgentExecutable path.
    page := page copyReplaceAll:''@FILE@'' with:RwAgentExecutable fileName.
    page := page copyReplaceAll:''@SHA256@'' with:RwAgentExecutable digest.
    page := page copyReplaceAll:''@VERSION@'' with:RwAgentExecutable version.
    ^ String streamContents:[:s |
        s nextPutAll:''<!doctype html><html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover,interactive-widget=resizes-content">'';
          nextPutAll:''<meta name="theme-color" content="#FFFFFF"><meta name="mobile-web-app-capable" content="yes"><meta name="apple-mobile-web-app-capable" content="yes"><meta name="apple-mobile-web-app-title" content="Rewire">'';
          nextPutAll:''<link rel="manifest" href="/manifest.webmanifest"><link rel="apple-touch-icon" sizes="180x180" href="/rewire-180.png"><link rel="icon" type="image/png" sizes="192x192" href="/rewire-192.png">'';
          nextPutAll:''<title>Rewire · 对话</title><style>'';nextPutAll:self styles;lf;nextPutAll:self chatStyles;
          nextPutAll:''</style></head><body>'';nextPutAll:self icons;nextPutAll:page;
          nextPutAll:''<script>'';nextPutAll:self script;lf;nextPutAll:self chatScript;nextPutAll:''</script></body></html>'' ]'}.
{RwMcpServer. #handleRequest:. 'handleRequest: request
    ^ [self browserRequest: request secure: false] on: Error do: [:err |
        self reply: (protocol failure: -32603 message: ''Rewire MCP request failed'' id: nil) status: 500 ]'}
}
