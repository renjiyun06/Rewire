Class {
	#name : 'RwMcpProtocol',
	#superclass : 'Object',
	#instVars : [
		'evaluator'
	],
	#category : 'Rewire-MCP',
	#package : 'Rewire-MCP'
}

{ #category : 'rewire-mcp' }
RwMcpProtocol >> call: params id: identifier [
    | args code outcome content |
    (params at: 'name' ifAbsent: [ nil ]) = 'rewire_eval' ifFalse: [
        ^ self failure: -32602 message: 'Unknown tool' id: identifier ].
    args := params at: 'arguments' ifAbsent: [ nil ].
    (args isDictionary and: [ args size = 1 and: [ args includesKey: 'code' ] ]) ifFalse: [
        ^ self failure: -32602 message: 'Expected only the code argument' id: identifier ].
    code := args at: 'code'.
    (code isString and: [ code trimBoth notEmpty ]) ifFalse: [
        ^ self failure: -32602 message: 'Expected nonempty Smalltalk source' id: identifier ].
    outcome := evaluator run: code.
    content := { 'type' -> 'text'. 'text' -> outcome second } asDictionary.
    ^ self result: { 'isError' -> outcome first. 'content' -> { content } } asDictionary id: identifier
]

{ #category : 'rewire-mcp' }
RwMcpProtocol >> capabilities [
    ^ { 'tools' -> Dictionary new } asDictionary
]

{ #category : 'rewire-mcp' }
RwMcpProtocol >> discover [
    ^ { 'supportedVersions' -> self versions. 'capabilities' -> self capabilities.
        '_meta' -> { 'io.modelcontextprotocol/serverInfo' -> self serverInfo } asDictionary.
        'ttlMs' -> 0. 'cacheScope' -> 'private'. 'resultType' -> 'complete' } asDictionary
]

{ #category : 'rewire-mcp' }
RwMcpProtocol >> failure: errorCode message: description id: identifier [
    ^ { 'jsonrpc' -> '2.0'. 'id' -> identifier.
        'error' -> { 'code' -> errorCode. 'message' -> description } asDictionary } asDictionary
]

{ #category : 'rewire-mcp' }
RwMcpProtocol >> handle: rpc [
    | identifier method params version |
    (rpc isDictionary and: [ (rpc at: 'jsonrpc' ifAbsent: [ nil ]) = '2.0' ]) ifFalse: [
        ^ self failure: -32600 message: 'Invalid request' id: nil ].
    identifier := rpc at: 'id' ifAbsent: [ nil ].
    method := rpc at: 'method' ifAbsent: [ nil ].
    method isString ifFalse: [ ^ self failure: -32600 message: 'Expected method' id: nil ].
    (rpc includesKey: 'id') ifFalse: [ ^ nil ].
    (identifier isString or: [ identifier isInteger ]) ifFalse: [
        ^ self failure: -32600 message: 'Expected a string or integer request id' id: nil ].
    params := rpc at: 'params' ifAbsent: [ Dictionary new ].
    params isDictionary ifFalse: [ ^ self failure: -32602 message: 'Invalid params' id: identifier ].
    method = 'initialize' ifTrue: [
        version := params at: 'protocolVersion' ifAbsent: [ nil ].
        (#('2025-03-26' '2025-06-18' '2025-11-25') includes: version)
            ifFalse: [ version := '2025-11-25' ].
        ^ self result: { 'protocolVersion' -> version. 'capabilities' -> self capabilities.
            'serverInfo' -> self serverInfo } asDictionary id: identifier ].
    method = 'server/discover' ifTrue: [ ^ self result: self discover id: identifier ].
    method = 'ping' ifTrue: [ ^ self result: Dictionary new id: identifier ].
    method = 'tools/list' ifTrue: [ ^ self result: { 'tools' -> { self tool } } asDictionary id: identifier ].
    method = 'tools/call' ifTrue: [ ^ self call: params id: identifier ].
    ^ self failure: -32601 message: 'Method not found' id: identifier
]

{ #category : 'rewire-mcp' }
RwMcpProtocol >> initialize [
    super initialize.
    evaluator := RwEvaluator new
]

{ #category : 'rewire-mcp' }
RwMcpProtocol >> result: object id: identifier [
    ^ { 'jsonrpc' -> '2.0'. 'id' -> identifier. 'result' -> object } asDictionary
]

{ #category : 'rewire-mcp' }
RwMcpProtocol >> serverInfo [
    ^ { 'name' -> 'rewire'. 'version' -> '1.0.0' } asDictionary
]

{ #category : 'rewire-mcp' }
RwMcpProtocol >> tool [
    | schema |
    schema := { 'type' -> 'object'.
        'properties' -> { 'code' -> { 'type' -> 'string'. 'minLength' -> 1 } asDictionary } asDictionary.
        'required' -> #('code'). 'additionalProperties' -> false } asDictionary.
    ^ { 'name' -> 'rewire_eval'.
        'description' -> 'Evaluate Smalltalk in the live Rewire image with full Playground permissions. Variables persist between calls while running. Can change code, objects and files. For Rewire calls, look up the request directly using Rewire call: ''<id>'' with the exact id from the notification. Source edits take effect live. Only save or quit when requested. Inspect before retrying a timeout.'.
        'inputSchema' -> schema.
        'annotations' -> { 'readOnlyHint' -> false. 'destructiveHint' -> true. 'idempotentHint' -> false. 'openWorldHint' -> true } asDictionary } asDictionary
]

{ #category : 'rewire-mcp' }
RwMcpProtocol >> versions [
    ^ #('2026-07-28' '2025-11-25' '2025-06-18' '2025-03-26')
]
