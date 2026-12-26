"Install the shared browser endpoint before exposing its UI. Keep the local-only endpoint for clients already open."
| methods edits originals |
methods := {
    { RwRelay. #webGroupsFor:. 'webGroupsFor: peer
    "Called under the relay lock. Expose no device ids, thread ids or agent credentials."
    | entries |
    entries := online values asArray sorted: [ :a :b | (a at: #name) < (b at: #name) ].
    ^ entries collect: [ :record | | sessions |
        sessions := (record at: #node) sessions sorted: [ :a :b |
            a key = ''main'' or: [ b key ~= ''main'' and: [ a key < b key ] ] ].
        { ''agent'' -> (record at: #name). ''local'' -> ((record at: #peer) = peer).
          ''ready'' -> (record at: #ready).
          ''sessions'' -> (sessions collect: [ :each |
             { ''id'' -> each id asString. ''name'' -> each name. ''main'' -> (each key = ''main'').
               ''pending'' -> each isPending } asDictionary ]) } asDictionary ]' }.
    { RwRelay. #webSessionsFor:select:since:sending:. 'webSessionsFor: peer select: selectedId since: known sending: packet
    "The trusted LAN browser picks a node session by its stable id, never by display name.
    Directory reads return no transcript. Never create a session or fall back on a miss."
    ^ lock critical: [ | selected record view binding version result issue |
        self expire.
        selectedId ifNotNil: [
            (selectedId isString and: [ selectedId size = 61 and: [ selectedId beginsWith: ''node_'' ] ])
                ifFalse: [ ^ self reject: ''invalid-session'' ].
            record := online detect: [ :entry |
                selected := (entry at: #node) sessions
                    detect: [ :each | each id asString = selectedId ] ifNone: [ nil ].
                selected notNil ] ifNone: [ nil ] ].
        record ifNil: [ packet ifNotNil: [ ^ self reject: ''missing'' ] ] ifNotNil: [
            "Scope a browser submission to both this registration and this session.
            Reuse the desktop queue, nonce check and ready checks with a scoped binding."
            binding := (record at: #binding), ''/'', selectedId.
            packet ifNotNil: [
                issue := self sendMain: packet session: selected
                    record: (record copy at: #binding put: binding; yourself).
                issue ifNotNil: [ ^ self reject: issue ] ].
            version := binding, ''/'', selected revision asString.
            view := { ''id'' -> selectedId. ''binding'' -> binding. ''revision'' -> version.
                ''pending'' -> selected isPending. ''stored'' -> selected isStored } asDictionary.
            version ~= known ifTrue: [ view at: ''turns'' put: selected turns ] ].
        result := { ''groups'' -> (self webGroupsFor: peer). ''view'' -> view } asDictionary.
        result ]' }.
    { RwMcpServer. #nodeMain:peer:. 'nodeMain: request peer: peer
    "Only the page on the configured LAN origin can use this browser endpoint. No browser POSTs are enabled on /mcp or /agent."
    | headers origin packet data code result directory expected revision |
    directory := request uri pathPrintString = ''/node/sessions''.
    expected := directory ifTrue: [ ''node-sessions'' ] ifFalse: [ ''node-main'' ].
    headers := request headers.
    origin := headers at: ''Origin'' ifAbsent: [ nil ].
    ((headers at: ''Host'' ifAbsent: [ nil ]) = self class authority and: [
        (headers at: ''X-Rewire'' ifAbsent: [ nil ]) = expected and: [
        (headers at: ''Sec-Fetch-Site'' ifAbsent: [ ''same-origin'' ]) = ''same-origin'' and: [
        origin = RwHomePage baseUrl or: [ origin isNil and: [ request method = #GET ] ] ] ] ])
        ifFalse: [ ^ self reply: nil status: 403 ].
    (#(GET POST) includes: request method) ifFalse: [
        result := self reply: nil status: 405.
        result headers at: ''Allow'' put: ''GET, POST''.
        ^ result ].
    request method = #POST ifTrue: [
        (request hasEntity and: [ request contentType notNil and: [ request contentType matches: ZnMimeType applicationJson ] ])
            ifFalse: [ ^ self reply: nil status: 415 ].
        request contents size > 65536 ifTrue: [ ^ self reply: nil status: 413 ].
        packet := [ STONJSON fromString: request contents ] on: Error do: [ :err | nil ].
        (packet isKindOf: Dictionary) ifFalse: [ ^ self reply: nil status: 400 ] ].
    revision := headers at: ''X-Rewire-Revision'' ifAbsent: [ nil ].
    data := directory
        ifTrue: [ Rewire relay webSessionsFor: peer
            select: (headers at: ''X-Rewire-Session'' ifAbsent: [ nil ])
            since: revision sending: packet ]
        ifFalse: [ Rewire relay mainForPeer: peer since: revision sending: packet ].
    code := (data includesKey: ''reason'')
        ifTrue: [ (#(''invalid-session'' ''invalid-message'') includes: (data at: ''reason'')) ifTrue: [ 400 ] ifFalse: [ 409 ] ]
        ifFalse: [ 200 ].
    result := self reply: data status: code.
    result headers at: ''X-Content-Type-Options'' put: ''nosniff''.
    ^ result' }.
    { RwMcpServer. #dispatch:. 'dispatch: request
    | rpc response invalid headers status path allowed peer |
    headers := request headers.
    peer := headers at: ZnConstants remoteAddressHeader ifAbsent: [ nil ].
    (self class allowsPeer: peer)
        ifFalse: [ ^ self reply: nil status: 403 ].
    (#(''/node/main'' ''/node/sessions'') includes: request uri pathPrintString)
        ifTrue: [ ^ self nodeMain: request peer: peer ].
    ((headers at: ''Host'' ifAbsent: [ nil ]) = self class authority
        and: [ (headers at: ''Origin'' ifAbsent: [ nil ]) isNil ])
        ifFalse: [ ^ self reply: nil status: 403 ].
    path := request uri pathPrintString.
    path = RwAgentPrevious path ifTrue: [ ^ RwAgentPrevious responseFor: request method ].
    path = RwAgentExecutable path ifTrue: [ ^ RwAgentExecutable responseFor: request method ].
    path = RwAgentDownload path ifTrue: [ ^ RwAgentDownload responseFor: request method ].
    (#(''/'' ''/mcp'' ''/agent'' ''/health'' ''/agent/status'') includes: path) ifFalse: [ ^ self reply: nil status: 404 ].
    allowed := (#(''/'' ''/health'' ''/agent/status'') includes: path) ifTrue: [ #GET ] ifFalse: [ #POST ].
    request method = allowed ifFalse: [
        response := self reply: nil status: 405.
        response headers at: ''Allow'' put: allowed asString.
        ^ response ].
    path = ''/'' ifTrue: [ ^ RwHomePage responseFor: (Rewire relay statusForPeer: peer) ].
    path = ''/agent/status'' ifTrue: [
        ^ self reply: (Rewire relay statusForPeer: peer) status: 200 ].
    path = ''/health'' ifTrue: [
        ^ self reply: { ''service'' -> ''Rewire''. ''status'' -> ''ok'' } asDictionary status: 200 ].
    (request hasEntity and: [ request contentType notNil and: [ request contentType matches: ZnMimeType applicationJson ] ])
        ifFalse: [ ^ self reply: nil status: 415 ].
    rpc := [ STONJSON fromString: request contents ] on: Error do: [ :err |
        ^ self reply: (protocol failure: -32700 message: ''Parse error'' id: nil) status: 400 ].
    path = ''/agent'' ifTrue: [
        response := Rewire agentRequest: rpc from: peer.
        ^ self reply: response status: (((response at: ''reason'' ifAbsent: [ nil ]) = ''upgrade-required'') ifTrue: [ 409 ] ifFalse: [ 200 ]) ].
    invalid := self checkVersion: rpc headers: headers.
    invalid ifNotNil: [ ^ invalid ].
    response := protocol handle: rpc.
    response ifNil: [ ^ self reply: nil status: 202 ].
    status := 200.
    (headers at: ''MCP-Protocol-Version'' ifAbsent: [ nil ]) = ''2026-07-28'' ifTrue: [
        response at: ''result'' ifPresent: [ :result |
            result at: ''resultType'' put: ''complete''.
            (rpc at: ''method'') = ''tools/list'' ifTrue: [
                result at: ''ttlMs'' put: 0; at: ''cacheScope'' put: ''private'' ] ].
        response at: ''error'' ifPresent: [ :error |
            (error at: ''code'') = -32601 ifTrue: [ status := 404 ] ] ].
    ^ self reply: response status: status' } }.
"Compile before changing the live classes. Skip already installed methods."
originals := OrderedCollection new.
edits := methods reject: [:entry | | current |
    current := entry first compiledMethodAt: entry second ifAbsent: [ nil ].
    current notNil and: [ current sourceCode withUnixLineEndings = entry third withUnixLineEndings ] ].
edits do: [:entry |
    (entry first compiler source: entry third; compile) selector = entry second
        ifFalse: [self error: 'Incorrect selector: ', entry second] ].
[ edits do: [:entry | | current |
    current := entry first compiledMethodAt: entry second ifAbsent: [nil].
    originals add: {entry first. entry second. current}.
    entry first compile: entry third classified: (current ifNil: ['web sessions'] ifNotNil: [current protocol name]) ]
] on: Error do: [:err |
    originals reverseDo: [:entry |
        entry third
            ifNil: [ (entry first includesSelector: entry second) ifTrue: [entry first removeSelector: entry second] ]
            ifNotNil: [:m | entry first compile: m sourceCode classified: m protocol name] ].
    err pass ].
edits size
