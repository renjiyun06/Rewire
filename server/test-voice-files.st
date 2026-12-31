"Synthetic history in the disposable image created by test-voice-files.py."
| relay session check wav blobs parts filePart voicePart row asset blob before file bad
  packet response expected other upload probe original copy |
(Smalltalk imageDirectory parent basename = 'sandbox' and: [
    RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse: [ self error: 'Sandbox only' ].
check := [ :ok :why | ok ifFalse: [ self error: why ] ].
relay := Rewire relay.
session := Rewire session: #voiceArchive.
wav := ByteArray new: 2400044 withAll: 87.
wav replaceFrom: 1 to: 44 with: #[82 73 70 70 0 0 0 0 87 65 86 69 102 109 116 32 16 0 0 0 1 0 1 0 128 62 0 0 0 125 0 0 2 0 16 0 100 97 116 97 0 0 0 0] startingAt: 1.
wav unsignedLongAt: 5 put: wav size - 8 bigEndian: false; unsignedLongAt: 41 put: wav size - 44 bigEndian: false.
wav at: wav size put: 42.
voicePart := { 'name' -> 'voice.wav'. 'kind' -> 'voice'. 'data' -> wav } asDictionary.
filePart := { 'name' -> 'voice.wav'. 'kind' -> 'file'. 'data' -> #[9 8 7] } asDictionary.
blobs := Dictionary new.
parts := relay decodeMixed: {voicePart. filePart} blobs: blobs text: ''.
asset := parts first at: 'id'.
blob := blobs at: asset.
row := { 'id' -> UUID new asString. 'parts' -> parts. '_blobs' -> blobs. 'question' -> 'voice'.
    'phase' -> 'transcribing'. 'state' -> 'completed' } asDictionary.
(session instVarNamed: 'history') add: row.
check value: session migrateVoiceFiles = 0 value: 'avoid racing an active upload'.
row at: 'phase' put: 'retry'.
session setArchivedUnderLock: true.
before := session turns.
packet := { 'asset' -> asset. 'offset' -> 0 } asDictionary.
original := relay mediaReply: blob offset: nil desktop: true.
check value: (original keys asSet = #('ok' 'data') asSet) value: 'legacy raw response'.
file := RwSession voiceFile: asset.
file parent ensureCreateDirectory.
bad := wav copy at: 2000000 put: 123; yourself.
file binaryWriteStreamDo: [ :out | out nextPutAll: bad ].
check value: (session migrateVoiceFiles = 0 and: [ (blob at: #bytes) == wav ]) value: 'collision retained original'.
check value: (file binaryReadStreamDo: [ :input | input upToEnd = bad ]) value: 'collision left disk intact'.
file ensureDelete.
RwSession writeVoice: wav as: asset.
check value: (session migrateVoiceFiles = 1 and: [ session migrateVoiceFiles = 0 ]) value: 'resume, then no-op'.
check value: ((blob includesKey: #bytes) not and: [ (blob at: #voiceFile) = asset ]) value: 'no embedded audio'.
check value: (session isArchived and: [ before = session turns ]) value: 'archive and history stable'.
check value: ((session mediaBytes: (parts second at: 'id')) = #[9 8 7]) value: 'ordinary file untouched'.
check value: ((relay mediaReply: blob offset: nil desktop: true) = original) value: 'same legacy desktop response'.
0 to: wav size - 1 by: 393216 do: [ :start |
    packet at: 'offset' put: start.
    response := relay webMediaSlice: packet session: session.
    expected := wav copyFrom: start + 1 to: (start + 393216 min: wav size).
    check value: ((response at: 'size') = wav size and: [ (response at: 'offset') = start and: [
        (ZnBase64Encoder new decode: (response at: 'data')) = expected ] ]) value: 'lossless bounded Web reads' ].
other := Rewire session: #withoutVoice.
check value: ((relay webMediaSlice: packet session: other) at: 'reason') = 'missing' value: 'wrong session'.
packet at: 'offset' put: wav size.
check value: ((relay webMediaSlice: packet session: session) at: 'reason') = 'invalid-attachment' value: 'bad offset'.
check value: ([ RwSession voiceFile: '../unsafe.wav'. false ] on: Error do: [ :err | true ]) value: 'invalid path'.
packet at: 'offset' put: 0.
file ensureDelete.
check value: ((relay webMediaSlice: packet session: session) at: 'reason') = 'missing' value: 'missing file'.
file binaryWriteStreamDo: [ :out | out nextPutAll: #[1 2 3] ].
check value: ((relay mediaReply: blob offset: nil desktop: true) at: 'reason') = 'missing' value: 'truncated file'.
file ensureDelete.
RwSession writeVoice: wav as: asset.
"Use the real order/nonce handling, stop at the network boundary."
upload := RwRelay newAnonymousSubclass.
upload compile: 'startWatchdog ^self'.
upload compile: 'upload: audio signature: nonce
    profiles ifNotEmpty: [ self error: ''Duplicate upload'' ].
    profiles at: #sent put: audio.
    ^ { ''orderId'' -> ''test'' } asDictionary'.
probe := upload new.
2 timesRepeat: [ probe transcribe: blob while: [ false ] ].
copy := (probe instVarNamed: 'profiles') removeKey: #sent.
check value: (copy = wav and: [ (blob at: #order) = 'test' and: [ (blob includesKey: #bytes) not ] ]) value: 'on-demand retry'.
