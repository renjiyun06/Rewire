"Install executor selection on the current relay. No migrations, snapshot or process restart.
Load after the remote activity, remote creation and web activity scripts."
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
load value: RwSession value: #(executorKind resetExecutionContext contextBinding: beginNewContext
    bindThread: executionSettings:ifVersion:).
load value: RwRelay value: #(validOpenCodeModelId: validOpenCodeCatalog: validPiModelId: validPiCatalog: validSettings: permitsSettings:on:
    storeExecution:for:on: withExecution:viewer: withExecution: browse:record:
    desktopAppearance:record: desktopControl:record: desktopContext:record:
    configure:record: chatControlsFor:select:since:sending: takeFor: register:agent:from:).
load value: RwHomePage class value: #(chatStyles chatLayout chatScript).
previous := OrderedCollection new.
Rewire relay sessionCritical: [
[ selected do: [ :def | | behavior |
    behavior := def actualClass.
    previous add: { behavior. def selector. behavior compiledMethodAt: def selector ifAbsent: [ nil ] }.
    behavior compile: def source classified: def category ] ]
    on: Error do: [ :error |
        previous reverseDo: [ :entry |
            entry third
                ifNil: [ (entry first includesSelector: entry second) ifTrue: [ entry first removeSelector: entry second ] ]
                ifNotNil: [ :old | entry first compile: old sourceCode classified: old protocol name ] ].
        error pass ] ].
selected collect: #selector
