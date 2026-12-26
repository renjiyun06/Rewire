"Cold-boot only the restricted staging listener. Never open an agent port."
| base folder result server listener |
Smalltalk imagePath = (FileLocator home resolve fullName , '/Rewire/incoming/r15/check/Check.image')
    ifFalse:[self error:'Only the isolated test image is allowed'].
base := Smalltalk imageDirectory parent parent.
folder := base / 'r40'.
(Smalltalk compiler evaluate:(folder/'load-release.st') contents) value:base.
RwMcpServer isTarget ifTrue:[self error:'Check must not be a production target'].
result := Smalltalk compiler evaluate:(folder/'test-web-proxy.st') contents.
Stdio stdout nextPutAll:result; lf.
Rewire status = #offline ifTrue:[Rewire classPool at:#Client put:RwRelay new].
server := RwMcpServer new.
listener := server browserListenerOn:47667 bridgeKey:(base parent / 'nginx' / 'tls' / 'relay.key') contents.
listener start.
'Web staging listener started'
