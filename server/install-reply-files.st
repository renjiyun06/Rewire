"Run after install-session-archive.st. No class reshaping, snapshot, or restart.
The two shared media readers are installed together with their voice storage dependencies."
| root changes old |
root := Smalltalk imageDirectory parent / 'server' / 'tonel'.
changes := OrderedCollection new.
old := OrderedCollection new.
{ RwInvocation -> #().
  RwSession -> #().
  RwRelay -> #(answerChat:using: answerMixed:using: register:agent:from: process:agent:instance:op:peer:
    update:agent:op: workerDirective: resolve:with:error:).
  RwHomePage -> #(chatLayout chatScript chatStyles) } do: [ :entry | | cls defs |
    cls := entry key.
    defs := TonelParser parseString: (root / cls package name / (cls name asString, '.class.st')) contents.
    defs do: [ :def |
        (def isMethodDefinition and: [ def category asString = 'reply files' or: [
            entry value includes: def selector ] ]) ifTrue: [ | method |
            method := def actualClass compiledMethodAt: def selector ifAbsent: [ nil ].
            (method isNil or: [ method sourceCode withUnixLineEndings ~= def source withUnixLineEndings ])
                ifTrue: [ changes add: def ] ] ] ].
changes do: [ :def |
    (def actualClass compiler source: def source; compile) selector = def selector
        ifFalse: [ self error: 'Invalid reply file method: ', def selector ] ].
Rewire relay sessionCritical: [
    [ changes do: [ :def | | behavior |
        behavior := def actualClass.
        old add: { behavior. def selector. behavior compiledMethodAt: def selector ifAbsent: [ nil ] }.
        behavior compile: def source classified: def category ] ]
    on: Error do: [ :err |
        old reverseDo: [ :entry |
            entry third
                ifNil: [ (entry first includesSelector: entry second) ifTrue: [ entry first removeSelector: entry second ] ]
                ifNotNil: [ :method | entry first compile: method sourceCode classified: method protocol name ] ].
        err pass ] ].
(changes collect: #selector), (Smalltalk compiler evaluate: (root parent / 'install-voice-files.st') contents)
