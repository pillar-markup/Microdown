"
I test that rendering no class comments make microdown parser or renderer fail
"
Class {
	#name : 'MicParsesAndRendersAllCommentsTest',
	#superclass : 'TestCase',
	#category : 'Microdown-RichTextComposer-Tests-Composer',
	#package : 'Microdown-RichTextComposer-Tests',
	#tag : 'Composer'
}

{ #category : 'helpers' }
MicParsesAndRendersAllCommentsTest >> sampleClasses [
	"The classes of the Microdown packages, and one class in every (image size // 400) of the others, by name order so the sample is the same from run to run in one image"

	| all sample |
	all := Smalltalk globals allClasses asArray sort: [ :a :b | a name <= b name ].
	sample := (all select: [ :each | each package name beginsWith: 'Microdown' ]) asSet.
	1 to: all size by: (all size // 400 max: 1) do: [ :index | sample add: (all at: index) ].
	^ sample
]

{ #category : 'tests' }
MicParsesAndRendersAllCommentsTest >> testAsRichTextDoesNotBreakOnEmptyCodeBlock [

	self assert: (Microdown asRichText: '``````') asString trimBoth isEmpty
]

{ #category : 'tests' }
MicParsesAndRendersAllCommentsTest >> testCommentFromChunkReadStream [
	"The comment of ChunkReadStream has empty annotated blocks: they are rendered, and !! alone stays as text."

	self denyEmpty: (Microdown asRichText: ChunkReadStream comment) asString.
	self assert: (Microdown asRichText: '!!') asString trimBoth equals: '!!'
]

{ #category : 'tests' }
MicParsesAndRendersAllCommentsTest >> testSmokeSignalAndChoke [
	"Render as rich text the comments of the Microdown classes and of about 400 other classes, spread over the image: a test of the robustness of Microdown parsing and rendering. All the classes of the image (12213 in Pharo 14) passed in 18 seconds, too long for every run; this sample takes about 1.5 seconds"

	| difficultClasses |
	difficultClasses := OrderedCollection new.
	self sampleClasses do: [ :cl |
			[ Microdown asRichText: cl comment ]
				on: Exception
				do: [ difficultClasses add: cl name ] ].
	self assert: difficultClasses isEmpty description: [ 'Cannot render the comment of ' , (', ' join: difficultClasses) ]
]
