"Load the session archive, shared pinning and their controls. Keep existing objects,
threads, agent registrations and live-only methods. No snapshot or restart."
| root additions changes previous load |
root := Smalltalk imageDirectory parent / 'server' / 'tonel'.
changes := OrderedCollection new.
previous := OrderedCollection new.
load := [ :behavior :selectors | | cls path methods |
    cls := behavior instanceSide.
    path := root / cls package name / (cls name asString, '.class.st').
    methods := (TonelParser parseString: path contents) select: [ :def |
        def isMethodDefinition and: [ def actualClass == behavior ] ].
    selectors do: [ :selector | | def old |
        def := methods detect: [ :each | each selector = selector ].
        old := behavior compiledMethodAt: selector ifAbsent: [ nil ].
        (old isNil or: [ old sourceCode withUnixLineEndings ~= def source withUnixLineEndings ])
            ifTrue: [ changes add: def ] ] ].
load value: RwSession value: #(isArchived archivedAt archiveBinding archiveVersion setArchivedUnderLock:
    pinOrder pinBinding setPinnedUnderLock:
    contextBinding: contextIssueFor: dispatch:question:from: executionSettings:ifVersion: remember:request:).
load value: RwRelay value: #(queue:onNode: sendMain:session:record: submitMixed:session:record:
    retrySpeech:record: voiceBlock:record: webMedia:from:session: desktopPage:record:
    webSessionsFor:select:since:sending:source: webGroupsFor: webArchive:session:
    addWebPinsTo:writable: webPin:session: desktopPin: register:agent:from: withExecution:viewer:
    desktopArchive: process:agent:instance:op:peer:
    chatControlsFor:select:since:sending:).
load value: RwHomePage class value: #(chatLayout chatScript chatStyles script).
additions := #(archivedAt archiveVersion pinOrder pinVersion) reject: [ :key | RwSession slotNames includes: key ].
additions ifNotEmpty: [
    RwSession classInstaller update: RwSession to: [ :builder |
        builder slots: RwSession localSlots, (additions collect: [ :key | InstanceVariableSlot named: key ]) ] ].
changes do: [ :def |
    (def actualClass compiler source: def source; compile) selector = def selector
        ifFalse: [ self error: 'Invalid archive method: ', def selector ] ].
Rewire relay sessionCritical: [
    [ changes do: [ :def | | behavior |
        behavior := def actualClass.
        previous add: { behavior. def selector. behavior compiledMethodAt: def selector ifAbsent: [ nil ] }.
        behavior compile: def source classified: def category ] ]
    on: Error do: [ :err |
        previous reverseDo: [ :entry |
            entry third
                ifNil: [ (entry first includesSelector: entry second) ifTrue: [ entry first removeSelector: entry second ] ]
                ifNotNil: [ :old | entry first compile: old sourceCode classified: old protocol name ] ].
        err pass ] ].
changes collect: #selector
