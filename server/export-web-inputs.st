"Write disposable inputs for the existing web tools. Evaluate the block with the server directory."
[ :server | | files |
    files := { RwHomePage. RwSession } collect: [ :cls | | path bytes |
        path := server / 'src' / cls package name / (cls name asString , '.class.st').
        bytes := (TonelWriter sourceCodeOf: cls) withUnixLineEndings utf8Encoded.
        path exists ifTrue: [
            (path binaryReadStreamDo: [ :stream | stream upToEnd ]) = bytes ifFalse: [
                Error signal: 'Review the differing local export first: ' , path fullName ] ].
        path -> bytes ].
    files do: [ :entry |
        entry key exists ifFalse: [
            entry key parent ensureCreateDirectory.
            entry key binaryWriteStreamDo: [ :stream | stream nextPutAll: entry value ] ] ].
    files collect: [ :entry | entry key basename ] ]
