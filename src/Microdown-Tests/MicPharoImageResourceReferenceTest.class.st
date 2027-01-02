Class {
	#name : 'MicPharoImageResourceReferenceTest',
	#superclass : 'TestCase',
	#category : 'Microdown-Tests-Resolution',
	#package : 'Microdown-Tests',
	#tag : 'Resolution'
}

{ #category : 'test support' }
MicPharoImageResourceReferenceTest class >> imageOfWidth: aString [
	^ Form extent: aString asInteger @ 1
]

{ #category : 'test support' }
MicPharoImageResourceReferenceTest class >> microdownProducingMethod [
	^ Microdown parse: 'I am **bold**'
]

{ #category : 'tests' }
MicPharoImageResourceReferenceTest >> testIcon [

	| uri image |
	uri := 'pharo:///MicPharoImageResourceReferenceTest/imageOfWidth:/16' asMicResourceReference.
	image := uri loadImage.

	self assert: image extent equals: 16 @ 1
]

{ #category : 'tests' }
MicPharoImageResourceReferenceTest >> testMicrodownImport [

	| ref doc |
	ref := 'pharo:///MicPharoImageResourceReferenceTest/microdownProducingMethod'
		asMicResourceReference.
	doc := ref loadMicrodown.

	self assert: doc children notEmpty
]

{ #category : 'tests' }
MicPharoImageResourceReferenceTest >> testSingleSlash [

	| uri |
	uri := 'pharo:/Object/iconNamed:/info' asMicResourceReference.
	self assert: uri isRelative. "If this fails, ZnUrl has been fixed"
	self assert: uri class ~= MicPharoImageResourceReference  
]
