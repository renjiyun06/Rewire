Class {
	#name : 'RwWebAccess',
	#superclass : 'Object',
	#instVars : [
		'owner',
		'users',
		'sessions',
		'attempts',
		'lock',
		'vmSession',
		'loginPage',
		'accountScript'
	],
	#category : 'Rewire-Web',
	#package : 'Rewire-Web'
}

{ #category : 'initialization' }
RwWebAccess >> initialize [
    super initialize.
    lock := Mutex new.
    sessions := Dictionary new.
    attempts := OrderedCollection new.
    vmSession := Smalltalk session
]

{ #category : 'initialization' }
RwWebAccess >> loadFrom: root [
    "Build completely before publication. The owner is a single account reference,
    independent of machines, agent registrations, and executor threads."
    | data accounts primary |
    data := STONJSON fromString: (root / 'workbench' / 'web' / 'users.json') contents.
    accounts := Dictionary new.
    (data at: 'users') keysAndValuesDo: [ :name :hash |
        accounts at: name put: (RwWebUser new initializeName: name hash: hash) ].
    primary := accounts at: (data at: 'owner').
    self refreshInterfaceFrom: root.
    RwWebSodium uniqueInstance initializeLibrary < 0 ifTrue: [ self error: 'Web authentication unavailable' ].
    users := accounts.
    owner := primary
]

{ #category : 'rendering' }
RwWebAccess >> refreshInterfaceFrom: root [
    "Reload only the presentation. Leave active accounts and login cookies alone."
    | script login |
    script := (root / 'server' / 'web-account.js') contents.
    login := self loginPageFrom: root.
    accountScript := script.
    loginPage := login
]

{ #category : 'rendering' }
RwWebAccess >> loginPageFrom: root [
    "Share the workspace tokens and base controls without sending workspace markup."
    | page wordmark |
    page := (root / 'server' / 'web-login.html') contents.
    wordmark := (root / 'design' / 'generated' / 'rewire.svg') contents
        copyReplaceAll: '<svg ' with: '<svg class="wordmark" aria-hidden="true" '.
    ^ (page copyReplaceAll: '@STYLES@' with: RwHomePage styles)
        copyReplaceAll: '@WORDMARK@' with: wordmark
]

{ #category : 'sessions' }
RwWebAccess >> expireAt: now [
    "Never restore a browser login from a snapshot. Only store digests of cookies."
    vmSession == Smalltalk session ifFalse: [
        sessions removeAll.
        attempts removeAll.
        vmSession := Smalltalk session ].
    sessions keysAndValuesRemove: [ :key :entry | entry second <= now ].
    [ attempts notEmpty and: [ attempts first first <= (now - 60) ] ]
        whileTrue: [ attempts removeFirst ]
]

{ #category : 'sessions' }
RwWebAccess >> keyFor: request [
    | raw prefix token |
    raw := request headers at: 'Cookie' ifAbsent: [ ^ nil ].
    raw isString ifFalse: [ ^ nil ].
    prefix := '__Host-Rewire='.
    (raw findTokens: ';') do: [ :item | | field |
        field := item trimBoth.
        (field beginsWith: prefix) ifTrue: [
            token ifNotNil: [ ^ nil ].
            token := field allButFirst: prefix size ] ].
    (token isNil or: [ token size ~= 64 ]) ifTrue: [ ^ nil ].
    ^ (SHA256 hashMessage: token utf8Encoded) hex
]

{ #category : 'sessions' }
RwWebAccess >> userFor: key [
    key ifNil: [ ^ nil ].
    ^ lock critical: [
        self expireAt: DateAndTime now asUnixTime.
        (sessions at: key ifAbsent: [ ^ nil ]) first ]
]

{ #category : 'sessions' }
RwWebAccess >> replaceKey: oldKey with: user server: server [
    | token cookie response |
    token := user ifNil: [ '' ] ifNotNil: [ RwWebSodium uniqueInstance token ].
    lock critical: [ | now |
        now := DateAndTime now asUnixTime.
        self expireAt: now.
        sessions removeKey: oldKey ifAbsent: [].
        user ifNotNil: [
            sessions size >= 512 ifTrue: [ ^ server reply: nil status: 503 ].
            sessions at: (SHA256 hashMessage: token utf8Encoded) hex put: { user. now + 43200 } ] ].
    cookie := '__Host-Rewire=', token, '; Path=/; Secure; HttpOnly; SameSite=Strict; Max-Age=',
        (user ifNil: [ '0' ] ifNotNil: [ '43200' ]).
    response := server reply: nil status: 204.
    response headers at: 'Set-Cookie' put: cookie.
    ^ response
]

{ #category : 'authentication' }
RwWebAccess >> startAttemptFor: name from: peer [
    "Bound work before calling Argon2. Never hold the relay lock during login."
    ^ lock critical: [ | now attempt |
        now := DateAndTime now asUnixTime.
        self expireAt: now.
        (attempts size >= 40 or: [
            (attempts count: [ :a | a second = peer or: [ a third = name ] ]) >= 8 ])
            ifTrue: [ ^ nil ].
        attempt := { now. peer. name }.
        attempts add: attempt.
        attempt ]
]

{ #category : 'authentication' }
RwWebAccess >> account: request key: key peer: peer server: server [
    | headers data name password account attempt valid response |
    headers := request headers.
    ((headers at: 'Origin' ifAbsent: [ nil ]) = ('https://', server class browserAuthority) and: [
        (headers at: 'X-Rewire' ifAbsent: [ nil ]) = 'web-account' and: [
        (headers at: 'Sec-Fetch-Site' ifAbsent: [ 'same-origin' ]) = 'same-origin' and: [
        request hasEntity and: [ request contentType notNil and: [
        (request contentType matches: ZnMimeType applicationJson) and: [ request contents size <= 16384 ] ] ] ] ] ])
        ifFalse: [ ^ server reply: nil status: 403 ].
    data := [ STONJSON fromString: request contents ] on: Error do: [ :err | nil ].
    data isDictionary ifFalse: [ ^ server reply: nil status: 400 ].
    (data at: 'op' ifAbsent: [nil]) = 'project-download' ifTrue: [
        ^ self download: data key: key peer: peer server: server ].
    request contents size > 2048 ifTrue: [ ^ server reply: nil status: 403 ].
    (data at: 'op' ifAbsent: [nil]) = 'logout' ifTrue: [
        ^ self replaceKey: key with: nil server: server ].
    "The Windows panel has a private HTTPS cookie. Resolve its role on the
    server. Neither the node registration nor a client-supplied name counts."
    (data at: 'op' ifAbsent: [nil]) = 'overview' ifTrue: [
        ^ self overview: data key: key server: server ].
    (data at: 'op' ifAbsent: [nil]) = 'identity' ifTrue: [
        account := self userFor: key.
        account ifNil: [ ^ server reply: nil status: 401 ].
        ^ server reply: (Dictionary new
            at: 'name' put: account name;
            at: 'owner' put: account == owner;
            yourself) status: 200 ].
    name := data at: 'name' ifAbsent: [nil].
    password := data at: 'password' ifAbsent: [nil].
    ((data at: 'op' ifAbsent: [nil]) = 'login' and: [
        name isString and: [ (name size between: 1 and: 48) and: [
        password isString and: [ password utf8Encoded size between: 1 and: 512 ] ] ] ])
        ifFalse: [ ^ server reply: nil status: 400 ].
    attempt := self startAttemptFor: name from: peer.
    attempt ifNil: [
        response := server reply: nil status: 429.
        response headers at: 'Retry-After' put: '60'.
        ^ response ].
    account := users at: name ifAbsent: [ nil ].
    "Do the same verification on unknown names. Never log the request or return the record."
    valid := (account ifNil: [ owner ]) accepts: password.
    (valid and: [ account notNil ]) ifFalse: [ ^ server reply: nil status: 401 ].
    lock critical: [ attempts remove: attempt ifAbsent: [] ].
    ^ self replaceKey: key with: account server: server
]

{ #category : 'rendering' }
RwWebAccess >> pageFor: user [
    | page identity response chats |
    "Account names are restricted to letters, digits, dot, underscore and dash."
    identity := user ifNil: [ '' ] ifNotNil: [ user name ].
    page := user == owner ifTrue: [ RwHomePage html ] ifFalse: [ loginPage ].
    chats := user ifNil: [ '' ] ifNotNil: [
        (self class propertyAt: #chats ifAbsent: [nil]) ifNil: [ '' ] ifNotNil: [ :store | store assets ] ].
    page := page copyReplaceAll: '<body>' with: ('<body data-web-user="', identity, '">', chats).
    page := page copyReplaceAll: '</body>' with: ('<script>', accountScript, '</script></body>').
    response := ZnResponse ok: (ZnEntity html: page).
    response headers at: 'Cache-Control' put: 'no-store';
        at: 'Vary' put: 'Cookie';
        at: 'X-Content-Type-Options' put: 'nosniff';
        at: 'Referrer-Policy' put: 'no-referrer';
        at: 'Content-Security-Policy' put: 'default-src ''none''; connect-src ''self''; worker-src ''self''; manifest-src ''self''; style-src ''unsafe-inline''; script-src ''unsafe-inline''; img-src ''self'' data:; media-src blob:; base-uri ''none''; frame-ancestors ''none''; form-action ''none'''.
    ^ response
]

{ #category : 'routing' }
RwWebAccess >> authorize: request secure: secure peer: peer server: server [
    "Called after the peer, Host and Origin checks. A nil return lets an owner
    continue to the normal session handler, with all existing device checks."
    | page key user result |
    page := request uri pathPrintString = '/'.
    secure ifFalse: [
        (page and: [ request method = #GET ]) ifFalse: [ ^ server reply: nil status: 403 ].
        result := ZnResponse redirect: 'https://', server class browserAuthority, '/'.
        result headers at: 'Cache-Control' put: 'no-store'.
        ^ result ].
    key := self keyFor: request.
    page ifTrue: [
        (self sharedRequest: request key: key peer: peer server: server)
            ifNotNil: [ :response | ^ response ].
        (request method = #POST and: [
            (request headers at: 'X-Rewire' ifAbsent: [nil]) = 'web-chats' ]) ifTrue: [
            ^ (self class propertyAt: #chats ifAbsent: [ ^ server reply: nil status: 503 ])
                handle: request user: (self userFor: key) accounts: users peer: peer server: server ].
        request method = #POST ifTrue: [ ^ self account: request key: key peer: peer server: server ].
        request method = #GET ifFalse: [ ^ server reply: nil status: 405 ].
        ^ self pageFor: (self userFor: key) ].
    user := self userFor: key.
    user == owner ifTrue: [ ^ nil ].
    result := server reply: nil status: (user ifNil: [401] ifNotNil: [403]).
    result headers at: 'X-Rewire-Login' put: 'required'.
    ^ result
]

{ #category : 'sessions' }
RwWebAccess >> initializeOverview [
    "Only seed on first install. Keep pending results across logins, hot
    installs and client restarts. A call in flight is not a past result."
    Rewire relay sessionCritical: [
        (self class propertyAt: #sessionReads ifAbsent: [ self class propertyAt: #sessionReads put: Dictionary new ])
            at: owner name ifAbsentPut: [ | index |
                index := Dictionary new.
                Rewire relay directoryEntries do: [ :entry |
                    (entry at: #node) sessions do: [ :session | | seen |
                        seen := Set new.
                        (session overviewExcept: seen) do: [ :item | seen add: (item at: 'id') ].
                        index at: session id asString put: { session revision. seen. #() } ] ].
                index ] ]
]

{ #category : 'projects' }
RwWebAccess >> download: data key: key peer: peer server: server [
    "Only a signed-in owner on a permitted device can fetch original bytes.
    Recheck the cookie after the wait. No attachment or chat is created."
    | user target wait result relay |
    user := self userFor: key.
    user ifNil: [ ^ server reply: nil status: 401 ].
    user == owner ifFalse: [ ^ server reply: nil status: 403 ].
    target := data removeKey: 'owner' ifAbsent: [ ^ server reply: nil status: 400 ].
    relay := Rewire relay.
    wait := relay sessionCritical: [
        (relay writableWebPeer: peer) ifFalse: [ ^ server reply: nil status: 403 ].
        relay requestProject: data owner: target viewer: nil peer: peer ].
    result := relay waitForProject: wait.
    (self userFor: key) == user ifFalse: [ ^ server reply: nil status: 401 ].
    ^ server reply: result status: ((result at: 'ok') ifTrue: [200] ifFalse: [409])
]

{ #category : 'sessions' }
RwWebAccess >> overview: data key: key server: server [
    "Use the same authenticated, same-origin account route on desktop and
    phone. Never grant this capability to a participant of a direct chat."
    | user seen checks result confirmed |
    user := self userFor: key.
    (user isNil or: [ user name ~= (data at: 'account' ifAbsent: [nil]) ])
        ifTrue: [ ^ server reply: nil status: 401 ].
    user == owner ifFalse: [ ^ server reply: nil status: 403 ].
    seen := data at: 'seen' ifAbsent: [#()].
    checks := data at: 'check' ifAbsent: [#()].
    ((seen isArray and: [ seen size <= 24 and: [ seen allSatisfy: #isString ] ]) and: [
        checks isArray and: [ checks size <= 8 and: [ checks allSatisfy: [ :pair |
            pair isArray and: [ pair size = 2 and: [ pair allSatisfy: #isString ] ] ] ] ] ])
        ifFalse: [ ^ server reply: nil status: 400 ].
    result := Dictionary new.
    confirmed := OrderedCollection new.
    Rewire relay sessionCritical: [ | index |
        index := (self class propertyAt: #sessionReads) at: user name.
        Rewire relay directoryEntries do: [ :entry |
            (entry at: #node) sessions do: [ :session | | id memo |
                id := session id asString.
                checks do: [ :pair |
                    (pair first = id and: [session hasRequest: pair second])
                        ifTrue: [ confirmed add: pair second ] ].
                "Each memo holds the revision, acknowledged ids, and outstanding
                result metadata. No message bodies or files leave the transcript."
                memo := index at: id ifAbsentPut: [ { nil. Set new. #() } ].
                memo first = session revision ifFalse: [
                    memo at: 3 put: (session overviewExcept: memo second).
                    memo at: 1 put: session revision ].
                (memo third notEmpty and: [seen notEmpty]) ifTrue: [
                    memo at: 3 put: (memo third reject: [ :item | | uid |
                        uid := item at: 'id'.
                        (seen includes: uid) ifTrue: [ memo second add: uid. true ] ifFalse: [false] ]) ].
                (session isArchived not and: [memo third notEmpty]) ifTrue: [
                    result at: id put: memo third ] ] ] ].
    (data at: 'ackOnly' ifAbsent: [false]) == true ifTrue: [ ^ server reply: nil status: 204 ].
    ^ server reply: { 'unread' -> result. 'confirmed' -> confirmed asArray } asDictionary status: 200
]

{ #category : 'shared files' }
RwWebAccess >> sharedRequest: request key: key peer: peer server: server [
    "Called on the authenticated TLS bridge after Host, peer and Origin checks.
    The worker POST is cookie-free and can only consume a file-specific grant."
    | headers mode user file data |
    headers := request headers.
    mode := headers at: 'X-Rewire' ifAbsent: [ nil ].
    file := request uri queryAt: 'shared-file' ifAbsent: [ nil ].
    (mode = 'shared-pickup-v1') ifTrue: [
        (request method = #POST and: [ (headers includesKey: 'Origin') not and: [
            request hasEntity and: [ request contentType notNil and: [
            (request contentType matches: ZnMimeType applicationJson) and: [ request contents size <= 1024 ] ] ] ] ])
                ifFalse: [ ^ server reply: nil status: 403 ].
        data := [ STONJSON fromString: request contents ] on: Error do: [ :e | nil ].
        (data isDictionary and: [ Rewire relay consumeSharedTicket: data from: peer ])
            ifFalse: [ ^ server reply: nil status: 403 ].
        ^ RwSharedFiles current download: (data at: 'id') server: server ].
    (mode = 'shared-files-v1' or: [ file notNil ]) ifFalse: [ ^ nil ].
    user := self userFor: key.
    user ifNil: [ ^ server reply: nil status: 401 ].
    (user == owner and: [ (headers at: 'Sec-Fetch-Site' ifAbsent: [ 'same-origin' ]) = 'same-origin' ])
        ifFalse: [ ^ server reply: nil status: 403 ].
    (Rewire relay webChatScope = 'lan' or: [ Rewire relay allowsExecutionFrom: peer ])
        ifFalse: [ ^ server reply: nil status: 403 ].
    file ifNotNil: [
        request method = #GET ifFalse: [ ^ server reply: nil status: 405 ].
        ^ RwSharedFiles current download: file server: server ].
    (request method = #POST and: [
        (headers at: 'Origin' ifAbsent: [nil]) = ('https://', server class browserAuthority) ])
        ifFalse: [ ^ server reply: nil status: 403 ].
    ^ RwSharedFiles current handle: request server: server
]
