"A site-local class may exist only in the saved image. Keep its transport,
worker pool and deployment settings intact. Never start the bridge here."
| bridge method source reset updated |
bridge := Smalltalk globals at: #WmSessionBridge ifAbsent: [ nil ].
(bridge isNil or: [ (bridge includesSelector: #execute:on:nonce:) not ]) ifTrue: [ 0 ] ifFalse: [
    method := bridge >> #execute:on:nonce:.
    (method sendsSelector: #beginNewContext) ifFalse: [ 0 ] ifTrue: [
        source := method sourceCode withUnixLineEndings.
        reset := '    s hasContext ifTrue: [
        issue := s beginNewContext.
        issue ifNotNil:[^self respond:#() status:429 nonce:nonce]].'.
        ((source allRangesOfSubstring: reset) size = 1 and: [
            source includesSubstring: 'task := self issue: job to:s.' ])
                ifFalse: [ self error: 'Review local World Monitor dispatch before upgrading' ].
        updated := (source copyReplaceAll: reset with:
            '    "Reuse the selected Rewire session across jobs (2027-01-01)."')
                copyReplaceAll: '| task answer started timeout issue |' with: '| task answer started timeout |'.
        ((bridge compiler source: updated; compile) sendsSelector: #beginNewContext)
            ifTrue: [ self error: 'Unexpected second context reset in World Monitor' ].
        bridge compile: updated classified: method protocolName.
        1 ] ]
