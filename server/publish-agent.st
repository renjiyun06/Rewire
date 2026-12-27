"Publish one verified Windows archive in the running image. No save or restart.
Evaluate the file, then send the resulting block value: with the project root."
[:root |
    | release version digest folder file bytes pool oldVersion oldBytes oldDigest source streamClass |
    release := (STONJSON fromString: (root / 'agent' / 'lan.json') contents) at: 'download'.
    version := release at: 'version'.
    digest := release at: 'sha256'.
    (version matchesRegex: '[0-9]+[.][0-9]+[.][0-9]+') ifFalse: [ self error: 'Invalid version' ].
    folder := root / 'releases' / version.
    file := folder / ('Rewire-Agent-v', version, '-Windows-x64.exe').
    (file size between: 1024 and: 33554432) ifFalse: [ self error: 'Invalid package size' ].
    bytes := file binaryReadStreamDo: [ :stream | stream upToEnd ].
    "A single uninterrupted checksum of the Windows EXE can starve agent
    polls past their 8 s deadline. Let other processes run every 128 KiB.
    Keep this stream local to the publication and hash the exact bytes served."
    streamClass := ReadStream newAnonymousSubclass.
    streamClass compile: 'next: count into: target
        (self position \\ 131072) = 0 ifTrue: [ (Delay forMilliseconds: 1) wait ].
        ^ super next: count into: target'.
    ((bytes first: 2) = #[77 90] and: [ (SHA256 hashStream: (streamClass on: bytes)) hex = digest ])
        ifFalse: [ self error: 'Invalid Windows package or SHA-256' ].
    oldVersion := RwAgentExecutable class >> #version.
    pool := RwAgentExecutable classPool.
    oldBytes := pool at: #Payload.
    oldDigest := RwAgentExecutable digest.
    source := 'version', String lf, '    ^ ', version printString.
    (RwAgentExecutable class compiler source: source; compile) selector = #version
        ifFalse: [ self error: 'Invalid release method' ].
    (RwAgentExecutable version = version and: [ digest = oldDigest and: [ bytes = oldBytes ] ])
        ifFalse: [
            [ RwAgentExecutable class compile: source classified: 'release'.
              pool at: #Payload put: bytes; at: #Checksum put: digest.
              (RwAgentExecutable fileName = file basename and: [
                  (RwHomePage html includesSubstring: RwAgentExecutable path) and: [
                  RwHomePage html includesSubstring: digest ] ])
                    ifFalse: [ self error: 'Download page mismatch' ] ]
                on: Error do: [ :error |
                    pool at: #Payload put: oldBytes; at: #Checksum put: oldDigest.
                    RwAgentExecutable class compile: oldVersion sourceCode classified: oldVersion protocol name.
                    error pass ] ].
    { RwAgentExecutable version. RwAgentExecutable digest. RwAgentExecutable sizeLabel }
]
