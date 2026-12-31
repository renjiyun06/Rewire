"Offline regression for a sandbox with the Excalidraw and Logseq adapters
installed. Never dispatch a turn or invoke the transcription provider."
| relay peer hello target check wav original cases run |
((Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image') and: [
    RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse: [ self error: 'Isolated image required' ].
check := [ :ok :reason | ok ifFalse: [ self error: reason ] ].
relay := Rewire relay.
check value: relay directoryEntries isEmpty value: 'Expected empty directory'.
peer := ZnNetworkingUtils ipAddressToString: RwMcpServer bindingAddress.
hello := { 'op' -> 'hello'. 'agent' -> 'VoiceTest'. 'version' -> '0.36.2'.
    'machine' -> ((UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-)).
    'instance' -> (UUID new asString copyWithout: $-). 'ready' -> true. 'protocol' -> 'object-v1' } asDictionary.
check value: ((relay handle: hello from: peer) at: 'ok') value: 'Registration failed'.
target := (relay nodeForAgent: 'VoiceTest') mainSession id asString.
wav := [ :samples | | bytes |
    bytes := ByteArray new: 44 + (samples * 2).
    bytes replaceFrom: 1 to: 4 with: 'RIFF' asByteArray startingAt: 1.
    bytes unsignedLongAt: 5 put: bytes size - 8 bigEndian: false.
    bytes replaceFrom: 9 to: 40 with: #[87 65 86 69 102 109 116 32 16 0 0 0 1 0 1 0 128 62 0 0 0 125 0 0 2 0 16 0 100 97 116 97] startingAt: 1.
    bytes unsignedLongAt: 41 put: bytes size - 44 bigEndian: false.
    bytes ].
run := [ :kind :samples :valid | | service packet result job bytes |
    packet := { 'id' -> (UUID new asString copyWithout: $-). 'sessionId' -> target.
        'voiceBytes' -> (44 + (samples * 2)). 'preview' -> '/9j/'.
        'scene' -> { 'elements' -> #() } asDictionary.
        'context' -> { 'graph' -> 'Test' } asDictionary } asDictionary.
    service := kind new.
    result := kind == RwCanvasService
        ifTrue: [ service prepareVoice: packet on: 'Test' ]
        ifFalse: [ service start: packet key: 'Test' ].
    valid ifFalse: [
        check value: (result first = 400 and: [ (result second at: 'error') = 'invalid-voice' ])
            value: 'Incorrect size admitted by ', kind name ]
    ifTrue: [
        check value: result first = 202 value: 'Rejected valid length by ', kind name.
        job := kind == RwCanvasService
            ifTrue: [ ((service instVarNamed: 'boards') at: 'Test') turn ]
            ifFalse: [ (service instVarNamed: 'jobs') at: 'Test' ].
        bytes := wav value: samples.
        0 to: bytes size - 1 by: 512000 do: [ :offset | | chunk |
            chunk := bytes copyFrom: offset + 1 to: (offset + 512000 min: bytes size).
            check value: (job accept: { 'index' -> (offset // 512000). 'data' -> chunk base64Encoded } asDictionary)
                value: 'Rejected valid audio by ', kind name ].
        check value: (job status at: 'phase') = 'transcribing' value: 'Missing audio'.
        check value: (job recognizeUsing: [ :blob :active | active value and: [ (blob at: #bytes) = bytes ] ])
            value: 'WAV changed during upload' ] ].
cases := [ :seconds |
    RwRelay compile: 'integrationVoiceMaxMillis ^ ', seconds printString, ' * 1000' classified: original protocolName.
    { RwCanvasService. RwLogseqService } do: [ :kind |
        run value: kind value: 2399 value: false.
        run value: kind value: 4800 value: true.
        run value: kind value: 61 * 16000 value: seconds >= 61.
        run value: kind value: seconds * 16000 value: true.
        run value: kind value: seconds * 16000 + 1 value: false ] ].
original := RwRelay >> #integrationVoiceMaxMillis.
[ cases value: 60. cases value: 120 ]
    ensure: [ RwRelay compile: original sourceCode classified: original protocolName ].
'PASS Excalidraw and Logseq voice length, one-sample overflow and lossless chunk assembly'
