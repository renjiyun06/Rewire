"No production session or address list is changed. Use only in the offline check image."
| server token host check attempt |
Smalltalk imageDirectory basename = 'check' ifFalse:[self error:'Isolated tests only'].
server := RwMcpServer new.
check := [:ok :why | ok ifFalse:[self error:why]].
token := String new:64 withAll:$a.
host := RwMcpServer browserAuthority.
attempt := [:src :credential :address :path | | req reply |
    req := ZnRequest get:'https://',host,path.
    req headers at:'Host' put:host; at:ZnConstants remoteAddressHeader put:src.
    credential ifNotNil:[req headers at:'X-Rewire-Bridge' put:credential].
    address ifNotNil:[req headers at:'X-Real-IP' put:address].
    reply := server proxiedBrowserRequest:req bridgeKey:token.
    check value:((req headers includesKey:'X-Rewire-Bridge') not) value:'Credential retained'.
    reply statusLine code ].
check value:(RwMcpServer validBrowserKey:token) value:'Test credential'.
check value:((RwMcpServer validBrowserKey:'') not) value:'Empty credential'.
check value:((RwMcpServer validBrowserKey:(String new:64 withAll:$Z)) not) value:'Malformed credential'.
check value:((attempt value:'127.0.0.1' value:token value:'192.168.1.83' value:'/')=200) value:'Web request'.
check value:((attempt value:'192.168.1.83' value:token value:'192.168.1.83' value:'/')=403) value:'Remote bridge'.
{nil. ''. 'bad'. (String new:64 withAll:$b)} do:[:bad|
    check value:((attempt value:'127.0.0.1' value:bad value:'192.168.1.83' value:'/')=403) value:'Invalid credential'].
{nil. ''. '127.0.0.1'. '192.168.2.10'} do:[:bad|
    check value:((attempt value:'127.0.0.1' value:token value:bad value:'/')=403) value:'Missing/outside address'].
#('/agent' '/agent/status' '/health' '/mcp' '/node/main' '/server.pem') do:[:path|
    check value:((attempt value:'127.0.0.1' value:token value:'192.168.1.83' value:path)=404) value:'Non-web route'].
'PASS authenticated web-only listener and peer boundaries'
