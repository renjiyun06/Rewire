"Load the r37 platform first. Reapplying the web resources does not change sessions or downloads."
[:incoming | | folder |
    folder := incoming / 'r40'.
    (RwAgentExecutable version = '0.9.8' and:[RwHomePage html includesSubstring:'--rw-chat-user-fill:']) ifFalse: [
        (Smalltalk compiler evaluate: (incoming / 'r37' / 'load-release.st') contents)
            value: incoming ].
    (Smalltalk compiler evaluate: (folder / 'web-picker.st') contents) value: folder.
    RwAgentExecutable version ]
