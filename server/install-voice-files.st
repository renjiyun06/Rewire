"Server only. Install the readers and writer together. Does not migrate history,
touch clients, restart a listener or save the image."
| root changes old |
root := Smalltalk imageDirectory parent / 'server' / 'tonel'.
changes := OrderedCollection new.
old := OrderedCollection new.
{ RwSession class -> #(voiceFile: verifyVoice:against: writeVoice:as: readMedia:offset:count: mediaContents:).
  RwSession -> #(mediaBlob: mediaBytes: attachmentFor:at: storeVoicesIn: migrateVoiceFiles).
  RwRelay -> #(mediaReply:offset:desktop: media: webMediaSlice:session: transcribe:while: runMixed:row:)
} do: [ :entry | | cls defs |
    cls := entry key instanceSide.
    defs := TonelParser parseString: (root / cls package name / (cls name asString, '.class.st')) contents.
    entry value do: [ :selector | | def method |
        def := defs detect: [ :d | d isMethodDefinition and: [
            d actualClass == entry key and: [ d selector = selector ] ] ].
        method := entry key compiledMethodAt: selector ifAbsent: [ nil ].
        (method isNil or: [ method sourceCode withUnixLineEndings ~= def source withUnixLineEndings ])
            ifTrue: [
                (entry key compiler source: def source; compile) selector = selector
                    ifFalse: [ self error: 'Invalid voice file method: ', selector ].
                changes add: def ] ] ].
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
changes collect: #selector
