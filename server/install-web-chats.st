"Hot-load desktop and phone Web chat changes into a service that already has accounts.
Keep the existing access object, logins, Web credentials and node registrations.
Run install-web-users.st on cold boot. No snapshot, service restart or agent update."
| root tonel access loader definitions changes old |
root := Smalltalk imageDirectory parent.
tonel := root / 'server' / 'tonel'.
access := RwMcpServer propertyAt: #webAccess ifAbsent: [ self error: 'Web accounts must be installed first' ].
Smalltalk compiler evaluate: (root / 'server' / 'install-shared-files.st') contents.
loader := MCPackageLoader new.
definitions := TonelParser parseString: (tonel / 'Rewire-Web' / 'RwWebChats.class.st') contents.
(Smalltalk globals includesKey: #RwWebChats) ifFalse: [ definitions first loadWithLoader: loader ].
changes := definitions allButFirst asOrderedCollection.
{ RwSession -> #(overviewExcept:).
  RwRelay -> #(register:agent:from: addProjectsTo: requestProject:owner:viewer:peer:
      validProjectPage:for: forwardProject:producer:).
  RwWebAccess -> #(pageFor: authorize:secure:peer:server: refreshInterfaceFrom: loadFrom:
      overview:key:server: initializeOverview account:key:peer:server: download:key:peer:server:).
  RwHomePage -> #(chatLayout chatScript chatStyles script) } do: [ :spec | | cls source |
    cls := spec key.
    source := (tonel / cls package name / (cls name asString, '.class.st')) contents.
    changes addAll: ((TonelParser parseString: source) select: [ :def |
        def isMethodDefinition and: [spec value includes: def selector] ]) ].
changes := changes reject: [ :def | | method |
    method := def actualClass compiledMethodAt: def selector ifAbsent: [nil].
    method notNil and: [ method sourceCode withUnixLineEndings = def source withUnixLineEndings ] ].
changes do: [ :def |
    (def actualClass compiler source: def source; compile) selector = def selector
        ifFalse: [ self error: 'Invalid Web chat method: ', def selector ] ].
old := OrderedCollection new.
[ changes do: [ :def | | behavior |
    behavior := def actualClass.
    old add: {behavior. def selector. behavior compiledMethodAt: def selector ifAbsent: [nil]}.
    behavior compile: def source classified: def category ].
  (Smalltalk globals at: #RwWebChats) installFrom: root.
  access initializeOverview.
  access refreshInterfaceFrom: root ]
    on: Error do: [ :error |
        old reverseDo: [ :item |
            item third
                ifNil: [ (item first includesSelector: item second)
                    ifTrue: [ item first removeSelector: item second ] ]
                ifNotNil: [ :method | item first compile: method sourceCode classified: method protocol name ] ].
        error pass ].
changes collect: #selector
