"Install the LAN chat UI and mobile app. Preserve the previous web implementation for rollback."
[:folder :upgrade |
 | read resource prior current methods snapshot install edits css logo layout icons resources page |
 prior := RwHomePage propertyAt:RwMcpServer ifAbsent:[nil].
 current := RwHomePage propertyAt:#chatResources38 ifAbsent:[nil].
 read := [:file | (folder/file) contents withUnixLineEndings trimRight].
 resource := [:sel :body | {RwHomePage class. sel. sel asString,String lf,'    ^ ',body printString}].
 upgrade ifTrue:[
    css := read value:'rewire.css'.
    logo := (read value:'rewire.svg') copyReplaceAll:'<svg ' with:'<svg class="wordmark" aria-hidden="true" '.
    layout := (read value:'web-chat.html') copyReplaceAll:'@WORDMARK@' with:logo.
    icons := '<svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs>
<symbol id="mark" viewBox="-400 -400 800 800">',(read value:'web-mark.svg'),'</symbol>
<symbol id="close" viewBox="0 0 24 24"><path d="M6 6l12 12M18 6 6 18"/></symbol>
<symbol id="down" viewBox="0 0 24 24"><path d="m6 9 6 6 6-6"/></symbol>
<symbol id="download" viewBox="0 0 24 24"><path d="M12 3v12m-5-5 5 5 5-5M4 15v4a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-4"/></symbol>
<symbol id="install-icon" viewBox="0 0 24 24"><rect x="5" y="3" width="14" height="18" rx="2"/><path d="M8 11h8m-4-4v8M10 18h4"/></symbol>
<symbol id="info" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 11v5m0-9v.3"/></symbol></defs></svg>'.
    resources := Dictionary new.
    #('manifest.webmanifest' 'sw.js' 'rewire-180.png' 'rewire-192.png' 'rewire-512.png' 'rewire-maskable-512.png')
        do:[:file | | mime data |
            mime := file = 'manifest.webmanifest' ifTrue:['application/manifest+json; charset=utf-8']
                ifFalse:[file = 'sw.js' ifTrue:['text/javascript; charset=utf-8'] ifFalse:['image/png']].
            data := (folder/file) binaryReadStreamDo:[:stream|stream upToEnd].
            data isEmpty ifTrue:[self error:'Empty PWA asset'].
            resources at:'/',file put:{mime. data} ].
    "Only export the public DER trust anchor. No general file service."
    (folder parent parent / 'nginx' / 'tls' / 'rewire-ca.cer') in:[:file |
        file isFile ifTrue:[
            resources at:'/rewire-ca.cer' put:{'application/x-x509-ca-cert'.
                file binaryReadStreamDo:[:stream|stream upToEnd]} ] ].
    (STONJSON fromString:(read value:'manifest.webmanifest')) at:'start_url'.
    methods := {
        resource value:#icons value:icons.
        resource value:#styles value:css,String lf,(read value:'web-home.css').
        resource value:#layout value:(read value:'web-home.html').
        resource value:#chatStyles value:(read value:'web-chat.css').
        resource value:#chatLayout value:layout.
        resource value:#script value:(read value:'web-home.js').
        resource value:#chatScript value:(read value:'web-chat.js')
    },(Smalltalk compiler evaluate:(read value:'web-https.st')),
      (Smalltalk compiler evaluate:(read value:'web-routes.st'))
 ] ifFalse:[
    prior ifNil:[self error:'No earlier web revision'].
    methods := prior reversed.
    resources := nil ].
 snapshot := methods collect:[:each | {each first. each second.
   (each first compiledMethodAt:each second ifAbsent:[nil]) ifNotNil:[:m|m sourceCode withUnixLineEndings]}].
 edits := methods reject:[:each|snapshot includes:each].
 edits do:[:each|each third ifNotNil:[:src |
    (each first compiler source:src;compile) selector = each second
        ifFalse:[self error:'Wrong selector: ',each second] ] ].
 install := [:pairs | pairs do:[:each| | target sel old |
    target := each first. sel := each second.
    old := target compiledMethodAt:sel ifAbsent:[nil].
    each third ifNil:[old ifNotNil:[target removeSelector:sel]]
        ifNotNil:[:src | target compile:src classified:(old ifNil:['web'] ifNotNil:[old protocol name])] ] ].
 [
    upgrade ifTrue:[RwHomePage propertyAt:#chatResources38 put:resources]
        ifFalse:[(RwMcpServer respondsTo:#stopBrowser) ifTrue:[RwMcpServer stopBrowser]].
    install value:edits.
    page := RwHomePage html.
    (page includesSubstring:RwAgentExecutable path) ifFalse:[self error:'Missing agent download'].
    upgrade ifTrue:[
        {css. logo. 'id="session"'. 'id="install"'. 'id="picker"'. 'id="new-context"'. '/manifest.webmanifest'. '/sw.js'} do:[:needle |
            (page includesSubstring:needle) ifFalse:[self error:'Incomplete chat page']].
        #('平台动态' '接入指南' '术语表' '本机代理未连接' '本机代理未接入' '返回首页' '@WORDMARK@' '@SECURE@' '@DOWNLOAD@') do:[:needle|
            (page includesSubstring:needle) ifTrue:[self error:'Unexpected page content: ',needle]].
        prior ifNil:[RwHomePage propertyAt:RwMcpServer put:snapshot] ]
    ifFalse:[RwHomePage removeProperty:#chatResources38 ifAbsent:[]]
 ] on:Error do:[:e|
    current ifNil:[RwHomePage removeProperty:#chatResources38 ifAbsent:[]] ifNotNil:[RwHomePage propertyAt:#chatResources38 put:current].
    install value:(snapshot select:[:pair|edits anySatisfy:[:item|item first=pair first and:[item second=pair second]]]).
    e pass].
 edits size ]
