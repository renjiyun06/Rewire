Class {
	#name : 'RwEvaluator',
	#superclass : 'SpCodeScriptingInteractionModel',
	#instVars : [
		'gate'
	],
	#category : 'Rewire-MCP',
	#package : 'Rewire-MCP'
}

{ #category : 'rewire-mcp' }
RwEvaluator >> errorText: anError [
    ^ [ String streamContents: [ :out |
        out nextPutAll: anError class name; nextPutAll: ' - '; nextPutAll: anError messageText asString.
        (anError signalerContext stackOfSize: 8) do: [ :frame |
            out lf; nextPutAll: frame method methodClass name;
                nextPutAll: '>>'; nextPutAll: frame method selector asString ] ] ]
        on: Error do: [ :ignored | anError class name asString ]
]

{ #category : 'rewire-mcp' }
RwEvaluator >> evaluate: code [
    | value |
    value := Smalltalk compiler
        requestor: self;
        evaluate: code.
    ^ self render: value
]

{ #category : 'rewire-mcp' }
RwEvaluator >> initialize [
    super initialize.
    gate := Semaphore forMutualExclusion
]

{ #category : 'rewire-mcp' }
RwEvaluator >> interactive [
    ^ false
]

{ #category : 'rewire-mcp' }
RwEvaluator >> notify: aMessage at: aPosition in: aText [
    self error: ('Compile error at ', aPosition asString, ' - ', aMessage asString)
]

{ #category : 'rewire-mcp' }
RwEvaluator >> render: value [
    | display |
    display := value isString
        ifTrue: [ value asString ]
        ifFalse: [ value printStringLimitedTo: 65536 ].
    ^ display size <= 65536
        ifTrue: [ display ]
        ifFalse: [ (display first: 65536), ' ... [truncated, inspect a smaller slice]' ]
]

{ #category : 'rewire-mcp' }
RwEvaluator >> run: code [
    | done result worker |
    (gate waitTimeoutMilliseconds: 1) ifTrue: [
        ^ { true. 'Busy. A previous evaluation is still running. No code was executed for this request.' } ].
    done := Semaphore new.
    result := { true. 'Evaluation stopped without a result. Inspect the image before retrying.' }.
    worker := [
        [ [ result := { false. self evaluate: code } ]
            on: Error, Halt do: [ :err | result := { true. self errorText: err } ] ]
            ensure: [ gate signal. done signal ] ] newProcess.
    worker name: 'Rewire MCP - Smalltalk evaluation'.
    worker priority: Processor userSchedulingPriority.
    worker resume.
    (done waitTimeoutSeconds: 45) ifTrue: [
        ^ { true. 'Still running after 45 seconds. Changes may already be applied. Inspect the image before retrying.' } ].
    ^ result
]
