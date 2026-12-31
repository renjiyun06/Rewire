Class {
    #name : 'RwRowboatInvocation',
    #superclass : 'RwInvocation',
    #instVars : [
        'allowedIds'
    ],
    #category : 'Rewire-Codex',
    #package : 'Rewire-Codex'
}

{ #category : 'rowboat' }
RwRowboatInvocation >> allowMentionsFrom: input [
    "Freeze this turn's roster separately from the JSON shown to the worker.
    The connector will check membership again before posting (2026-12-31)."
    allowedIds := Set new.
    (input includesKey: 'coordination') ifTrue: [ ^ self ].
    (input at: 'kind' ifAbsent: [ nil ]) = 'shared' ifFalse: [ ^ self ].
    (input at: 'teammates' ifAbsent: [ #() ]) do: [ :member | | id |
        id := member at: 'id' ifAbsent: [ nil ].
        (id isString and: [ id notEmpty and: [ id ~= (input at: 'agentId') ] ])
            ifTrue: [ allowedIds add: id copy ] ]
]

{ #category : 'rowboat' }
RwRowboatInvocation >> checkedPlan: reply [
    "The classifier can reorder the invited participants but cannot invite
    anybody, change the task, or schedule an unbounded conversation (2026-12-31)."
    | mode order rounds count |
    (reply isDictionary and: [ reply size = 3 ]) ifFalse: [ self error: '请交回含 mode、order 和 rounds 的字典。' ].
    mode := reply at: 'mode' ifAbsent: [ nil ].
    order := reply at: 'order' ifAbsent: [ nil ].
    rounds := reply at: 'rounds' ifAbsent: [ nil ].
    count := ((STONJSON fromString: self message arguments first) at: 'participants') size.
    (order isArray and: [ order size = count and: [ order asSet size = count and: [
        order allSatisfy: [ :n | n isInteger and: [ n between: 1 and: count ] ] ] ] ])
        ifFalse: [ self error: 'order 要按发言顺序列出全部参与者的序号，每个序号一次，从 1 开始。' ].
    (rounds isInteger and: [ (mode = 'independent' and: [ rounds = 1 ]) or: [
        (mode = 'discussion' and: [ rounds between: 1 and: 4 ]) or: [
            mode = 'review' and: [ rounds = 2 ] ] ] ])
        ifFalse: [ self error: 'independent 用 1 轮，discussion 用 1 至 4 轮，review 用 2 轮。' ].
    ^ { 'mode' -> mode asString copy. 'order' -> order copy. 'rounds' -> rounds } asDictionary
]

{ #category : 'rowboat' }
RwRowboatInvocation >> return: reply [
    "Reject an incomplete hand-off before the relay consumes the turn.
    Ordinary Rewire invocations keep their existing return types (2026-12-31)."
    | text ids |
    self message selector = #planInRowboat: ifTrue: [ ^ super return: (self checkedPlan: reply) ].
    (reply isDictionary and: [ reply size = 2 and: [
        (reply includesKey: 'text') and: [ reply includesKey: 'mentionIds' ] ] ])
        ifFalse: [ self error: '请用字典返回 text 和 mentionIds。无人接话时也要填空数组 #()。' ].
    text := reply at: 'text'.
    ids := reply at: 'mentionIds'.
    (text isString and: [ text size <= 200000 and: [ text trimBoth notEmpty ] ])
        ifFalse: [ self error: 'text 必须是非空字符串，最多 200000 个字符。' ].
    (ids isArray and: [ ids allSatisfy: [ :id | id isString and: [ allowedIds includes: id ] ] ])
        ifFalse: [ self error: 'mentionIds 必须是本轮 teammates 中的成员 id 数组。私聊和收尾请填 #()。' ].
    ^ super return: { 'text' -> text asString copy.
        'mentionIds' -> (ids asOrderedCollection removeDuplicates asArray collect: [ :id | id asString copy ]) } asDictionary
]
