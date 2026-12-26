"Only the loopback listener accepts an authenticated address from Nginx.
 The ordinary LAN HTTP listener never consults the bridge headers."
{
{RwMcpServer class. #validBrowserKey:. 'validBrowserKey: key
    ^ key isString and:[key size = 64 and:[
        key allSatisfy:[:ch | ''0123456789abcdef'' includes:ch]]]'}.
{RwMcpServer. #browserListenerOn:bridgeKey:. 'browserListenerOn: port bridgeKey: key
    (self class validBrowserKey:key) ifFalse:[self error:''Invalid web bridge credential''].
    ^ (ZnManagingMultiThreadedServer on:port)
        bindingAddress:#[127 0 0 1];
        maximumNumberOfConcurrentConnections:32; maximumEntitySize:1048576;
        onRequestRespond:[:req | self proxiedBrowserRequest:req bridgeKey:key];
        yourself'}.
{RwMcpServer. #proxiedBrowserRequest:bridgeKey:. 'proxiedBrowserRequest: request bridgeKey: key
    "Zinc sets the virtual address from the socket. Nginx replaces the two
     private headers on every request, including requests on reused sockets."
    | headers presented peer |
    headers := request headers.
    presented := headers at:''X-Rewire-Bridge'' ifAbsent:[nil].
    headers removeKey:''X-Rewire-Bridge'' ifAbsent:[].
    (headers at:ZnConstants remoteAddressHeader ifAbsent:[nil]) = ''127.0.0.1''
        ifFalse:[^ self reply:nil status:403].
    (presented isString and:[presented = key]) ifFalse:[^ self reply:nil status:403].
    peer := headers at:''X-Real-IP'' ifAbsent:[nil].
    (self class allowsPeer:peer) ifFalse:[^ self reply:nil status:403].
    headers at:ZnConstants remoteAddressHeader put:peer.
    ^ self browserRequest:request secure:true'}
}
