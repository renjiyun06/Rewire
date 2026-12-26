"Install desktop activity, current-call cancellation and host status, without changing registrations,
saving the image, restarting the relay, or updating the embedded download."
| path wanted methods |
path := Smalltalk imageDirectory parent / 'server' / 'tonel' / 'Rewire-Relay' / 'RwRelay.class.st'.
wanted := #(validHostFrame: hostRequested: requestHost:viewer: waitForHost: forwardHost:producer:
    validActivityFrame: activityJobFor: activityJobFor:viewer: activity:matches:target: validActivityRead:viewer:
    requestActivity:viewer: waitForActivity:request: forwardActivity:producer:
    cancelCurrent:for: desktopCancel:record: update:agent:op:
    process:agent:instance:op:peer: handle:from: workerDirective: takeFor: browse:record: register:agent:from:).
methods := (TonelParser parseString: path contents) select: [ :d |
    d isMethodDefinition and: [ d className = 'RwRelay' and: [ wanted includes: d selector ] ] ].
(methods collect: #selector) asSet = wanted asSet ifFalse: [ self error: 'Incomplete RwRelay activity extension' ].
methods do: [ :d |
    (RwRelay compiler source: d source; compile) selector = d selector
        ifFalse: [ self error: 'Invalid RwRelay activity method' ] ].
wanted do: [ :selector | | d |
    d := methods detect: [ :each | each selector = selector ].
    ((RwRelay includesSelector: selector) and: [
        (RwRelay >> selector) sourceCode withUnixLineEndings = d source withUnixLineEndings ])
        ifFalse: [ RwRelay compile: d source classified: d category ] ].
true
