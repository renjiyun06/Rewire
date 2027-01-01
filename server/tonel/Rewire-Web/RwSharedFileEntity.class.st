Class {
	#name : 'RwSharedFileEntity',
	#superclass : 'ZnStreamingEntity',
	#category : 'Rewire-Web',
	#package : 'Rewire-Web'
}

{ #category : 'writing' }
RwSharedFileEntity >> writeOn: outputStream [
    "Release the file descriptor even when the browser cancels a long download."
    [ super writeOn: outputStream ] ensure: [ self close ]
]
