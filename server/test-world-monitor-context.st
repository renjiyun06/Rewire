"Offline regression for a site-only adapter. Never install a bridge in the shared image."
| upgrade fixture worker before |
((Smalltalk imagePath endsWith: '/sandbox/workbench/Rewire.image') and: [
    RwMcpServer status = 'Rewire MCP stopped' and: [
        (Smalltalk globals includesKey: #WmSessionBridge) not ] ])
    ifFalse: [ self error: 'Use a clean sandbox' ].
upgrade := [ Smalltalk compiler evaluate:
    (Smalltalk imageDirectory parent / 'server' / 'upgrade-world-monitor.st') contents ].
upgrade value = 0 ifFalse: [ self error: 'Unexpected bridge installation' ].
fixture := Object << #WmSessionBridge package: 'Rewire-Offline-Tests'; install.
fixture compile: 'execute: job on: s nonce: nonce
    | task answer started timeout issue |
    s hasContext ifTrue: [
        issue := s beginNewContext.
        issue ifNotNil:[^self respond:#() status:429 nonce:nonce]].
    task := self issue: job to:s.
    ^ task'.
fixture compile: 'issue: job to: s ^ { job. s. s threadId }'.
fixture compile: 'respond: data status: code nonce: token self error: ''Unexpected reset'''.
upgrade value = 1 ifFalse: [ self error: 'Expected original bridge to be upgraded' ].
before := fixture >> #execute:on:nonce:.
((upgrade value = 0) and: [ before == (fixture >> #execute:on:nonce:) ])
    ifFalse: [ self error: 'Repeated upgrade changed dispatch' ].
worker := RwSession identifiedBy: 'test-worker'.
worker bindThread: 'existing'.
1 to: 2 do: [ :index |
    (fixture new execute: index on: worker nonce: index) = { index. worker. 'existing' }
        ifFalse: [ self error: 'Monitor changed the worker or its thread' ] ].
'PASS absent bridge, upgrade, repeated install, same worker and thread on successive jobs'
