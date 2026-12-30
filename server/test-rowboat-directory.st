"Read-only check for the opt-in local development host. Never open a conversation."
| check server host respond response page count |
check := [ :condition :why | condition ifFalse: [ self error: why ] ].
server := RwMcpServer new.
host := ZnNetworkingUtils ipAddressToString: RwMcpServer bindingAddress.
respond := [ :peer :configure | | request |
    request := ZnRequest get: 'https://', RwMcpServer browserAuthority, '/node/sessions'.
    request headers at: 'Host' put: RwMcpServer browserAuthority;
        at: ZnConstants remoteAddressHeader put: peer;
        at: 'X-Rewire' put: 'rowboat-directory-v1'.
    configure value: request.
    server browserRequest: request secure: true ].
response := respond value: host value: [ :request | request ].
check value: response statusLine code = 200 value: 'Enable the LAN directory on the test host first'.
check value: (response headers at: 'X-Rewire-Directory') = 'rowboat-directory-v1' value: 'Missing marker'.
page := STONJSON fromString: response contents.
check value: (page at: 'view') isNil value: 'Selected conversation'.
count := 0.
(page at: 'groups') do: [ :group | | outline |
    check value: group keys asSet = #('agent' 'ready' 'sessions' 'archivedSessions' 'outline') asSet value: 'Unexpected host fields'.
    outline := group at: 'outline'.
    check value: (outline keys allSatisfy: [ :key | #('members' 'orders' 'folders') includes: key ]) value: 'Unexpected directory fields'.
    (outline at: 'folders') do: [ :folder |
        check value: (folder keys allSatisfy: [ :key | #('id' 'parent' 'name' 'project') includes: key ]) value: 'Unexpected folder fields' ].
    #('sessions' 'archivedSessions') do: [ :list |
        (group at: list) do: [ :row |
            check value: (row keys allSatisfy: [ :key | #('id' 'name' 'main' 'online' 'busy' 'paused' 'pinOrder') includes: key ]) value: 'Unexpected session fields'.
            count := count + 1 ] ] ].
check value: (respond value: (host = '192.168.1.83' ifTrue: [ '192.168.1.81' ] ifFalse: [ '192.168.1.83' ])
    value: [ :req | req ]) statusLine code = 403 value: 'Direct remote access'.
{ [ :req | req method: #POST ].
  [ :req | req uri queryAt: 'session' put: 'absent' ].
  [ :req | req headers at: 'X-Rewire-Session' put: 'absent' ].
  [ :req | req headers at: 'Cookie' put: 'unused=1' ].
  [ :req | req headers at: 'Authorization' put: 'unused' ].
  [ :req | req headers at: 'Origin' put: 'https://', RwMcpServer browserAuthority ]
} do: [ :change | check value: (respond value: host value: change) statusLine code = 400 value: 'Unexpected request accepted' ].
{ 'PASS local directory'. count }
