Class {
	#name : 'RwSession',
	#superclass : 'Object',
	#instVars : [
		'id',
		'name',
		'threadId',
		'lastCall',
		'paused',
		'controlVersion',
		'homeNode',
		'localKey',
		'history',
		'historyRevision',
		'icon',
		'appearanceVersion',
		'archivedAt',
		'archiveVersion',
		'pinOrder',
		'pinVersion'
	],
	#category : 'Rewire-Codex',
	#package : 'Rewire-Codex'
}

{ #category : 'rewire-codex' }
RwSession class >> identifiedBy: aSymbol [
 ^ self new initializeId: aSymbol
]

{ #category : 'appearance' }
RwSession >> acceptsAppearanceName: title icon: choice [
    ^ ((title size between: 1 and: 64) and: [
        (self acceptsSessionIcon: choice)
        and: [ title noneSatisfy: [ :c | | n |
            n := c asInteger.
            (n < 32 or: [ n between: 127 and: 159 ]) or: [
                (n between: 8232 and: 8238) or: [ n between: 8294 and: 8297 ] ] ] ] ])
]

{ #category : 'appearance' }
RwSession >> acceptsSessionIcon: key [
    "36 x 36 straight-alpha RGBA8 = 5184 bytes, 6912 Base64 characters without padding.
    No arbitrary URLs, markup, original files or executable image formats."
    key isString ifFalse: [ ^ false ].
    key size <= 32 ifTrue: [ ^ self isPresetIcon: key ].
    (key size = 6919 and: [ key beginsWith: 'rgba36:' ]) ifFalse: [ ^ false ].
    8 to: key size do: [ :i | | n |
        n := (key at: i) asInteger.
        ((n between: 65 and: 90) or: [ (n between: 97 and: 122) or: [
            (n between: 48 and: 57) or: [ n = 43 or: [ n = 47 ] ] ] ])
            ifFalse: [ ^ false ] ].
    ^ true
]

{ #category : 'persistence' }
RwSession >> afterRestart [
    "Never replay an interrupted business operation on restart."
    lastCall := nil.
    history do: [ :item |
        (#('completed' 'cancelled' 'failed') includes: (item at: 'state')) ifFalse: [
            item at: 'state' put: 'failed';
                at: 'answeredAt' put: DateAndTime now asUnixTime;
                at: 'answer' put: '服务端曾重启，未收到本次调用的结果。请先确认执行情况。'.
            (#('transcribing' 'correcting') includes: (item at: 'phase' ifAbsent: [nil]))
                ifTrue: [item at: 'phase' put: 'retry'].
            historyRevision := historyRevision + 1 ] ]
]

{ #category : 'appearance' }
RwSession >> appearanceName: newName icon: newIcon ifVersion: serial [
    "The display name is independent of the local key, context and history."
    | title choice |
    (newName isString and: [ newIcon isString and: [ serial isInteger ] ])
        ifFalse: [ ^ 'invalid-appearance' ].
    title := newName trimBoth copy.
    choice := newIcon copy.
    (self acceptsAppearanceName: title icon: choice)
        ifFalse: [ ^ 'invalid-appearance' ].
    ^ self invocationRelay sessionCritical: [
        serial = self appearanceVersion ifFalse: [ ^ 'stale-appearance' ].
        (name = title and: [ self icon = choice ]) ifFalse: [
            name := title.
            icon := choice.
            appearanceVersion := serial + 1 ].
        nil ]
]

{ #category : 'appearance' }
RwSession >> appearanceVersion [
    ^ appearanceVersion ifNil: [ 0 ]
]

{ #category : 'session archive' }
RwSession >> archiveBinding [
    "A directory action is bound to one session, even when the viewer has
    another conversation selected. Invalidate it after a turn, rename or move."
    ^ id asString, '/', historyRevision asString, '/', self appearanceVersion asString
]

{ #category : 'session archive' }
RwSession >> archiveVersion [
    ^ archiveVersion
]

{ #category : 'session archive' }
RwSession >> archivedAt [
    ^ archivedAt
]

{ #category : 'relay' }
RwSession >> ask: text [
    Rewire assertCanWait.
    ^ (self dispatch: (Message selector: #ask: arguments: {text})
        question: text from: thisContext sender) value
]

{ #category : 'relay' }
RwSession >> askAsync: text [
    ^ self dispatch: (Message selector: #askAsync: arguments: {text})
        question: text from: thisContext sender
]

{ #category : 'relay' }
RwSession >> askAsync: text with: object [
    ^ self dispatch: (Message selector: #askAsync:with: arguments: {text. object})
        question: text from: thisContext sender
]

{ #category : 'mixed messages' }
RwSession >> attachmentFor: call at: index [
    | blob |
    blob := self invocationRelay sessionCritical: [ | row part |
        row := self mixedRow: call id.
        part := (row at: 'parts') at: index.
        ((row at: '_blobs') at: (part at: 'id')) copy ].
    "Keep attachments private. A disk read already returns a fresh ByteArray."
    blob at: #bytes ifPresent: [ :bytes | ^ bytes copy ].
    ^ self class mediaContents: blob
]

{ #category : 'session context' }
RwSession >> beginNewContext [
    "Atomic for all callers. Return nil on success or a refusal reason without changing history."
    ^ self invocationRelay withSession: self do: [ :connection | | issue |
        issue := self contextIssueFor: connection.
        issue ifNotNil: [ ^ issue ].
        self resetExecutionContext.
        nil ]
]

{ #category : 'rewire-codex' }
RwSession >> bindThread: anId [
 (threadId notNil and:[threadId ~= anId]) ifTrue:[self error:'Executor returned an unexpected thread'].
 threadId := anId
]

{ #category : 'history' }
RwSession >> callChanged: aCall [
    "Several calls can be queued. Update exactly the matching question."
    | item |
    item := history detect: [ :entry | (entry at: 'id') = aCall id ] ifNone: [ ^ self ].
    item at: 'state' put: aCall state asString.
    aCall isDone ifTrue: [
        "A reply can be delivered before the agent releases its lease."
        (item includesKey: 'phase') ifTrue: [
            (item at: 'phase') = 'transcribing'
                ifTrue: [ item at: 'phase' put: 'retry' ]
                ifFalse: [ item at: 'phase' put: aCall state asString ] ].
        item at: 'answeredAt' put: aCall endedAt asUnixTime.
        item at: 'answer' put: (aCall isSuccessful
            ifTrue: [ aCall displayText copy ]
            ifFalse: [ aCall state = #cancelled ifTrue: [ '本次调用已取消。' ]
              ifFalse: [ '本次调用未完成。请检查会话状态，确认执行情况后再试。' ] ]) ].
    historyRevision := historyRevision + 1
]

{ #category : 'session context' }
RwSession >> canStartNewContext [
    ^ self invocationRelay withSession: self do: [ :connection |
        (self contextIssueFor: connection) isNil ]
]

{ #category : 'session context' }
RwSession >> contextBinding: base [
    "Reject a stale tab's POST even after the new thread has run. Do not expose either thread id."
    | binding |
    binding := base.
    ((self invocationRelay executionFor: id on: nil) at: 'epoch' ifAbsent: [nil])
        ifNotNil: [ :epoch | binding := base, '/e', epoch asString ].
    "Do not accept a delayed send from before an archive/restore cycle."
    self archiveVersion ifNotNil: [ :version | binding := binding, '/a', version asString ].
    history reverseDo: [ :item |
        (item at: 'contextAfter' ifAbsent: [ false ]) ifTrue: [
            ^ binding, '/', (item at: 'id') asString ] ].
    ^ binding
]

{ #category : 'private' }
RwSession >> contextIssueFor: connection [
    "Caller holds the relay lock. A returned result may still have a worker winding down."
    self isArchived ifTrue: [ ^ 'archived' ].
    (connection isNil or: [ (connection at: #ready) not ]) ifTrue: [ ^ 'not-ready' ].
    (self invocationRelay contextIdle: self) ifFalse: [ ^ 'busy' ].
    self hasContext ifFalse: [ ^ 'no-context' ].
    ^ nil
]

{ #category : 'session control' }
RwSession >> controlVersion [
    ^ controlVersion ifNil: [ 'initial' ]
]

{ #category : 'session control' }
RwSession >> currentCall [
    "The call being worked on, including an interrupted call awaiting continuation."
    ^ self invocationRelay currentCallFor: self
]

{ #category : 'relay' }
RwSession >> dispatch: aMessage question: text from: frame [
    | call async |
    self isArchived ifTrue: [ self error: '会话已归档' ].
    (text isString and: [ text trimBoth isNotEmpty and: [ text size <= 65536 ] ])
        ifFalse: [ self error: 'Expected a question or message name of 1 to 65536 characters' ].
    async := #(#askAsync: #askAsync:with:) includes: aMessage selector.
    call := RwInvocation for: self prompt: text.
    (async or: [ aMessage selector = #ask: ]) ifTrue: [ call requireText ].
    call attach: aMessage from: frame async: async.
    ^ self invocationRelay submit: call
]

{ #category : 'mixed messages' }
RwSession >> displayQuestionFor: parts [
    "Plain text fallback for queue summaries and clients without inline attachments."
    ^ String streamContents: [ :s |
        parts do: [ :p | | kind |
            kind := p at: 'kind'.
            kind = 'text' ifTrue: [ s nextPutAll: (p at: 'text') ] ifFalse: [
                kind = 'voice'
                    ifTrue: [ s nextPutAll: '【语音】' ]
                    ifFalse: [ s nextPutAll: '【附件 · '; nextPutAll: (p at: 'name'); nextPutAll: '】' ] ] ] ]
]

{ #category : 'mixed messages' }
RwSession >> displayTurns [
    "Only modify detached copies. Keep full history and model input, including legacy corrections, intact."
    ^ self turns do: [ :row |
        row at: 'parts' ifPresent: [ :parts |
            row at: 'question' put: (self displayQuestionFor: parts).
            parts do: [ :part |
                part removeKey: 'transcript' ifAbsent: [ ].
                part removeKey: 'corrected' ifAbsent: [ ] ] ] ]
]

{ #category : 'object invocations' }
RwSession >> doesNotUnderstand: aMessage [
    "Invoke the session for messages not implemented locally. Preserve the actual sender, including its outer frames."
    | reservation |
    Rewire assertCanWait.
    reservation := RwReservedChat value.
    reservation ifNotNil: [
        ^ (reservation activateChat: aMessage from: thisContext sender session: self) value ].
    ^ (self dispatch: aMessage question: aMessage selector asString from: thisContext sender) value
]

{ #category : 'execution settings' }
RwSession >> executorKind [
    "One source of truth. Pre-upgrade profiles have no executor discriminator."
    ^ (self executionSettings at: 'executor' ifAbsent: [ 'codex' ]) asSymbol
]

{ #category : 'private' }
RwSession >> resetExecutionContext [
    "Called under the relay lock. Keep the Rewire session and its transcript."
    history ifNotEmpty: [ history last at: 'contextAfter' put: true ].
    threadId := nil.
    historyRevision := historyRevision + 1.
    (RwRelay respondsTo: #journalContext:) ifTrue: [ RwRelay journalContext: self ]
]

{ #category : 'execution settings' }
RwSession >> executionProfile [
    "Current settings and their version remain readable offline. Options require a live executor."
    ^ self invocationRelay withSession: self do: [ :connection | | state options |
        state := self invocationRelay executionFor: self id on: connection.
        options := connection ifNil: [ #() ] ifNotNil: [ connection at: #models ifAbsent: [ #() ] ].
        { 'current' -> (state at: 'current'). 'serial' -> (state at: 'serial').
          'options' -> options deepCopy } asDictionary ]
]

{ #category : 'execution settings' }
RwSession >> executionSettings [
    ^ self invocationRelay sessionCritical: [
        (self invocationRelay executionFor: id on: nil) at: 'current' ]
]

{ #category : 'execution settings' }
RwSession >> executionSettings: settings [
    "Convenience for an immediate write. Editors retain the serial from executionProfile."
    ^ self invocationRelay sessionCritical: [
        self executionSettings: settings ifVersion: ((self invocationRelay executionFor: id on: nil) at: 'serial') ]
]

{ #category : 'execution settings' }
RwSession >> executionSettings: settings ifVersion: serial [
    "Change only future leases. Check the executor and revision in the same transaction."
    ^ self invocationRelay withSession: self do: [ :connection | | relay |
        relay := self invocationRelay.
        self isArchived ifTrue: [ ^ 'archived' ].
        (connection isNil or: [ (connection at: #ready) not ]) ifTrue: [ ^ 'not-ready' ].
        (connection includesKey: #models) ifFalse: [ ^ 'upgrade-required' ].
        (relay permitsSettings: settings on: connection) ifFalse: [ ^ 'invalid-profile' ].
        serial = ((relay executionFor: id on: connection) at: 'serial') ifFalse: [ ^ 'stale-profile' ].
        (settings at: 'executor' ifAbsent: [ 'codex' ]) ~= self executorKind asString ifTrue: [
            (relay contextIdle: self) ifFalse: [ ^ 'busy' ].
            self resetExecutionContext ].
        relay storeExecution: settings for: id on: connection.
        nil ]
]

{ #category : 'session context' }
RwSession >> hasContext [
    "Some pre-upgrade program sessions have a thread but no recorded turns."
    ^ threadId notNil and: [ history isEmpty or: [
        (history last at: 'contextAfter' ifAbsent: [ false ]) not ] ]
]

{ #category : 'history' }
RwSession >> hasRequest: requestId [
    ^ history anySatisfy: [ :entry | (entry at: 'request') = requestId ]
]

{ #category : 'appearance' }
RwSession >> icon [
    ^ (icon ifNil: [ 'chat' ]) copy
]

{ #category : 'appearance' }
RwSession >> icon: newIcon [
    self invocationRelay sessionCritical: [
        (self appearanceName: self name icon: newIcon ifVersion: self appearanceVersion)
            ifNotNil: [ :issue | self error: issue ] ]
]

{ #category : 'rewire-codex' }
RwSession >> id [
 ^ id
]

{ #category : 'mixed messages' }
RwSession >> inCurrentContext: row [
    history reverseDo: [ :item |
        (item at: 'contextAfter' ifAbsent: [false]) ifTrue: [ ^ false ].
        item == row ifTrue: [ ^ true ] ].
    ^ false
]

{ #category : 'initialization' }
RwSession >> initializeId: aSymbol [
    id := aSymbol.
    name := id = #main ifTrue: [ '会话 01' ] ifFalse: [ id asString ].
    icon := 'chat'.
    appearanceVersion := 0.
    history := OrderedCollection new.
    historyRevision := 0
]

{ #category : 'initialization' }
RwSession >> initializeNode: owner key: local [
    homeNode := owner.
    localKey := local copy.
    name := localKey = 'main' ifTrue: [ '会话 01' ] ifFalse: [ localKey copy ]
]

{ #category : 'object invocations' }
RwSession >> invocationRelay [
    ^ Rewire relay
]

{ #category : 'session archive' }
RwSession >> isArchived [
    ^ archivedAt notNil
]

{ #category : 'session control' }
RwSession >> isBusy [
    ^ self isIdle not
]

{ #category : 'session status' }
RwSession >> isIdle [
    ^ self invocationRelay isIdleFor: self
]

{ #category : 'session status' }
RwSession >> isOnline [
    ^ self invocationRelay isOnlineFor: self
]

{ #category : 'session control' }
RwSession >> isPaused [
    ^ paused == true
]

{ #category : 'history' }
RwSession >> isPending [
    ^ history anySatisfy: [ :item |
        (#('completed' 'failed' 'cancelled') includes: (item at: 'state')) not ]
]

{ #category : 'appearance' }
RwSession >> isPresetIcon: key [
    ^ #('chat' 'folder' 'book' 'code' 'briefcase' 'bulb' 'chart' 'star' 'home' 'person' 'team' 'heart' 'pin' 'bookmark' 'flag' 'tag' 'check' 'clock' 'bell' 'search' 'mail' 'send' 'lock' 'bolt' 'calendar' 'todo' 'clipboard' 'file' 'report' 'sheet' 'slides' 'note' 'archive' 'inbox' 'clip' 'pencil' 'building' 'badge' 'phone' 'target' 'trend' 'pie' 'wallet' 'receipt' 'calculator' 'box' 'printer' 'meeting' 'terminal' 'chip' 'robot' 'database' 'server' 'monitor' 'mobile' 'cloud' 'globe' 'wifi' 'link' 'branch' 'layers' 'bug' 'shield' 'key' 'gear' 'tool' 'plug' 'flask' 'pulse' 'network' 'rocket' 'keyboard' 'palette' 'brush' 'image' 'camera' 'film' 'play' 'music' 'mic' 'headset' 'wave' 'pen' 'feather' 'type' 'layout' 'scissors' 'crop' 'cube' 'shapes' 'wand' 'rainbow' 'game' 'megaphone' 'frame' 'gem' 'sun' 'moon' 'leaf' 'flower' 'mountain' 'coffee' 'meal' 'cake' 'gift' 'shop' 'paw' 'cat' 'travel' 'map' 'location' 'car' 'train' 'bike' 'ball' 'medal' 'study' 'health' 'anchor' 'compass') includes: key
]

{ #category : 'routing' }
RwSession >> key [
    ^ localKey ifNil: [ id asString ] ifNotNil: [ localKey copy ]
]

{ #category : 'rewire-codex' }
RwSession >> lastCall [
 ^ lastCall
]

{ #category : 'mixed messages' }
RwSession >> mediaBytes: asset [
    ^ (self mediaBlob: asset) ifNotNil: [ :blob | self class mediaContents: blob ]
]

{ #category : 'voice files' }
RwSession >> mediaBlob: asset [
    "Resolve inside the authorized session. A packet must never choose a path."
    history reverseDo: [ :row |
        (row at: '_blobs' ifAbsent: [nil]) ifNotNil: [ :blobs |
            blobs at: asset ifPresent: [ :blob | ^ blob ] ] ].
    ^ nil
]

{ #category : 'voice files' }
RwSession class >> voiceFile: asset [
    | dir |
    (asset isString and: [ asset size = 36 and: [ (UUID fromString: asset) asString = asset ] ])
        ifFalse: [ self error: 'Invalid voice id' ].
    dir := Smalltalk imageDirectory / 'voice-files'.
    dir isSymlink ifTrue: [ self error: 'Unsafe voice directory' ].
    ^ dir / (asset, '.wav')
]

{ #category : 'voice files' }
RwSession class >> verifyVoice: file against: bytes [
    "Compare the closed file byte for byte without allocating another long recording."
    file isSymlink ifTrue: [ self error: 'Unsafe voice file' ].
    file binaryReadStreamDo: [ :input |
        input size = bytes size ifFalse: [ self error: 'Incorrect voice file length' ].
        1 to: bytes size by: 1048576 do: [ :start | | end |
            end := start + 1048575 min: bytes size.
            (input next: end - start + 1) = (bytes copyFrom: start to: end)
                ifFalse: [ self error: 'Voice file mismatch' ] ] ]
]

{ #category : 'voice files' }
RwSession class >> writeVoice: bytes as: asset [
    "Never replace an existing recording, including after restoring an older image."
    | path temp |
    path := self voiceFile: asset.
    path parent ensureCreateDirectory.
    path exists ifTrue: [ ^ self verifyVoice: path against: bytes ].
    temp := path parent / (UUID new asString, '.part').
    [ temp binaryWriteStreamDo: [ :out | out nextPutAll: bytes ].
      self verifyVoice: temp against: bytes.
      temp copy renameTo: path basename ]
        ensure: [ temp ensureDelete ]
]

{ #category : 'voice files' }
RwSession class >> readMedia: blob offset: offset count: count [
    "The desktop and Web readers request bounded ranges. Do not cache them in history."
    | file |
    blob at: #bytes ifPresent: [ :bytes |
        (offset = 0 and: [ count = bytes size ]) ifTrue: [ ^ bytes ].
        ^ bytes copyFrom: offset + 1 to: offset + count ].
    file := self voiceFile: (blob at: #voiceFile).
    file isSymlink ifTrue: [ self error: 'Unsafe voice file' ].
    ^ file binaryReadStreamDo: [ :input | | bytes |
        input size = (blob at: #size) ifFalse: [ self error: 'Incorrect voice file length' ].
        input position: offset.
        bytes := input next: count.
        bytes size = count ifFalse: [ self error: 'Incomplete voice file' ].
        bytes ]
]

{ #category : 'voice files' }
RwSession class >> mediaContents: blob [
    "Full audio is only needed for explicit attachment reads or the speech upload."
    blob at: #bytes ifPresent: [ :bytes | ^ bytes ].
    ^ self readMedia: blob offset: 0 count: (blob at: #size)
]

{ #category : 'voice files' }
RwSession >> storeVoicesIn: row [
    "Called outside the relay lock by both the mixed-message worker and migration.
    Keep the original on failure. Never move ordinary files, even a file named voice.wav."
    | relay moved |
    relay := self invocationRelay.
    moved := 0.
    (row at: 'parts') do: [ :part |
        (part at: 'kind') = 'voice' ifTrue: [ | asset blob bytes |
            asset := part at: 'id'.
            bytes := relay sessionCritical: [
                blob := (row at: '_blobs') at: asset.
                blob at: #bytes ifAbsent: [ nil ] ].
            bytes ifNotNil: [
                [ bytes size = (part at: 'size') ifFalse: [ self error: 'Voice size mismatch' ].
                  self class writeVoice: bytes as: asset.
                  relay sessionCritical: [
                      ((blob at: #bytes ifAbsent: [ nil ]) == bytes) ifTrue: [
                          blob at: #voiceFile put: asset; at: #size put: bytes size; removeKey: #bytes.
                          moved := moved + 1 ] ] ]
                    on: Error do: [ :error | 'Rewire: voice file unavailable, kept in image' traceCr ] ] ] ].
    ^ moved
]

{ #category : 'voice files' }
RwSession >> migrateVoiceFiles [
    "Process an independent row list, including archives. Let active transcription
    finish using its current source. Rerunning this is safe."
    | rows |
    rows := self invocationRelay sessionCritical: [
        history select: [ :row | (row includesKey: '_blobs') and: [
            (row at: 'phase' ifAbsent: [ nil ]) ~= 'transcribing' ] ] ].
    ^ rows sumNumbers: [ :row | self storeVoicesIn: row ]
]

{ #category : 'mixed messages' }
RwSession >> mixedRow: callId [
    "Only under the relay lock."
    ^ history detect: [ :row | (row at: 'id') = callId and: [ row includesKey: '_blobs' ] ] ifNone: [ nil ]
]

{ #category : 'rewire-codex' }
RwSession >> name [
    ^ name copy
]

{ #category : 'rewire-codex' }
RwSession >> name: newName [
    self invocationRelay sessionCritical: [
        (self appearanceName: newName icon: self icon ifVersion: self appearanceVersion)
            ifNotNil: [ :issue | self error: issue ] ]
]

{ #category : 'routing' }
RwSession >> node [
    "Membership of a desktop directory. Other sessions can be routed separately."
    ^ homeNode
]

{ #category : 'session control' }
RwSession >> pause [
    ^ self invocationRelay setPaused: true for: self
]

{ #category : 'session pinning' }
RwSession >> pinBinding [
    "Pinning never invalidates chat, context, or execution bindings."
    ^ id asString, '/p', (pinVersion ifNil: [ 0 ]) asString
]

{ #category : 'session pinning' }
RwSession >> pinOrder [
    ^ pinOrder ifNil: [ 0 ]
]

{ #category : 'rewire-codex' }
RwSession >> printOn: stream [
 stream nextPutAll:'RwSession('; print: id; nextPutAll:' · '; nextPutAll: name; nextPut:$)
]

{ #category : 'mixed messages' }
RwSession >> recordMixed: parts blobs: blobs phase: phase [
    | row |
    row := history last.
    row at: 'parts' put: parts; at: '_blobs' put: blobs; at: 'phase' put: phase.
    historyRevision := historyRevision + 1.
    ^ row
]

{ #category : 'mixed messages' }
RwSession >> refreshMixed: row [
    row at: 'question' put: (String streamContents: [ :s |
        (row at: 'parts') do: [ :p | | kind |
            kind := p at: 'kind'.
            kind = 'text' ifTrue: [ s nextPutAll: (p at: 'text') ] ifFalse: [
                kind = 'voice'
                    ifTrue: [ s nextPutAll: '【语音】'; nextPutAll: (p at: 'corrected' ifAbsent: [ p at: 'transcript' ifAbsent: [ '' ] ]) ]
                    ifFalse: [ s nextPutAll: '【附件 · '; nextPutAll: (p at: 'name'); nextPutAll: '】' ] ] ] ]).
    historyRevision := historyRevision + 1
]

{ #category : 'history' }
RwSession >> remember: aCall [
    self remember: aCall request: aCall id
]

{ #category : 'history' }
RwSession >> remember: aCall request: requestId [
    "Some older relays append the turn before queue insertion."
    self isArchived ifTrue: [ self error: '会话已归档' ].
    lastCall := aCall.
    "Legacy submit: also reaches this hook for program calls. The Rowboat
    connector owns its transcript, even when the session is shared."
    aCall class == (Smalltalk globals at: #RwRowboatInvocation ifAbsent: [ nil ]) ifTrue: [ ^ self ].
    history add: { 'id' -> aCall id copy. 'request' -> requestId copy.
       'question' -> aCall question copy. 'state' -> 'queued'. 'answer' -> ''.
       'at' -> aCall startedAt asUnixTime } asDictionary.
    historyRevision := historyRevision + 1
]

{ #category : 'mixed messages' }
RwSession >> replaceMixed: row with: call phase: phase [
    (lastCall isNil or: [ lastCall id = (row at: 'id') ]) ifTrue: [ lastCall := call ].
    row at: 'id' put: call id copy; at: 'phase' put: phase; at: 'answer' put: ''; at: 'state' put: 'queued';
        removeKey: 'answeredAt' ifAbsent: [ ].
    self refreshMixed: row
]

{ #category : 'session control' }
RwSession >> resume [
    ^ self invocationRelay setPaused: false for: self
]

{ #category : 'history' }
RwSession >> revision [
    ^ historyRevision
]

{ #category : 'session control' }
RwSession >> sessionStatus [
    "One coherent observation for business programs and inspectors."
    ^ self invocationRelay sessionStatusFor: self
]

{ #category : 'private' }
RwSession >> setArchivedUnderLock: flag [
    "RwRelay checks idleness and membership before changing this state.
    Neither the transcript nor the executor thread is replaced."
    flag ifTrue: [ self setPinnedUnderLock: false ].
    archivedAt := flag ifTrue: [ DateAndTime now asUnixTime ].
    historyRevision := historyRevision + 1.
    archiveVersion := historyRevision
]

{ #category : 'private' }
RwSession >> setPinnedUnderLock: flag [
    "Use this node's order under the relay lock. No ties on quick successive clicks."
    pinOrder := flag ifTrue: [
        (homeNode sessions inject: 0 into: [ :highest :each | highest max: each pinOrder ]) + 1 ].
    pinVersion := (pinVersion ifNil: [ 0 ]) + 1
]

{ #category : 'session control' }
RwSession >> setPausedUnderLock: aBoolean [
    "Only RwRelay changes this field, in the same critical section as dispatch."
    paused := aBoolean.
    controlVersion := UUID new asString
]

{ #category : 'rewire-codex' }
RwSession >> threadId [
 ^ threadId
]

{ #category : 'history' }
RwSession >> turns [
    "Return detached records. Neither UI nor program clients should mutate the transcript."
    ^ self invocationRelay sessionCritical: [ (history collect: [ :row |
        row copy removeKey: '_blobs' ifAbsent: [ ]; yourself ]) asArray deepCopy ]
]

{ #category : 'session control' }
RwSession >> waitingCalls [
    "Ordered, not yet started. Return calls, never the mutable jobs collection."
    ^ self invocationRelay waitingCallsFor: self
]

{ #category : 'reply files' }
RwSession >> storeReplyFiles: publications for: callId [
    "Only completed, referenced files reach the private store. Names come
    from the relay's UUID generator. Expose metadata, never the node path."
    | item dir written files |
    item := history detect: [ :row | (row at: 'id') = callId ].
    dir := Smalltalk imageDirectory / 'reply-files'.
    written := OrderedCollection new.
    files := OrderedCollection new.
    [ dir ensureCreateDirectory.
      publications do: [ :pub | | meta path bytes |
        meta := pub at: #meta.
        path := dir / (meta at: 'id').
        bytes := pub at: #bytes.
        path exists ifTrue: [ self error: 'Duplicate resource id' ].
        written add: path.
        path binaryWriteStreamDo: [ :out | out nextPutAll: bytes ].
        path size = bytes size ifFalse: [ self error: 'Incomplete reply file' ].
        files add: meta deepCopy ].
      item at: 'replyFiles' put: files asArray ]
        on: Error do: [ :err |
            written do: [ :p | [ p ensureDelete ] on: Error do: [ :ignored | ] ].
            self error: '附件保存失败。请检查服务端存储，或移除引用后再次交回文字。' ]
]

{ #category : 'reply files' }
RwSession >> replyFile: asset offset: offset limit: limit [
    "The caller already checked access to this session. Resolve an opaque id
    only through its committed turn. Read one slice, including after restart."
    | thumb key |
    thumb := asset endsWith: '-thumb'.
    key := thumb ifTrue: [ asset allButLast: 6 ] ifFalse: [ asset ].
    history reverseDo: [ :row |
        row at: 'replyFiles' ifPresent: [ :files |
            files do: [ :meta |
                (meta at: 'id') = key ifTrue: [ | size start path bytes preview |
                    preview := meta at: 'previewSize'.
                    size := thumb ifTrue: [ preview ] ifFalse: [ meta at: 'size' ].
                    ((size > 0 and: [ offset isInteger ]) and: [ offset between: 0 and: size - 1 ])
                        ifFalse: [ ^ nil ].
                    start := (thumb ifTrue: [ 0 ] ifFalse: [ preview ]) + offset.
                    path := Smalltalk imageDirectory / 'reply-files' / (meta at: 'id').
                    bytes := [ path binaryReadStreamDo: [ :input |
                        input size = (preview + (meta at: 'size')) ifFalse: [ ^ nil ].
                        input position: start.
                        input next: (limit min: size - offset) ] ] on: Error do: [ :err | ^ nil ].
                    bytes size = (limit min: size - offset) ifFalse: [ ^ nil ].
                    ^ { 'ok' -> true. 'size' -> size. 'offset' -> offset.
                        'data' -> (ZnBase64Encoder new encode: bytes) } asDictionary ] ] ] ].
    ^ nil
]

{ #category : 'history' }
RwSession >> overviewExcept: seen [
    "Called under the relay lock only when this transcript changes. Keep the
    order of questions even if answers arrive out of order. A voice retry
    gets a different invocation id, so it cannot inherit a stale read."
    | items |
    items := OrderedCollection new.
    history do: [ :turn | | uid state |
        uid := turn at: 'id'.
        state := turn at: 'state'.
        ((state = 'completed' or: [ state = 'failed' ]) and: [
            (seen includes: uid) not and: [ (turn at: 'answer') notEmpty ] ]) ifTrue: [
            items add: { 'id' -> uid. 'failed' -> (state = 'failed').
                'at' -> (turn at: 'answeredAt' ifAbsent: [0]) } asDictionary ] ].
    ^ items asArray
]

{ #category : 'activity journal' }
RwSession >> activityAfter: cursor [
    "Pass 0 for the newest page. Continue with the last returned seq."
    ^ RwRelay journalRead: self id asString data: { 'after' -> cursor } asDictionary
]

{ #category : 'activity journal' }
RwSession >> activityForCall: identifier after: cursor [
    ^ RwRelay journalRead: self id asString data:
        { 'after' -> cursor. 'call' -> identifier asString } asDictionary
]

{ #category : 'activity journal' }
RwSession >> activityBefore: cursor [
    ^ RwRelay journalRead: self id asString data: { 'before' -> cursor } asDictionary
]

{ #category : 'activity journal' }
RwSession >> activityForCall: identifier before: cursor [
    ^ RwRelay journalRead: self id asString data:
        { 'before' -> cursor. 'call' -> identifier asString } asDictionary
]

{ #category : 'activity journal' }
RwSession >> activityRelatedTo: identifier before: cursor [
    "Trusted session inspection. Match explicit Rowboat references, never timestamps."
    ^ RwRelay journalQuery: { 'op' -> 'read'. 'id' -> self id asString.
        'reference' -> identifier asString. 'before' -> cursor } asDictionary
]

{ #category : 'activity journal' }
RwSession >> activityIssuesBefore: cursor [
    ^ RwRelay journalQuery: { 'op' -> 'read'. 'id' -> self id asString.
        'issues' -> true. 'before' -> cursor } asDictionary
]
