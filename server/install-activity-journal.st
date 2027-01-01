"Add the durable session journal to a running relay. No restart or snapshot."
| root load selected previous |
root := Smalltalk imageDirectory parent / 'server' / 'tonel'.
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
load value: RwRelay class value: #(journalEnabled journalPacket: journalQuery: journalRead:data:
    journalSession:call:kind:text:status:details:stream: journalRequest: journalLease:packet:record:
    journalTransition: journalFinished: journalContext: journalRowboat:input:request:).
load value: RwRelay value: #(permitsJournal:peer: journal:agent:instance:peer:
    handle:from: chatControlsFor:select:since:sending: queue:onNode: register:agent:from: takeFor:).
load value: RwSession value: #(activityAfter: activityBefore: activityForCall:after: activityForCall:before:
    activityRelatedTo:before: activityIssuesBefore: resetExecutionContext).
load value: RwCall value: #(finish:answer:error: transition:).
Smalltalk globals at: #RwRowboatSession ifPresent: [ :rowboat |
    (rowboat class includesSelector: #process:) ifTrue: [
        load value: rowboat class value: #(process:) ] ].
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
