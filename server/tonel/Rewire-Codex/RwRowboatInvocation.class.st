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
    (input at: 'kind' ifAbsent: [ nil ]) = 'shared' ifFalse: [ ^ self ].
    (input at: 'teammates' ifAbsent: [ #() ]) do: [ :member | | id |
        id := member at: 'id' ifAbsent: [ nil ].
        (id isString and: [ id notEmpty and: [ id ~= (input at: 'agentId') ] ])
            ifTrue: [ allowedIds add: id copy ] ]
]

{ #category : 'rowboat' }
RwRowboatInvocation >> return: reply [
    "Reject an incomplete hand-off before the relay consumes the turn.
    Ordinary Rewire invocations keep their existing return types (2026-12-31)."
    | text ids |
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
