"Install the retention policy in place. Do not load, rewrite or reset any session."
| current source |
current := RwNodeSession >> #trimHistory.
source := 'trimHistory
    "Earlier images call this hook both when accepting a turn and when completing it.
    Keep every turn. Display limits must never mutate the history of a session."
    ^ self'.
current sourceCode withUnixLineEndings = source
    ifTrue: [ #unchanged ]
    ifFalse: [
        current sourceCode withUnixLineEndings = 'trimHistory
    | size |
    size := turns sum: [ :entry | (entry at: ''question'') size + (entry at: ''answer'') size ].
    [ turns size > 1 and: [ turns size > 40 or: [ size > 500000 ] ] ] whileTrue: [
        | first | first := turns removeFirst.
        size := size - (first at: ''question'') size - (first at: ''answer'') size ]'
            ifFalse: [ self error: 'Unexpected RwNodeSession history policy' ].
        RwNodeSession compile: source classified: current protocol name.
        #installed ]
