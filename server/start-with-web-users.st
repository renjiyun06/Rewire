"On a Web configuration failure, leave browser access closed. Agents can
still connect, including to repair the Web configuration. Do not snapshot."
[ Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'install-web-users.st') contents ]
    on: Error do: [ :error |
        RwMcpServer compile: 'browserRequest: request secure: secure
    (secure or: [ (#(''/'' ''/node/main'' ''/node/sessions'') includes: request uri pathPrintString) ])
        ifTrue: [ ^ self reply: nil status: 503 ].
    ^ self dispatch: request' classified: 'web'.
        Stdio stderr nextPutAll: 'Rewire Web sign-in unavailable. Check the account file, libraries and Web sources.'; lf ].
(Smalltalk imageDirectory / 'web' / 'rowboat-connector.sha256') isFile ifTrue: [
    [ Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'install-rowboat.st') contents.
      [ Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'upgrade-site-voice.st') contents ]
        on: Error do: [ :error | Stdio stderr nextPutAll: 'Review local voice adapters before using long recordings'; lf ] ]
        on: Error do: [ :error | Stdio stderr nextPutAll: 'Rowboat connector unavailable'; lf ] ].
(Smalltalk globals includesKey: #WmSessionBridge) ifTrue: [
    [ Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'upgrade-world-monitor.st') contents ]
        on: Error do: [ :error | Stdio stderr nextPutAll: 'Review local World Monitor session dispatch'; lf ] ].
Rewire start
