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
        (request contentType matches: ZnMimeType applicationJson) and: [ request contents size <= 2048 ] ] ] ] ] ])
        ifFalse: [ ^ server reply: nil status: 403 ].
    data := [ STONJSON fromString: request contents ] on: Error do: [ :err | nil ].
    data isDictionary ifFalse: [ ^ server reply: nil status: 400 ].
    (data at: 'op' ifAbsent: [nil]) = 'logout' ifTrue: [
        ^ self replaceKey: key with: nil server: server ].
    "The Windows panel has a private HTTPS cookie. Resolve its role on the
    server. Neither the node registration nor a client-supplied name counts."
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
