Class {
	#name : 'RwWebSodium',
	#superclass : 'FFILibrary',
	#category : 'Rewire-Web',
	#package : 'Rewire-Web'
}

{ #category : 'accessing' }
RwWebSodium >> unixLibraryName [
    ^ 'libsodium.so.23'
]

{ #category : 'accessing' }
RwWebSodium >> runner [
    "A password check must not block the VM or agent heartbeats."
    ^ TFWorker named: 'Rewire Web passwords'
]

{ #category : 'initialization' }
RwWebSodium >> initializeLibrary [
    ^ self ffiCall: #(int sodium_init(void))
]

{ #category : 'private' }
RwWebSodium >> verify: encoded password: bytes length: length [
    ^ self ffiCall: #(int crypto_pwhash_str_verify(const char *encoded, const void *bytes, uint64 length))
]

{ #category : 'private' }
RwWebSodium >> fill: bytes length: length [
    ^ self ffiCall: #(void randombytes_buf(void *bytes, size_t length))
]

{ #category : 'authentication' }
RwWebSodium >> token [
    | bytes |
    bytes := ByteArray new: 32.
    self fill: bytes length: bytes size.
    ^ bytes hex
]

{ #category : 'authentication' }
RwWebSodium >> check: password against: encoded [
    | bytes |
    bytes := password utf8Encoded.
    ^ [ (self verify: encoded password: bytes length: bytes size) = 0 ]
        ensure: [ bytes atAllPut: 0 ]
]
