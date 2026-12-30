Class {
	#name : 'RwMcpServer',
	#superclass : 'Object',
	#instVars : [
		'http',
		'protocol'
	],
	#classVars : [
		'Active'
	],
	#category : 'Rewire-MCP',
	#package : 'Rewire-MCP'
}

{ #category : 'execution settings' }
RwMcpServer class >> allowsExecutionFrom: peer [
    "Development LAN only. Both the agent and its MCP evaluator use the socket peer supplied by Zinc."
    ^ self allowsPeer: peer
]

{ #category : 'relay' }
RwMcpServer class >> allowsPeer: peer [
    "Zinc replaces the virtual remote-address header with the socket peer before dispatch.
    The test LAN is a /24. Do not trust forwarding headers."
    ^ peer isString and: [
        peer beginsWith: (ZnNetworkingUtils ipAddressToString: (self bindingAddress first: 3)), '.' ]
]

{ #category : 'relay' }
RwMcpServer class >> authority [
    ^ (ZnNetworkingUtils ipAddressToString: self bindingAddress), ':', self port asString
]

{ #category : 'relay' }
RwMcpServer class >> bindingAddress [
    ^ #[192 168 1 11]
]

{ #category : 'web' }
RwMcpServer class >> browserAuthority [
    ^ (ZnNetworkingUtils ipAddressToString:self bindingAddress), ':', (self port + 1) asString
]

{ #category : 'rewire-mcp' }
RwMcpServer class >> disableStartup [
    (SessionManager default hasRegistered: self name)
        ifTrue: [ SessionManager default unregisterClassNamed: self name ]
]

{ #category : 'persistence' }
RwMcpServer class >> discardOldProcesses [
    "Only during cold startup. These processes belong to our previous headless VM.
    Do not run their unwind blocks against freshly created sockets or sessions."
    Process allInstancesDo: [ :p | | name |
        name := p name ifNil: [ '' ].
        (p ~~ Processor activeProcess and: [
            (name beginsWith: 'ZnManagingMultiThreadedServer HTTP ') or: [
            #('Rewire Chat sender' 'Rewire MCP - Smalltalk evaluation' 'Rewire relay expiry') includes: name ] ])
                ifTrue: [ p suspend ] ]
]

{ #category : 'rewire-mcp' }
RwMcpServer class >> enableStartup [
    (SessionManager default hasRegistered: self name)
        ifFalse: [ SessionManager default registerUserClassNamed: self name ]
]

{ #category : 'relay' }
RwMcpServer class >> isTarget [
    | home |
    home := OSEnvironment current at: 'REWIRE_HOME' ifAbsent: [ ^ false ].
    ^ (home asFileReference / 'workbench' / 'Rewire.image') fullName
        = Smalltalk imagePath asFileReference fullName
]

{ #category : 'relay' }
RwMcpServer class >> port [
    ^ 47663
]

{ #category : 'rewire-mcp' }
RwMcpServer class >> shutDown: quitting [
    quitting ifTrue: [ self stop ]
]

{ #category : 'rewire-mcp' }
RwMcpServer class >> start [
    | fresh |
    self isTarget ifFalse: [ self error: 'Wrong Rewire image. Not starting MCP.' ].
    (Active notNil and:[Active isListening])
        ifTrue:[ Active installReader ]
        ifFalse:[ fresh := self new. fresh start. Active := fresh ].
    [ self startBrowser ] on:Error do:[:e | Stdio stderr nextPutAll:'Rewire HTTPS failed to start'; lf].
    ^ self status
]

{ #category : 'web' }
RwMcpServer class >> startBrowser [
    | listener key secret |
    self isTarget ifFalse:[self error:'Wrong Rewire image'].
    listener := self propertyAt:#chatHttps ifAbsent:[nil].
    (listener notNil and:[listener isListening]) ifTrue:[^ true].
    key := Smalltalk imageDirectory parent / 'nginx' / 'tls' / 'relay.key'.
    key isFile ifFalse:[^ false].
    secret := key contents.
    (self validBrowserKey:secret) ifFalse:[^ false].
    listener := Active browserListenerOn:self port + 2 bridgeKey:secret.
    [ listener start.
      100 timesRepeat:[
         listener isListening ifTrue:[ self propertyAt:#chatHttps put:listener. ^ true ].
         (Delay forMilliseconds:20) wait ].
      self error:'Rewire HTTPS loopback bridge could not start ' , self browserAuthority
    ] on:Error do:[:ex| listener stop. ex pass ]
]

{ #category : 'relay' }
RwMcpServer class >> startUp: resuming [
    resuming ifTrue: [
        Active := nil.
        self removeProperty: #chatHttps ifAbsent: [] ]
]

{ #category : 'rewire-mcp' }
RwMcpServer class >> status [
    ^ (Active notNil and: [ Active isListening ])
        ifTrue: [ 'Rewire MCP listening at http://', self authority, '/mcp' ]
        ifFalse: [ 'Rewire MCP stopped' ]
]

{ #category : 'rewire-mcp' }
RwMcpServer class >> stop [
    self stopBrowser.
    Active ifNotNil:[Active stop. Active := nil].
    ^ self status
]

{ #category : 'web' }
RwMcpServer class >> stopBrowser [
    (self propertyAt:#chatHttps ifAbsent:[nil]) ifNotNil:[:s | s stop].
    self removeProperty:#chatHttps ifAbsent:[]
]

{ #category : 'web' }
RwMcpServer class >> validBrowserKey: key [
    ^ key isString and:[key size = 64 and:[
        key allSatisfy:[:ch | '0123456789abcdef' includes:ch]]]
]

{ #category : 'web' }
RwMcpServer >> browserListenerOn: port bridgeKey: key [
    (self class validBrowserKey:key) ifFalse:[self error:'Invalid web bridge credential'].
    ^ (ZnManagingMultiThreadedServer on:port)
        bindingAddress:#[127 0 0 1];
        maximumNumberOfConcurrentConnections:32; maximumEntitySize:1048576;
        onRequestRespond:[:req | self proxiedBrowserRequest:req bridgeKey:key];
        yourself
]

{ #category : 'web' }
RwMcpServer >> browserRequest: request secure: secure [
    | path peer headers host origin permitted node page asset download result lanChat access canvas |
    path := request uri pathPrintString.
    access := self class propertyAt: #webAccess ifAbsent: [ nil ].
    (access notNil and: [ path = '/node/main' ]) ifTrue: [ ^ self reply: nil status: 404 ].
    node := path = '/node/sessions'.
    page := path = '/'.
    asset := RwHomePage webResources at: path ifAbsent: [nil].
    download := path = RwAgentExecutable path.
    (secure or:[node or:[page or:[asset notNil]]]) ifFalse:[^ self dispatch:request].
    headers := request headers.
    peer := headers at:ZnConstants remoteAddressHeader ifAbsent:[nil].
    (self class allowsPeer:peer) ifFalse:[^ self reply:nil status:403].
    host := secure ifTrue:[self class browserAuthority] ifFalse:[self class authority].
    (headers at:'Host' ifAbsent:[nil]) = host ifFalse:[^ self reply:nil status:403].
    origin := headers at:'Origin' ifAbsent:[nil].
    (origin notNil and:[origin ~= ((secure ifTrue:['https://'] ifFalse:['http://']),host)])
        ifTrue:[^ self reply:nil status:403].
    (secure and: [ node and: [ (headers at: 'X-Rewire' ifAbsent: [ '' ]) = 'rowboat-agent-v1' ] ])
        ifTrue: [ ^ (Smalltalk globals at: #RwRowboatSession ifAbsent: [ ^ self reply: nil status: 503 ])
            handle: request from: peer server: self ].
    (secure and: [ node and: [ (headers at: 'X-Rewire' ifAbsent: [ '' ]) = 'rowboat-directory-v1' ] ])
        ifTrue: [ ^ self rowboatDirectory: request from: peer ].
    "Canvas uses its own credentialed service gateway and existing peer checks.
     Never grant a Web session on the strength of a protocol header."
    canvas := secure and: [ node and: [
        (headers at: 'X-Rewire' ifAbsent: ['']) = 'canvas-v1' ] ].
    (access notNil and: [ (page or: [ node ]) and: [ canvas not ] ]) ifTrue: [
        (access authorize: request secure: secure peer: peer server: self)
            ifNotNil: [ :response | ^ response ] ].
    "Browser write scope stays independent of LAN agent access. The socket peer has already passed the subnet check."
    lanChat := node and: [ Rewire relay webChatScope = 'lan' ].
    permitted := lanChat or:[
        (node or:[request method = #POST]) and:[Rewire relay allowsExecutionFrom: peer] ].
    (request method = #POST and:[permitted not]) ifTrue:[^ self reply:nil status:403].
    canvas ifTrue: [
        ^ (Smalltalk globals at: #RwCanvasService ifAbsent: [ ^ self reply: nil status: 403 ])
            current handle: request from: peer server: self ].
    node ifTrue:[
        "Normalize only the validated TLS origin for the existing same-origin handler.
        The listener already populated the original socket address. All session checks still apply."
        secure ifTrue:[
            headers at:'Host' put:self class authority.
            origin ifNotNil:[headers at:'Origin' put:RwHomePage baseUrl] ].
        result := self nodeMain:request peer:peer.
        result headers
            at:'X-Rewire-Access' put:(permitted ifTrue:['write'] ifFalse:['read']);
            at:'X-Rewire-Chat-Scope' put:(lanChat ifTrue:['lan'] ifFalse:['devices']);
            at:'Cache-Control' put:'no-store'.
        ^ result ].
    asset ifNotNil:[ ^ RwHomePage resource:asset method:request method ].
    origin ifNotNil:[^ self reply:nil status:403].
    page ifTrue:[
        request method = #GET ifTrue:[^ RwHomePage responseFor:nil].
        result := self reply:nil status:405.
        result headers at:'Allow' put:'GET'.
        ^ result ].
    download ifTrue:[^ RwAgentExecutable responseFor: request method].
    "The TLS listener serves only the chat application and current desktop download."
    ^ self reply:nil status:404
]

{ #category : 'web' }
RwMcpServer >> rowboatDirectory: request from: peer [
    "The colocated LAN development app needs the outline, including archived rows.
    This projection has no session selection, browser authority or dispatch (2026-12-30)."
    | relay pick page response |
    relay := Rewire relay.
    (peer = (ZnNetworkingUtils ipAddressToString: self class bindingAddress)
        and: [ relay webChatScope = 'lan'
        and: [ (Smalltalk imageDirectory / 'web' / 'rowboat-directory.enabled') isFile ] ])
        ifFalse: [ ^ self reply: nil status: 403 ].
    (request method = #GET and: [ request hasEntity not and: [ request uri hasQuery not
        and: [ (#('Origin' 'Cookie' 'Authorization' 'X-Rewire-Session' 'X-Rewire-View')
            noneSatisfy: [ :key | request headers includesKey: key ]) ] ] ])
        ifFalse: [ ^ self reply: nil status: 400 ].
    pick := [ :source :keys | | result |
        result := Dictionary new.
        keys do: [ :key | source at: key ifPresent: [ :value | result at: key put: value ] ].
        result ].
    page := relay sessionCritical: [ | directory |
        directory := { 'groups' -> (relay webGroupsFor: peer). 'view' -> nil } asDictionary.
        relay addWebPinsTo: directory writable: false.
        relay addSessionGroupsTo: directory writable: false projects: true.
        directory at: 'groups' put: ((directory at: 'groups') collect: [ :group | | host outline |
            host := pick value: group value: #('agent' 'ready').
            #('sessions' 'archivedSessions') do: [ :list |
                host at: list put: ((group at: list) collect: [ :row |
                    pick value: row value: #('id' 'name' 'main' 'online' 'busy' 'paused' 'pinOrder') ]) ].
            outline := pick value: (group at: 'outline') value: #('members' 'orders').
            outline at: 'folders' put: (((group at: 'outline') at: 'folders') collect: [ :folder |
                pick value: folder value: #('id' 'name' 'parent' 'project') ]).
            host at: 'outline' put: outline.
            host ]).
        directory ].
    response := self reply: page status: 200.
    response headers at: 'X-Rewire-Directory' put: 'rowboat-directory-v1'.
    ^ response
]

{ #category : 'rewire-mcp' }
RwMcpServer >> checkVersion: rpc headers: headers [
    | version params meta declared method identifier response |
    rpc isDictionary ifFalse: [ ^ nil ].
    params := rpc at: 'params' ifAbsent: [ Dictionary new ].
    params isDictionary ifFalse: [ ^ nil ].
    meta := params at: '_meta' ifAbsent: [ Dictionary new ].
    meta isDictionary ifFalse: [ ^ self reply: nil status: 400 ].
    declared := meta at: 'io.modelcontextprotocol/protocolVersion' ifAbsent: [ nil ].
    version := headers at: 'MCP-Protocol-Version' ifAbsent: [ nil ].
    identifier := rpc at: 'id' ifAbsent: [ nil ].
    method := rpc at: 'method' ifAbsent: [ nil ].
    (version notNil and: [ (protocol versions includes: version) not ]) ifTrue: [
        response := protocol failure: -32022 message: 'Unsupported protocol version' id: identifier.
        (response at: 'error') at: 'data' put: { 'supported' -> protocol versions. 'requested' -> version } asDictionary.
        ^ self reply: response status: 400 ].
    (declared notNil or: [ version = '2026-07-28' ]) ifTrue: [
        (version = declared and: [
            (headers at: 'Mcp-Method' ifAbsent: [ nil ]) = method and: [
                method ~= 'tools/call' or: [
                    (headers at: 'Mcp-Name' ifAbsent: [ nil ]) = (params at: 'name' ifAbsent: [ nil ]) ] ] ])
            ifFalse: [ ^ self reply: (protocol failure: -32600 message: 'Header mismatch' id: identifier) status: 400 ] ].
    ^ nil
]

{ #category : 'rewire-mcp' }
RwMcpServer >> configureReceiveBuffer: socket [
    "The Pharo socket plugin takes a native 32-bit option here. On Linux,
    configure the listener so new connections inherit the larger TCP window.
    A platform without this option must still be able to serve requests."
    [ | bytes |
      bytes := ByteArray new: 4.
      bytes unsignedLongAt: 1 put: 131072.
      socket setOption: 'SO_RCVBUF' value: bytes asString ]
        on: Error do: [ :error | nil ]
]

{ #category : 'node sessions' }
RwMcpServer >> dispatch: request [
    | rpc response invalid headers status path allowed peer canPost |
    headers := request headers.
    peer := headers at: ZnConstants remoteAddressHeader ifAbsent: [ nil ].
    (self class allowsPeer: peer)
        ifFalse: [ ^ self reply: nil status: 403 ].
    path := request uri pathPrintString.
    request method = #POST ifTrue: [
        "Only the two direct agent endpoints use the development LAN policy."
        canPost := (#('/mcp' '/agent') includes: path)
            ifTrue: [ self class allowsExecutionFrom: peer ]
            ifFalse: [ Rewire relay allowsExecutionFrom: peer ].
        canPost ifFalse: [ ^ self reply: nil status: 403 ] ].
    path = '/node/main'
        ifTrue: [ ^ self nodeMain: request peer: peer ].
    ((headers at: 'Host' ifAbsent: [ nil ]) = self class authority
        and: [ (headers at: 'Origin' ifAbsent: [ nil ]) isNil ])
        ifFalse: [ ^ self reply: nil status: 403 ].
    path = RwAgentExecutable path ifTrue: [ ^ RwAgentExecutable responseFor: request method ].
    (#('/mcp' '/agent' '/health' '/agent/status') includes: path) ifFalse: [ ^ self reply: nil status: 404 ].
    allowed := (#('/health' '/agent/status') includes: path) ifTrue: [ #GET ] ifFalse: [ #POST ].
    request method = allowed ifFalse: [
        response := self reply: nil status: 405.
        response headers at: 'Allow' put: allowed asString.
        ^ response ].
    path = '/agent/status' ifTrue: [
        ^ self reply: (Rewire relay statusForPeer: peer) status: 200 ].
    path = '/health' ifTrue: [
        ^ self reply: { 'service' -> 'Rewire'. 'status' -> 'ok' } asDictionary status: 200 ].
    (request hasEntity and: [ request contentType notNil and: [ request contentType matches: ZnMimeType applicationJson ] ])
        ifFalse: [ ^ self reply: nil status: 415 ].
    rpc := [ STONJSON fromString: request contents ] on: Error do: [ :err |
        ^ self reply: (protocol failure: -32700 message: 'Parse error' id: nil) status: 400 ].
    path = '/agent' ifTrue: [
        "The agent abandons hello after eight seconds. A late catalogue must
        never reclaim the node after leave or block the next registration."
        ((rpc isKindOf: Dictionary) and: [ (rpc at: 'op' ifAbsent: [ nil ]) = 'hello' ]) ifTrue: [ | started |
            started := headers at: 'X-Rewire-Body-Started' ifAbsent: [ nil ].
            (started isNil or: [ (Time millisecondsSince: started asInteger) >= 8000 ])
                ifTrue: [ ^ self reply: nil status: 408 ] ].
        response := Rewire agentRequest: rpc from: peer.
        ^ self reply: response status: (((response at: 'reason' ifAbsent: [ nil ]) = 'upgrade-required') ifTrue: [ 409 ] ifFalse: [ 200 ]) ].
    invalid := self checkVersion: rpc headers: headers.
    invalid ifNotNil: [ ^ invalid ].
    response := protocol handle: rpc.
    response ifNil: [ ^ self reply: nil status: 202 ].
    status := 200.
    (headers at: 'MCP-Protocol-Version' ifAbsent: [ nil ]) = '2026-07-28' ifTrue: [
        response at: 'result' ifPresent: [ :result |
            result at: 'resultType' put: 'complete'.
            (rpc at: 'method') = 'tools/list' ifTrue: [
                result at: 'ttlMs' put: 0; at: 'cacheScope' put: 'private' ] ].
        response at: 'error' ifPresent: [ :error |
            (error at: 'code') = -32601 ifTrue: [ status := 404 ] ] ].
    ^ self reply: response status: status
]

{ #category : 'rewire-mcp' }
RwMcpServer >> handleRequest: request [
    ^ [self browserRequest: request secure: false] on: Error do: [:err |
        self reply: (protocol failure: -32603 message: 'Rewire MCP request failed' id: nil) status: 500 ]
]

{ #category : 'rewire-mcp' }
RwMcpServer >> initialize [
    super initialize.
    protocol := RwMcpProtocol new
]

{ #category : 'rewire-mcp' }
RwMcpServer >> installReader [
    "Do not keep consumed request buffers in a live snapshot."
    http reader: [ :stream | self readRequestFrom: stream ].
    http serverSocket ifNotNil: [ :socket | self configureReceiveBuffer: socket ]
]

{ #category : 'rewire-mcp' }
RwMcpServer >> isListening [
    ^ http notNil and: [ http isListening ]
]

{ #category : 'node sessions' }
RwMcpServer >> nodeMain: request peer: peer [
    "Only the page on the configured LAN origin can use this browser endpoint. No browser POSTs are enabled on /mcp or /agent."
    | headers origin packet data code result directory expected revision |
    directory := request uri pathPrintString = '/node/sessions'.
    expected := directory ifTrue: [ 'node-sessions' ] ifFalse: [ 'node-main' ].
    headers := request headers.
    origin := headers at: 'Origin' ifAbsent: [ nil ].
    ((headers at: 'Host' ifAbsent: [ nil ]) = self class authority and: [
        (headers at: 'X-Rewire' ifAbsent: [ nil ]) = expected and: [
        (headers at: 'Sec-Fetch-Site' ifAbsent: [ 'same-origin' ]) = 'same-origin' and: [
        origin = RwHomePage baseUrl or: [ origin isNil and: [ request method = #GET ] ] ] ] ])
        ifFalse: [ ^ self reply: nil status: 403 ].
    (#(GET POST) includes: request method) ifFalse: [
        result := self reply: nil status: 405.
        result headers at: 'Allow' put: 'GET, POST'.
        ^ result ].
    request method = #POST ifTrue: [
        (request hasEntity and: [ request contentType notNil and: [ request contentType matches: ZnMimeType applicationJson ] ])
            ifFalse: [ ^ self reply: nil status: 415 ].
        request contents size > 65536 ifTrue: [
            (directory and: [ request contents size <= 530000 and: [
                (headers at: 'X-Rewire-View' ifAbsent: [ nil ]) = 'chat-controls-v1' and: [
                (headers at: 'X-Rewire-Upload' ifAbsent: [ nil ]) = 'block-v1' ] ] ])
                ifFalse: [ ^ self reply: nil status: 413 ] ].
        packet := [ STONJSON fromString: request contents ] on: Error do: [ :err | nil ].
        (packet isKindOf: Dictionary) ifFalse: [ ^ self reply: nil status: 400 ].
        (request contents size > 65536 and: [ (packet at: 'op' ifAbsent: [nil]) ~= 'web-block' ])
            ifTrue: [ ^ self reply: nil status: 413 ] ].
    revision := headers at: 'X-Rewire-Revision' ifAbsent: [ nil ].
    data := directory
        ifTrue: [ | selected |
            selected := headers at: 'X-Rewire-Session' ifAbsent: [ nil ].
            (headers at: 'X-Rewire-View' ifAbsent: [ nil ]) = 'chat-controls-v1'
                ifTrue: [ Rewire relay chatControlsFor: peer select: selected since: revision sending: packet ]
                ifFalse: [ Rewire relay webSessionsFor: peer select: selected since: revision sending: packet ] ]
        ifFalse: [ Rewire relay mainForPeer: peer since: revision sending: packet ].
    code := (data includesKey: 'reason')
        ifTrue: [ (#('invalid-session' 'invalid-message') includes: (data at: 'reason')) ifTrue: [ 400 ] ifFalse: [ 409 ] ]
        ifFalse: [ 200 ].
    result := self reply: data status: code.
    result headers at: 'X-Content-Type-Options' put: 'nosniff'.
    ^ result
]

{ #category : 'web' }
RwMcpServer >> proxiedBrowserRequest: request bridgeKey: key [
    "Zinc sets the virtual address from the socket. Nginx replaces the two
     private headers on every request, including requests on reused sockets."
    | headers presented peer |
    headers := request headers.
    presented := headers at:'X-Rewire-Bridge' ifAbsent:[nil].
    headers removeKey:'X-Rewire-Bridge' ifAbsent:[].
    (headers at:ZnConstants remoteAddressHeader ifAbsent:[nil]) = '127.0.0.1'
        ifFalse:[^ self reply:nil status:403].
    (presented isString and:[presented = key]) ifFalse:[^ self reply:nil status:403].
    peer := headers at:'X-Real-IP' ifAbsent:[nil].
    (self class allowsPeer:peer) ifFalse:[^ self reply:nil status:403].
    headers at:ZnConstants remoteAddressHeader put:peer.
    ^ self browserRequest:request secure:true
]

{ #category : 'rewire-mcp' }
RwMcpServer >> readRequestFrom: stream [
    | request large options |
    request := ZnRequest new.
    request readHeaderFrom: stream.
    "Only the direct agent socket may carry an 8 MiB message plus Base64 and JSON.
    Retain the existing reader limit for the browser bridge, MCP and other peers."
    large := request method = #POST and: [ request uri pathPrintString = '/agent' and: [
        (request headers at: 'Host' ifAbsent: [nil]) = self class authority and: [
        (request headers at: 'Origin' ifAbsent: [nil]) isNil and: [
        (stream isKindOf: SocketStream) and: [
            self class allowsExecutionFrom: (ZnNetworkingUtils ipAddressToString: stream socket remoteAddress) ] ] ] ] ].
    "Also cover existing keep-alive sockets. A Pi catalogue can stall well
    below 64 KiB. The browser block threshold and all entity limits stay intact."
    ((large and: [ (request contentLength ifNil: [ 0 ]) >= 2048 ]) or: [
        (request contentLength ifNil: [ 0 ]) >= 65536 and: [ (stream isKindOf: SocketStream) and: [
            request method = #POST and: [ request uri pathPrintString = '/node/sessions' and: [
                (request headers at: 'X-Rewire-Upload' ifAbsent: [ nil ]) = 'block-v1' ] ] ] ] ])
        ifTrue: [ self configureReceiveBuffer: stream socket ].
    large ifTrue: [
        "Overwrite any client value. Start after headers, excluding idle time
        between requests on a reused connection."
        request headers at: 'X-Rewire-Body-Started' put: Time millisecondClockValue asString.
        options := (ZnCurrentOptions value ifNil: [ ZnOptions globalDefault ]) clone.
        options at: #maximumEntitySize put: 12582912.
        options during: [ request readEntityFrom: stream ] ]
    ifFalse: [ request readEntityFrom: stream ].
    (stream isKindOf: SocketStream) ifTrue: [
        stream isInBufferEmpty ifFalse: [
            request headers at: 'Connection' put: 'close' ].
        stream resetBuffers ].
    ^ request
]

{ #category : 'rewire-mcp' }
RwMcpServer >> reply: object status: status [
    | response |
    response := ZnResponse statusCode: status.
    response headers at: 'Cache-Control' put: 'no-store'.
    object
        ifNil: [ response headers contentLength: 0 ]
        ifNotNil: [ response entity: (ZnEntity json: (STONJSON toString: object)) ].
    ^ response
]

{ #category : 'rewire-mcp' }
RwMcpServer >> start [
    http := (ZnServer on: self class port)
        bindingAddress: self class bindingAddress;
        maximumEntitySize: 1048576;
        maximumNumberOfConcurrentConnections: 16;
        delegate: self;
        yourself.
    self installReader.
    http start.
    100 timesRepeat: [
        http isListening ifTrue: [
            self configureReceiveBuffer: http serverSocket.
            ^ self ].
        (Delay forMilliseconds: 20) wait ].
    http stop.
    self error: 'Rewire HTTP could not bind ', self class authority
]

{ #category : 'rewire-mcp' }
RwMcpServer >> stop [
    http ifNotNil: [ http stop ]
]
