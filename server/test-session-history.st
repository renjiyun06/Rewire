"Two offline passes with the same fresh test machine. Never use the production data directory."
[:machine :write |
    | check node main named append answer restored relay peer agent packet web desktop |
    check := [:ok :why | ok ifFalse: [ self error: why ]].
    check value: (Smalltalk imageDirectory basename = 'check' and: [ RwMcpServer status = 'Rewire MCP stopped' ])
        value: 'Only run with the isolated offline image'.
    answer := String new: 500001 withAll: $界.
    write ifTrue: [
        node := RwNode new initializeMachine: machine.
        main := node mainSession.
        check value: (main turns isEmpty and: [ node sessions size = 1 ]) value: 'Expected fresh test identifier'.
        named := node session: 'review'.
        append := [:session :key :reply | | call prior |
            prior := session turns.
            call := RwCall new initializeSession: session prompt: key.
            session remember: call request: key.
            check value: (session turns allButLast = prior) value: 'History changed on accept'.
            call complete: reply.
            check value: (session turns allButLast = prior) value: 'History changed on reply'.
            check value: session isStored value: 'Snapshot write failed' ].
        1 to: 45 do: [:i | append value: main value: 'q', i asString value: 'a', i asString ].
        append value: named value: 'first' value: 'original'.
        append value: named value: 'large' value: answer.
        append value: named value: 'last' value: 'after' ].
    peer := ZnNetworkingUtils ipAddressToString: RwMcpServer bindingAddress.
    agent := 'retentionTest'.
    packet := { 'op' -> 'hello'. 'machine' -> machine. 'instance' -> (UUID new asString copyWithout: $-).
        'version' -> '0.6.0'. 'protocol' -> 'object-v1'. 'agent' -> agent. 'ready' -> true } asDictionary.
    relay := RwRelay new.
    [
        check value: ((relay handle: packet from: peer) at: 'ok') value: 'Registration failed'.
        restored := relay nodeForAgent: agent.
        check value: (restored sessions size = 2) value: 'Session index lost'.
        main := restored mainSession.
        named := restored sessions detect: [:s | s key = 'review'].
        check value: (main turns size = 45 and: [named turns size = 3]) value: 'Lost turns'.
        main turns withIndexDo: [:item :i |
            check value: ((item at: 'question') = ('q', i asString) and: [
                (item at: 'answer') = ('a', i asString) ]) value: 'Wrong order or content' ].
        check value: ((main hasRequest: 'q1') and: [named hasRequest: 'first']) value: 'Lost request ids'.
        check value: ((named turns collect: [:t | t at: 'answer']) = { 'original'. answer. 'after' })
            value: 'Large reply or adjacent history lost'.
        web := relay mainForPeer: peer since: nil sending: nil.
        check value: ((web at: 'turns') = main turns) value: 'Incomplete web history'.
        packet at: 'op' put: 'sessions'; at: 'key' put: 'review'.
        desktop := relay handle: packet from: peer.
        check value: ((desktop at: 'turns') = named turns) value: 'Incomplete desktop history'.
        { 'PASS'. write ifTrue: ['write and restore'] ifFalse: ['cold reload'].
          main turns size. named turns size. (named turns second at: 'answer') size }
    ] ensure: [ relay stop ] ]
