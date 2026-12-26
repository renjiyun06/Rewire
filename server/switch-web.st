"Hot-switch only the local browser listener. The web unit must match the selected release.
 Use after validating both releases on Check.image. Never save or stop the live image."
[:target | | base install before rollback relay page version listener |
    (RwMcpServer isTarget and:[#('r39' 'r40') includes:target])
        ifFalse:[self error:'Expected the Rewire service and r39 or r40'].
    base := Smalltalk imageDirectory parent / 'incoming'.
    before := ((RwMcpServer class >> #startBrowser) sourceCode includesSubstring:'browserListenerOn:')
        ifTrue:['r40'] ifFalse:['r39'].
    relay := Rewire relay.
    page := RwHomePage html.
    version := RwAgentExecutable version.
    install := [:name | | folder |
        folder := base / name.
        (Smalltalk compiler evaluate:(folder/'web-picker.st') contents) value:folder.
        ((page = RwHomePage html and:[version = RwAgentExecutable version]) and:[relay == Rewire relay])
            ifFalse:[self error:'Unexpected change outside HTTPS'].
        RwMcpServer stopBrowser.
        RwMcpServer startBrowser ifFalse:[self error:'Could not start the web listener'].
        listener := RwMcpServer propertyAt:#chatHttps.
        listener isListening ifFalse:[self error:'Missing loopback listener'] ].
    rollback := [:err | install value:before. err pass].
    [install value:target] on:Error do:rollback.
    {target. listener class name. listener isListening. RwMcpServer status.
       RwAgentExecutable version. RwHomePage html size. relay == Rewire relay} ]
