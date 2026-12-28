"
I am a token used in inline parsing of Microdown.
I have three instance variables:

- substring, which is the value of the token
- delimiter, which is a reference to a subclass of MicAbstractDelimiter
- canOpen, which is false when my delimiter can close a block but not open one, as the second `**` of `**http://pharo.org**`
"
Class {
	#name : 'MicInlineToken',
	#superclass : 'Object',
	#instVars : [
		'delimiter',
		'string',
		'canOpen'
	],
	#pools : [
		'MicSharedPool'
	],
	#category : 'Microdown-InlineParser',
	#package : 'Microdown',
	#tag : 'InlineParser'
}

{ #category : 'accessing' }
MicInlineToken >> delimiter [

	^ delimiter
]

{ #category : 'accessing' }
MicInlineToken >> delimiter: anObject [

	delimiter := anObject
]

{ #category : 'initialization' }
MicInlineToken >> forbidOpening [
	"I can still close a block that is open"

	canOpen := false
]

{ #category : 'initialization' }
MicInlineToken >> initialize [

	super initialize.
	canOpen := true
]

{ #category : 'testing' }
MicInlineToken >> isOpener [

	^ canOpen and: [ delimiter isOpener ]
]

{ #category : 'printing' }
MicInlineToken >> printOn: aStream [

	aStream nextPutAll: 'Token: '.
	delimiter printOn: aStream.
	aStream << $( << string << $)
]

{ #category : 'accessing' }
MicInlineToken >> string [

	^ string
]

{ #category : 'accessing' }
MicInlineToken >> string: anObject [

	string := anObject
]

{ #category : 'accessing' }
MicInlineToken >> undelimitedSubstring [
	"assume I am a token for a unevaluated delimiter, containing raw body - remove my delimiters"
	^string 
		copyFrom: delimiter markup size + 1 
		to: (string size - delimiter closer size)
]
