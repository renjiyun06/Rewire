"Update the MCP description and the agent download together. Requires object-v1."
[:folder |
    | file sha tool candidate oldTool oldVersion protocol |
    ((RwSession includesSelector: #doesNotUnderstand:) and: [RwRelay includesSelector: #resolve:with:error:])
        ifFalse: [ self error: 'Install object-v1 first' ].
    (#('0.5.0' '0.5.1') includes: RwAgentExecutable version)
        ifFalse: [self error: 'Check current release'].
    file := folder / 'Rewire-Agent-v0.5.1-Windows-x64.exe'.
    sha := '7ef20dc95bdb921788558e02867de0624953d4d3c3cffca6a9dce219b2be755f'.
    file size = 22838784 ifFalse: [self error: 'Incorrect executable length'].
    tool := 'tool
    | schema |
    schema := { ''type'' -> ''object''.
        ''properties'' -> { ''code'' -> { ''type'' -> ''string''. ''minLength'' -> 1 } asDictionary } asDictionary.
        ''required'' -> #(''code''). ''additionalProperties'' -> false } asDictionary.
    ^ { ''name'' -> ''rewire_eval''.
        ''description'' -> ''Evaluate Smalltalk in the live Rewire image with full Playground permissions. Variables persist between calls while running. Can change code, objects and files. For Rewire calls, look up the request directly using Rewire call: ''''<id>'''' with the exact id from the notification. Source edits take effect live. Only save or quit when requested. Inspect before retrying a timeout.''.
        ''inputSchema'' -> schema.
        ''annotations'' -> { ''readOnlyHint'' -> false. ''destructiveHint'' -> true. ''idempotentHint'' -> false. ''openWorldHint'' -> true } asDictionary } asDictionary'.
    candidate := RwMcpProtocol compiler source: tool; compile.
    candidate selector = #tool ifFalse: [self error: 'Unexpected MCP method'].
    oldTool := (RwMcpProtocol >> #tool) sourceCode.
    protocol := (RwMcpProtocol >> #tool) protocol name.
    oldVersion := (RwAgentExecutable class >> #version) sourceCode.
    [
        oldTool = tool ifFalse: [RwMcpProtocol compile: tool classified: protocol].
        (RwAgentExecutable version = '0.5.1' and: [RwAgentExecutable digest = sha]) ifFalse: [
            RwAgentExecutable class compile: 'version
    ^ ''0.5.1''' classified: 'release'.
            RwAgentExecutable installFrom: file expecting: sha ]
    ] on: Error do: [:ex |
        RwMcpProtocol compile: oldTool classified: protocol.
        RwAgentExecutable class compile: oldVersion classified: 'release'.
        ex pass ].
    { RwAgentExecutable version. RwAgentExecutable path. RwAgentExecutable sizeLabel. RwAgentExecutable digest } ]
