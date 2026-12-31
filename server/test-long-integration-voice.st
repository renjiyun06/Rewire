"Run in a fresh, offline VM with the site adapters installed.
This allocates a real five-hour WAV, mocks transcription and never sends a turn."
| relay guard peer base id wav packet makeWav transcript original result count |
((Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image') and: [
    RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse: [ self error: 'Isolated image required' ].
guard := [ :ok :why | ok ifFalse: [ self error: why ] ].
relay := Rewire relay.
guard value: relay directoryEntries isEmpty value: 'Expected an empty relay'.
peer := ZnNetworkingUtils ipAddressToString: RwMcpServer bindingAddress.
base := { 'op' -> 'hello'. 'agent' -> 'VoiceTest'. 'version' -> '0.36.2'.
    'machine' -> ((UUID new asString copyWithout: $-), (UUID new asString copyWithout: $-)).
    'instance' -> (UUID new asString copyWithout: $-). 'ready' -> true. 'protocol' -> 'object-v1' } asDictionary.
makeWav := [ :size | | bytes |
    bytes := ByteArray new: size.
    bytes replaceFrom: 1 to: 44 with: #[82 73 70 70 0 0 0 0 87 65 86 69 102 109 116 32 16 0 0 0 1 0 1 0 64 31 0 0 128 62 0 0 2 0 16 0 100 97 116 97 0 0 0 0] startingAt: 1.
    bytes unsignedLongAt: 5 put: size - 8 bigEndian: false; unsignedLongAt: 41 put: size - 44 bigEndian: false.
    45 to: size by: 32768 do: [ :i | bytes at: i put: (i // 32768) \\ 251 ].
    bytes at: size put: 51.
    bytes ].
guard value: ([ relay validateIntegrationVoice: (makeWav value: 288000046). false ] on: Error do: [ :e | true ])
    value: 'One excess sample accepted'.
wav := makeWav value: 288000044.
guard value: (relay validateIntegrationVoice: wav) = 18000000 value: 'Lost duration'.
transcript := String new: 150000 withAll: (Character value: 35821).
id := UUID new asString copyWithout: $-.
{ RwCanvasService. RwLogseqService } do: [ :kind | | service target job canvas text delivered |
    "A 563-block test can outlast the simulated node heartbeat."
    guard value: ((relay handle: base from: peer) at: 'ok') value: 'Registration'.
    target := (relay nodeForAgent: 'VoiceTest') mainSession id asString.
    packet := { 'id' -> id. 'sessionId' -> target. 'voiceBytes' -> wav size. 'preview' -> '/9j/'.
        'scene' -> { 'elements' -> #() } asDictionary. 'context' -> { 'graph' -> 'Test' } asDictionary } asDictionary.
    service := kind new.
    canvas := kind == RwCanvasService.
    result := canvas ifTrue: [ service prepareVoice: packet on: 'fixture' ] ifFalse: [ service start: packet key: 'fixture' ].
    guard value: result first = 202 value: 'Admission'.
    job := canvas ifTrue: [ ((service instVarNamed: 'boards') at: 'fixture') turn ]
        ifFalse: [ (service instVarNamed: 'jobs') at: 'fixture' ].
    count := 0.
    0 to: wav size - 1 by: 512000 do: [ :pos | | part |
        part := wav copyFrom: pos + 1 to: (pos + 512000 min: wav size).
        guard value: (job accept: { 'index' -> count. 'data' -> part base64Encoded } asDictionary) value: 'Block rejected'.
        count := count + 1 ].
    guard value: count = 563 value: 'Incomplete upload'.
    job instVarNamed: 'started' put: Time millisecondClockValue - 7200000.
    (job instVarNamed: 'turn') instVarNamed: 'created' put: Time millisecondClockValue - 7200000.
    guard value: (job status at: 'phase') = 'transcribing' value: 'Early timeout'.
    text := job recognizeUsing: [ :blob :active | ((blob at: #bytes) = wav and: [ active value ]) ifTrue: [ transcript ] ].
    delivered := false.
    job publish: text using: [ :turn :who |
        delivered := ((turn scene at: 'voiceTranscript') = transcript and: [ target = who ])
            and: [ (Time millisecondsSince: (turn instVarNamed: 'created')) < 5000 ] ].
    guard value: delivered value: 'Turn expired or lost the transcript' ].
original := RwRelay >> #transcribe:while:.
[
    RwRelay compile: 'transcribe: blob while: active
        (active value and: [ (self validateIntegrationVoice: (blob at: #bytes)) = 18000000
            and: [ (blob at: #bytes) last = 51 ] ]) ifFalse: [ self error: ''Corrupt audio'' ].
        ^ String new: 150000 withAll: (Character value: 35821)'.
    count := 0.
    0 to: wav size - 1 by: 491520 do: [ :pos | | part |
        part := wav copyFrom: pos + 1 to: (pos + 491520 min: wav size).
        result := relay sessionCritical: [ RwRowboatSession voice: id operation: 'chunk' chunk: part
            packet: { 'size' -> wav size. 'offset' -> pos } asDictionary ].
        guard value: result notNil value: 'Rowboat block rejected'.
        count := count + 1 ].
    guard value: count = 586 value: 'Incomplete Rowboat upload'.
    50 timesRepeat: [
        (result at: 'state') = 'working' ifTrue: [
            (Delay forMilliseconds: 100) wait.
            result := relay sessionCritical: [ RwRowboatSession voice: id operation: 'poll' chunk: nil packet: Dictionary new ] ] ].
    guard value: (result at: 'transcript') = transcript value: 'Rowboat transcript mismatch'
] ensure: [ RwRelay compile: original sourceCode classified: original protocolName ].
'PASS five-hour Excalidraw, Logseq and Rowboat WAV assembly, delayed recognition and 150,000-character transcripts'
