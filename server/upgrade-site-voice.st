"Upgrade only known pieces of the optional Excalidraw and Logseq adapters.
Validate every edit before changing the image. Can be rerun after a cold boot."
| changes previous stage patch |
(RwRelay includesSelector: #validateIntegrationVoice:) ifFalse: [ self error: 'Install the shared voice policy first' ].
changes := OrderedCollection new.
previous := OrderedCollection new.
stage := [ :cls :selector :source | | old |
    old := cls compiledMethodAt: selector ifAbsent: [ nil ].
    (old isNil or: [ old sourceCode withUnixLineEndings ~= source ]) ifTrue: [
        (cls compiler source: source; compile) selector = selector
            ifFalse: [ self error: 'Invalid voice method ', selector ].
        changes add: { cls. selector. old. source } ] ].
patch := [ :className :selector :pairs |
    (Smalltalk globals at: className ifAbsent: [ nil ]) ifNotNil: [ :cls | | source |
        source := (cls >> selector) sourceCode withUnixLineEndings.
        pairs pairsDo: [ :before :after |
            (source includesSubstring: after) ifFalse: [
                (source allRangesOfSubstring: before) size = 1 ifFalse: [
                    self error: 'Review local voice validation in ', cls name, '>>', selector ].
                source := source copyReplaceAll: before with: after ] ].
        stage value: cls value: selector value: source ] ].

#(RwCanvasTurn RwLogseqTurn) do: [ :name |
    (Smalltalk globals at: name ifAbsent: [ nil ]) ifNotNil: [ :cls |
        stage value: cls value: #voiceReady value: 'voiceReady
    "Start the interactive turn clock only after recognition has finished."
    created := Time millisecondClockValue' ] ].
(Smalltalk globals at: #RwCanvasService ifAbsent: [ nil ]) ifNotNil: [ :cls |
    stage value: cls value: #watchVoice: value: 'watchVoice: job
    "Release partial uploads even if there is no further board traffic."
    [ | watching |
      watching := true.
      [ watching ] whileTrue: [
        (Delay forSeconds: 60) wait.
        watching := mutex critical: [
            job inProgress and: [ job status. job inProgress ] ] ] ]
        forkAt: Processor userBackgroundPriority named: ''Canvas voice expiry''' ].
patch value: #RwCanvasService value: #prepareVoice:on: value: #(
    'length between:9644 and:1920044' 'length between:4844 and: Rewire relay integrationVoiceMaxBytes'
    'job := RwCanvasVoice new prepare:packet.' 'job := RwCanvasVoice new prepare:packet. self watchVoice: job.').
patch value: #RwLogseqService value: #start:key: value: #(
    'length between:9644 and:1920044' 'length between:4844 and: Rewire relay integrationVoiceMaxBytes').
patch value: #RwCanvasVoice value: #prepare: value: #(
    'ByteArray new: (packet at:''voiceBytes'')' 'Rewire relay integrationVoiceUpload: (packet at:''voiceBytes'')').
patch value: #RwLogseqJob value: #prepare:session: value: #(
    'ByteArray new:(packet at:''voiceBytes'')' 'Rewire relay integrationVoiceUpload: (packet at:''voiceBytes'')').
patch value: #RwCanvasVoice value: #accept: value: #(
    'bytes replaceFrom:offset+1 to:offset+length with:chunk startingAt:1.'
    'bytes := Rewire relay appendIntegrationVoice: chunk to: bytes offset: offset.
    started := Time millisecondClockValue.'
    '[ ((bytes unsignedLongAt:25 bigEndian:false) = 16000 and:[
             (Rewire relay validateVoice: bytes) between:300 and:60000 ])
            ifFalse:[self error:''Audio out of range''] ]'
    '[ Rewire relay validateIntegrationVoice: bytes ]').
patch value: #RwCanvasVoice value: #status value: #(
    'ifTrue:[90000] ifFalse:[180000]' 'ifTrue:[300000] ifFalse:[Rewire relay integrationVoiceTimeoutMillis]').
patch value: #RwLogseqJob value: #graphActive value: #(
    'ifTrue:[90000] ifFalse:[180000]' 'ifTrue:[300000] ifFalse:[Rewire relay integrationVoiceTimeoutMillis]').
patch value: #RwCanvasVoice value: #recognizeUsing: value: #(
    '<= 180000' '<= Rewire relay integrationVoiceTimeoutMillis').
patch value: #RwCanvasVoice value: #publish:using: value: #(
    'between:1 and:6000' 'between:1 and:Rewire relay integrationVoiceTextLimit'
    'turn scene at:''voiceTranscript'' put:text trimBoth copy.'
    'started := Time millisecondClockValue.
    turn voiceReady.
    turn scene at:''voiceTranscript'' put:text trimBoth copy.').
patch value: #RwLogseqJob value: #expired value: #(
    '^ (Time millisecondsSince:started) > 840000'
    '^ self inProgress not and: [ (Time millisecondsSince:started) > 840000 ]').
patch value: #RwLogseqService value: #expire:key: value: #(
    '[ (Delay forSeconds: 845) wait.
      mutex critical: [
          (jobs at:key ifAbsent:[nil]) == job ifTrue:[
              job status.
              jobs removeKey:key ifAbsent:[] ] ]'
    '[ | watching |
      watching := true.
      [ watching ] whileTrue: [
        (Delay forSeconds: 60) wait.
        watching := mutex critical: [
            (jobs at:key ifAbsent:[nil]) == job and: [
                job inProgress ifTrue: [ job status ].
                job expired ifTrue: [ job status. jobs removeKey:key. false ] ifFalse: [ true ] ] ] ]').
[
    changes do: [ :entry | | cls selector old |
        cls := entry first.
        selector := entry second.
        old := entry third.
        (cls compiledMethodAt: selector ifAbsent: [ nil ]) == old
            ifFalse: [ self error: 'Concurrent change to voice method' ].
        cls compile: entry fourth classified: (old ifNil: [ 'voice' ] ifNotNil: [ old protocolName ]).
        previous add: entry ]
] on: Error do: [ :err |
    previous reverseDo: [ :entry |
        entry third ifNil: [ entry first removeSelector: entry second ]
            ifNotNil: [ :old | entry first compile: old sourceCode classified: old protocolName ] ].
    err pass ].
changes size
