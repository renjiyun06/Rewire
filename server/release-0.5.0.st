"Release object-v1 after installing object-invocations.st. Does not restart or save the image."
| root file sha previous |
({ (FileLocator home resolve fullName , '/Rewire/workbench/Rewire.image'). (FileLocator home resolve fullName , '/Rewire/incoming/r15/check/Check.image') } includes: Smalltalk imagePath)
    ifFalse: [ self error: 'Unexpected Rewire image' ].
((RwSession includesSelector: #doesNotUnderstand:) and: [RwRelay includesSelector: #resolve:with:error:])
    ifFalse: [ self error: 'Install object-invocations.st first' ].
(#('0.3.0' '0.4.0' '0.4.1' '0.4.2' '0.4.3' '0.5.0') includes: RwAgentExecutable version)
    ifFalse: [self error: 'Check current release'].
root := Smalltalk imageDirectory parent / 'incoming' / 'r15'.
(Smalltalk imagePath endsWith: '/check/Check.image') ifTrue: [root := Smalltalk imageDirectory parent].
file := root / 'Rewire-Agent-v0.5.0-Windows-x64.exe'.
sha := '11e0704bd079032a78ec084ccab4f2c4003ed4bfbfc95e6ac92a637c3c36d563'.
file size = 22838784 ifFalse: [self error: 'Incorrect executable length'].
previous := (RwAgentExecutable class >> #version) sourceCode.
(RwAgentExecutable version = '0.5.0' and: [RwAgentExecutable digest = sha]) ifFalse: [
    RwAgentExecutable class compile: 'version
    ^ ''0.5.0''' classified: 'release'.
    [ RwAgentExecutable installFrom: file expecting: sha ] on: Error do: [:ex |
        RwAgentExecutable class compile: previous classified: 'release'.
        ex pass ] ].
{ RwAgentExecutable version. RwAgentExecutable path. RwAgentExecutable sizeLabel. RwAgentExecutable digest }
