"On a Web configuration failure, leave browser access closed. Agents can
still connect, including to repair the Web configuration. Do not snapshot."
[ Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'install-web-users.st') contents ]
    on: Error do: [ :error |
        RwMcpServer compile: 'browserRequest: request secure: secure
    (secure or: [ (#(''/'' ''/node/main'' ''/node/sessions'') includes: request uri pathPrintString) ])
        ifTrue: [ ^ self reply: nil status: 503 ].
    ^ self dispatch: request' classified: 'web'.
        Stdio stderr nextPutAll: 'Rewire Web sign-in unavailable. Check the account file, libraries and Web sources.'; lf ].
Rewire start
