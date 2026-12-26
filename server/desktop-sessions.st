"Rewire desktop sessions 0.4. Load only in the Rewire server image. No snapshot or restart."
Smalltalk imagePath = (FileLocator home resolve fullName , '/Rewire/workbench/Rewire.image') ifFalse: [ self error: 'Unexpected Rewire image' ].
RwNode compile: 'desktopIndex
    ^ Smalltalk imageDirectory parent / ''node-data'' / ((self identifierFor: ''main'') asString, ''.sessions'')' classified: 'node sessions'.

RwNode compile: 'storeKeys: names
    "Session snapshot IDs are opaque. Store names separately by node so they can be rediscovered."
    | file temporary |
    file := self desktopIndex.
    file parent ensureCreateDirectory.
    temporary := file parent / (file basename, ''.new'').
    temporary binaryWriteStreamDo: [ :s | s truncate. s nextPutAll: (STONJSON toString: names asArray) utf8Encoded ].
    file ensureDelete.
    temporary renameTo: file basename' classified: 'node sessions'.

RwNode compile: 'initializeMachine: identifier
    | file names |
    machine := identifier copy.
    sessions := Dictionary new.
    guard := Mutex new.
    self mainSession.
    file := self desktopIndex.
    file exists ifFalse: [ ^ self ].
    names := STONJSON fromString: file contents.
    names do: [ :key | sessions at: key ifAbsentPut: [ RwNodeSession new initializeNode: self key: key ] ]' classified: 'node sessions'.

RwNode compile: 'session: aKey
    | local |
    (aKey isString and: [ (aKey size between: 1 and: 64) and: [
        aKey allSatisfy: [ :c | c isAlphaNumeric or: [ ''_-'' includes: c ] ] ] ])
        ifFalse: [ self error: ''Invalid node session name'' ].
    local := aKey asString copy.
    ^ guard critical: [ sessions at: local ifAbsentPut: [ | created |
        created := RwNodeSession new initializeNode: self key: local.
        local = ''main'' ifFalse: [ self storeKeys: (sessions keys copyWith: local) ].
        created ] ]' classified: 'node sessions'.

RwRelay compile: 'desktopPage: data record: record
    "Invoked under the relay lock, only after checking peer, name and instance."
    | node key session packet issue version page keys |
    key := data at: ''key'' ifAbsent: [ nil ].
    (self validName: key) ifFalse: [ ^ self reject: ''invalid-name'' ].
    node := record at: #node.
    session := node sessions detect: [ :each | each key = key ] ifNone: [ nil ].
    session ifNil: [
        ((data at: ''create'' ifAbsent: [ false ]) == true and: [ (data includesKey: ''message'') not ])
            ifFalse: [ ^ self reject: ''missing'' ].
        session := node session: key ].
    data at: ''message'' ifPresent: [ :message |
        ((message isKindOf: Dictionary) and: [ message size = 2 and: [
          (message includesKey: ''text'') and: [ message includesKey: ''request'' ] ] ])
            ifFalse: [ ^ self reject: ''invalid-message'' ].
        packet := message copy at: ''binding'' put: (record at: #binding); yourself.
        issue := self sendMain: packet session: session record: record.
        issue ifNotNil: [ ^ self reject: issue ] ].
    version := (record at: #binding), ''/'', key, ''/'', session revision asString.
    keys := (node sessions collect: #key) reject: [ :name | name = ''main'' ].
    page := { ''ok'' -> true. ''key'' -> key. ''sessions'' -> (#(''main''), keys sorted).
        ''revision'' -> version. ''pending'' -> session isPending. ''stored'' -> session isStored } asDictionary.
    version = (data at: ''revision'' ifAbsent: [ nil ]) ifFalse: [ page at: ''turns'' put: session turns ].
    ^ page' classified: 'node sessions'.

RwRelay compile: 'process: data agent: agent instance: instance op: op peer: peer
    "Recheck ownership on each poll. An outstanding take must not survive an exit or upgrade."
    | current result |
    current := online at: agent ifAbsent: [ ^ self reject: ''register'' ].
    ((current at: #peer) = peer and: [ (current at: #instance) = instance ])
        ifFalse: [ ^ self reject: ''register'' ].
    op = ''sessions'' ifTrue: [ ^ self desktopPage: data record: current ].
    op = ''leave'' ifTrue: [
        (self busy: agent) ifTrue: [ ^ self reject: ''busy'' ].
        self detachNode: current.
        online removeKey: agent.
        ^ { ''ok'' -> true } asDictionary ].
    op = ''take'' ifTrue: [
        current at: #last put: Time millisecondClockValue.
        (current at: #ready) ifFalse: [ ^ nil ].
        ^ self takeFor: agent ].
    (#(''beat'' ''started'' ''done'' ''fail'') includes: op) ifFalse: [ ^ self reject: ''invalid-op'' ].
    result := self update: data agent: agent op: op.
    (result at: ''ok'') ifTrue: [ current at: #last put: Time millisecondClockValue ].
    ^ result' classified: 'node sessions'.

