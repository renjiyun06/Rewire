"Upgrade the chat UI, host status and activity forwarding in a relay with remote activity,
desktop cancellation and web session creation already installed. No restart or snapshot."
| root load selected previous |
root := Smalltalk imageDirectory parent / 'server' / 'tonel'.
(#(validHostFrame: validActivityFrame: desktopCancel:record: createWebSession:owner: addCreateBindingsTo:includeAgentVersions:)
    allSatisfy: [ :selector | RwRelay includesSelector: selector ])
    ifFalse: [ self error: 'Install desktop activity and remote creation first' ].
selected := OrderedCollection new.
load := [ :behavior :selectors | | cls path methods |
    cls := behavior instanceSide.
    path := root / cls package name / (cls name asString, '.class.st').
    methods := (TonelParser parseString: path contents) select: [ :each |
        each isMethodDefinition and: [ each actualClass == behavior and: [ selectors includes: each selector ] ] ].
    selectors do: [ :selector | | def old |
        def := methods detect: [ :each | each selector = selector ].
        old := behavior compiledMethodAt: selector ifAbsent: [ nil ].
        (old isNil or: [ old sourceCode withUnixLineEndings ~= def source withUnixLineEndings ]) ifTrue: [
            (behavior compiler source: def source; compile) selector = selector
                ifFalse: [ self error: 'Invalid method: ', selector ].
            selected add: def ] ] ].
load value: RwRelay value: #(writableWebPeer: cancelCurrent:for: markCancellable:
    activityJobFor: activity:matches:target: webActivity:from:session:
    webHost:from:session: hostRequested: forwardHost:producer: addCreateBindingsTo:includeAgentVersions:
    workerDirective: forwardActivity:producer: activityJobFor:viewer: validActivityRead:viewer:
    desktopCancel:record: withExecution: chatControlsFor:select:since:sending:).
load value: RwHomePage class value: #(chatStyles chatLayout chatScript).
previous := OrderedCollection new.
[ selected do: [ :def | | behavior |
    behavior := def actualClass.
    previous add: { behavior. def selector. behavior compiledMethodAt: def selector ifAbsent: [ nil ] }.
    behavior compile: def source classified: def category ] ]
    on: Error do: [ :error |
        previous reverseDo: [ :entry |
            entry third
                ifNil: [ (entry first includesSelector: entry second) ifTrue: [ entry first removeSelector: entry second ] ]
                ifNotNil: [ :old | entry first compile: old sourceCode classified: old protocol name ] ].
        error pass ].
selected collect: #selector
