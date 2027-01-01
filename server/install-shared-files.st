"Load only the file service and related entry points. No login replacement,
node restart, or snapshot. Use on an existing Web accounts installation."
| root loader changes old |
root := Smalltalk imageDirectory parent / 'server' / 'tonel'.
loader := MCPackageLoader new.
changes := OrderedCollection new.
#(RwSharedFileEntity RwSharedFiles) do: [ :name | | defs |
    defs := TonelParser parseString: (root / 'Rewire-Web' / (name, '.class.st')) contents.
    (Smalltalk globals includesKey: name) ifFalse: [ defs first loadWithLoader: loader ].
    changes addAll: defs allButFirst ].
{ RwRelay -> #(answerChat:using: answerMixed:using:).
  RwInvocation -> #().
  RwWebAccess -> #(authorize:secure:peer:server:).
  RwHomePage -> #(chatScript chatStyles) } do: [ :entry | | cls defs |
    cls := entry key.
    defs := TonelParser parseString: (root / cls package name / (cls name asString, '.class.st')) contents.
    changes addAll: (defs select: [ :def | def isMethodDefinition and: [
        def category asString = 'shared files' or: [ entry value includes: def selector ] ] ]) ].
changes := changes reject: [ :def | | method |
    method := def actualClass compiledMethodAt: def selector ifAbsent: [nil].
    method notNil and: [ method sourceCode withUnixLineEndings = def source withUnixLineEndings ] ].
changes do: [ :def |
    (def actualClass compiler source: def source; compile) selector = def selector
        ifFalse: [ self error: 'Invalid shared files method: ', def selector ] ].
"Switch the authenticated route only once its dependencies are installed."
changes := changes asOrderedCollection.
changes detect: [ :def | def selector = #authorize:secure:peer:server: ]
    ifFound: [ :route | changes remove: route. changes add: route ].
old := OrderedCollection new.
[ changes do: [ :def | | behavior |
    behavior := def actualClass.
    old add: { behavior. def selector. behavior compiledMethodAt: def selector ifAbsent: [nil] }.
    behavior compile: def source classified: def category ] ]
    on: Error do: [ :err |
        old reverseDo: [ :item |
            item third
                ifNil: [ (item first includesSelector: item second) ifTrue: [ item first removeSelector: item second ] ]
                ifNotNil: [ :method | item first compile: method sourceCode classified: method protocol name ] ].
        err pass ].
changes collect: #selector
