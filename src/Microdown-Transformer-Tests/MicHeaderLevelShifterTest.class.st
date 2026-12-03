"
I check `MicHeaderLevelShifter` and, through it, `MicSourceLineTransformer`: headers go one level down while the rest of the text (code blocks, spaces, line endings) is kept as written, level-6 headers and headers in environments are kept, and files are rewritten only when they change.
"
Class {
	#name : 'MicHeaderLevelShifterTest',
	#superclass : 'TestCase',
	#instVars : [
		'fileSystem'
	],
	#category : 'Microdown-Transformer-Tests',
	#package : 'Microdown-Transformer-Tests'
}

{ #category : 'helpers' }
MicHeaderLevelShifterTest >> documentsOf: files [

	^ files collect: [ :each | Microdown parseFile: each ]
]

{ #category : 'running' }
MicHeaderLevelShifterTest >> setUp [

	super setUp.
	fileSystem := FileSystem memory
]

{ #category : 'helpers' }
MicHeaderLevelShifterTest >> shift: aString [

	^ MicHeaderLevelShifter new transformString: aString
]

{ #category : 'tests' }
MicHeaderLevelShifterTest >> testDocumentsGivenAreLeftAsTheyAre [

	| documents |
	documents := (self documentsOf: { (self writeFile: 'a.md' contents: '# A') }) asOrderedCollection.
	MicHeaderLevelShifter new transformDocuments: documents.
	self assert: documents size equals: 1
]

{ #category : 'tests' }
MicHeaderLevelShifterTest >> testFileWithoutChangeIsNotRewritten [

	| file shifter |
	file := self writeFile: 'plain.md' contents: (self text: #( 'only text' )).
	shifter := MicHeaderLevelShifter new.
	shifter transformDocuments: (self documentsOf: { file }).
	self assert: shifter changedFiles isEmpty
]

{ #category : 'tests' }
MicHeaderLevelShifterTest >> testFilesAreRewritten [

	| index chapter shifter |
	index := self writeFile: 'index.md' contents: (self text: #( '# Book' 'intro' )).
	chapter := self writeFile: 'chapter.md' contents: (self text: #( '## Chapter' )).
	shifter := MicHeaderLevelShifter new.
	shifter transformDocuments: (self documentsOf: {
				 index.
				 chapter }).
	self assert: index contents equals: (self text: #( '## Book' 'intro' )).
	self assert: chapter contents equals: (self text: #( '### Chapter' )).
	self assert: shifter changedFiles asSet equals: {
			index.
			chapter } asSet
]

{ #category : 'tests' }
MicHeaderLevelShifterTest >> testHashInCodeBlockIsKept [

	| source |
	source := self text: #( '```' '# not a header' '```' ).
	self assert: (self shift: source) equals: source
]

{ #category : 'tests' }
MicHeaderLevelShifterTest >> testHeaderInEnvironmentIsKeptAndReported [

	| source shifter |
	source := self text: #( '<!note' '# In a note' '!>' ).
	shifter := MicHeaderLevelShifter new.
	self assert: (shifter transformString: source) equals: source.
	self assert: shifter skippedElements size equals: 1.
	self assert: shifter skippedElements first level equals: 1
]

{ #category : 'tests' }
MicHeaderLevelShifterTest >> testHeadersGoOneLevelDown [

	self
		assert: (self shift: (self text: #( '# Chapter' 'text' '## Section' )))
		equals: (self text: #( '## Chapter' 'text' '### Section' ))
]

{ #category : 'tests' }
MicHeaderLevelShifterTest >> testLevelSixHeaderIsKept [

	| source |
	source := self text: #( '###### Six' 'text' ).
	self assert: (self shift: source) equals: source
]

{ #category : 'tests' }
MicHeaderLevelShifterTest >> testLineEndingsAreKept [

	self
		assert: (self shift: '# One' , String crlf , 'text' , String crlf , '## Two' , String crlf)
		equals: '## One' , String crlf , 'text' , String crlf , '### Two' , String crlf
]

{ #category : 'tests' }
MicHeaderLevelShifterTest >> testTextIsKeptAsWritten [

	| source |
	source := self text: #( 'Some *bold*   and `code`,' '  wrapped   by hand.' '' '- item' '   continued' '' '# Title' '1. one' ).
	self assert: (self shift: source) equals: (source copyReplaceAll: '# Title' with: '## Title')
]

{ #category : 'helpers' }
MicHeaderLevelShifterTest >> text: lines [
	"Answer lines joined with lf line endings, as an author writes them."

	^ String lf join: lines
]

{ #category : 'helpers' }
MicHeaderLevelShifterTest >> writeFile: aName contents: aString [

	| file |
	file := fileSystem root / aName.
	file writeStreamDo: [ :stream | stream nextPutAll: aString ].
	^ file
]
