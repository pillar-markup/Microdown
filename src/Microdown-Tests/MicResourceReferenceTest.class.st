Class {
	#name : 'MicResourceReferenceTest',
	#superclass : 'TestCase',
	#category : 'Microdown-Tests-Resolution',
	#package : 'Microdown-Tests',
	#tag : 'Resolution'
}

{ #category : 'helper' }
MicResourceReferenceTest >> resourceClass [

	^ MicResourceReference
]

{ #category : 'tests' }
MicResourceReferenceTest >> testAsMicResourceReference [
	
	| mf |
	mf := self resourceClass fromUri: 'chapter1/figures/m.md'.
	self assert: mf asMicResourceReference equals: mf.
	
]

{ #category : 'tests' }
MicResourceReferenceTest >> testAsMicResourceReferenceFromString [
	
	| mf |
	mf := 'chapter1/figures/m.md' asMicResourceReference.
	self assert: mf  relativePath equals: 'chapter1/figures/m.md'.
	
]

{ #category : 'tests' }
MicResourceReferenceTest >> testFileWithNonAsciiCharacters [

	self assert: '/figures/été.png' asMicResourceReference path equals: '/figures/été.png'.
	self assert: 'figures/été.png' asMicResourceReference relativePath equals: 'figures/été.png'
]

{ #category : 'tests' }
MicResourceReferenceTest >> testHttpRecognized [
	|uri ref|
	uri := 'https://raw.githubusercontent.com/pillar-markup/Microdown/dev/doc/testMicrodown/readme.md'.
	ref := self resourceClass fromUri: uri.
	self assert: ref isNotNil.
	self assert: ref class equals: MicHTTPResourceReference.
]

{ #category : 'tests' }
MicResourceReferenceTest >> testHttpWithNonAsciiCharacters [
	"The characters outside ASCII are kept: they are percent-encoded, as a browser does it, so the link still leads to its page."

	| ref |
	ref := 'https://fr.wikipedia.org/wiki/Baronne_Prévost?a=é%20b#ø' asMicResourceReference.
	self assert: ref class equals: MicHTTPResourceReference.
	self assert: ref path equals: '/wiki/Baronne_Prévost'.
	self assert: ref uriString equals: 'https://fr.wikipedia.org/wiki/Baronne_Pr%C3%A9vost?a=%C3%A9%20b#%C3%B8'
]

{ #category : 'tests' }
MicResourceReferenceTest >> testInvalidUriKeepsItsText [

	#( 'https://example.com/100%' 'http://localhost:port/x' 'http://localhost:99999/x' 'https://example.com/caf%E9'
	   '/figures/100%.png' '100%.png' ) do: [ :address |
		| ref |
		ref := address asMicResourceReference.
		self assert: ref class equals: MicInvalidResourceUri.
		self assert: ref fullName equals: address.
		self assert: ref path equals: address.
		self assert: ref uri equals: address.
		self assert: (ref contents includesSubstring: address) ]
]

{ #category : 'tests' }
MicResourceReferenceTest >> testIsDirectory [
	| ref |
	
	ref := 'https://pharo.org' asMicResourceReference.
	self deny: ref isDirectory 
]

{ #category : 'tests' }
MicResourceReferenceTest >> testParseFullUrl [

	| mf |
	mf := self resourceClass fromUri: 'http://server/m.md'.
	self assert: mf uriString equals: 'http://server/m.md'.

]

{ #category : 'tests - file reference conversion' }
MicResourceReferenceTest >> testPurePathInterpretedAsFile [
	| mf |
	mf := self resourceClass fromUri: '/chapter1/figures/m.md'.
	self assert: mf isMicrodownResourceFileReference.
	self assert: mf fullName equals: '/chapter1/figures/m.md'.
	
]

{ #category : 'tests' }
MicResourceReferenceTest >> testPurePathIsRelativeFile [
	
	| mf |
	mf := self resourceClass fromUri: 'chapter1/figures/m.md'.
	self assert: mf isRelative.
	self assert: mf relativePath equals: 'chapter1/figures/m.md'.
	
]

{ #category : 'tests' }
MicResourceReferenceTest >> testRelativeFileRecognized [
	
	| mf |
	mf := self resourceClass fromUri: 'chapter1/figures/m.md'.
	self assert: mf isRelative.
	self assert: mf relativePath equals: 'chapter1/figures/m.md'.
	
]

{ #category : 'tests' }
MicResourceReferenceTest >> testStringExtensionMethod [
	| ref |
	ref := 'http://somewhere.org/path/to/image.png' asMicResourceReference.
	self assert: ref class equals: MicHTTPResourceReference.
	self assert: ref path equals: '/path/to/image.png'
]
