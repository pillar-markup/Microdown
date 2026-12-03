"
I change some lines of Microdown files and keep every other line exactly as its author wrote it. I use the parsed document only to find which lines to change: I never print the document back, so wrapping, spaces, emphasis markers, comments and line endings stay as they are.

My subclasses say which lines to change: their `visit…:` methods call `replaceLineOf: anElement using: aBlock`, and I replace the first source line of anElement by what aBlock answers for it.

## Examples

```
MicHeaderLevelShifter exampleChapterGoesOneLevelDown
```

## Design Rationale

- Printing the document back (as `Microdown-PrettyPrinter` does) would rewrite the text of the author. Editing source lines found through `startLine` changes only the lines that must change.
- I take the documents to change instead of finding them: the caller chooses them, e.g. Pillar gives the files of a book found by `MicFileCollector`, which skips the files the book does not use. I depend on Microdown only.
- I go through the documents with a worklist, so that subclasses changing several books or files reuse it.

## Life cycle: who creates my instances and who uses them

1. A tool creates an instance of a subclass, e.g. `ClapPillarDownHeadersCommand>>downHeadersFrom:on:` creates a `MicHeaderLevelShifter`.
2. It sends `transformDocuments:` with documents parsed by `Microdown class>>parseFile:` (they know their file, `fromFile`), or `transformString:` for a text.
3. For each document, I visit its tree to collect the line edits, apply them to the source, and rewrite the file when its text changes.
4. The tool reads `changedFiles` and `skippedElements` to report what I did.

## Usage

An instance is mutable: `changedFiles` and `skippedElements` grow with each document. Use one instance for one operation.

## Implementation Notes

- The parser does not know the line of elements nested in some blocks (e.g. a header inside an environment): their `startLine` is nil. I do not guess it: I keep those elements in `skippedElements` and leave their line as it is.
- Lines are numbered from 1, as `startLine`; their endings (cr, lf or crlf) are copied as they are.
"
Class {
	#name : 'MicSourceLineTransformer',
	#superclass : 'MicrodownVisitor',
	#instVars : [
		'lineEdits',
		'skippedElements',
		'changedFiles'
	],
	#category : 'Microdown-Transformer',
	#package : 'Microdown-Transformer'
}

{ #category : 'instances' }
MicSourceLineTransformer class >> instanceHeaderLevelShifter [

	<sampleInstance>
	^ MicHeaderLevelShifter new
]

{ #category : 'transforming' }
MicSourceLineTransformer >> applyLineEditsTo: aString [
	"Answer aString with each line numbered in lineEdits replaced by what its block answers for it. Line endings (cr, lf or crlf) are kept as they are."

	| in lineNumber |
	lineEdits isEmpty ifTrue: [ ^ aString ].
	in := aString readStream.
	lineNumber := 0.
	^ String streamContents: [ :out |
			  [ in atEnd ] whileFalse: [
					  | line |
					  lineNumber := lineNumber + 1.
					  line := self nextLineFrom: in.
					  out
						  nextPutAll: ((lineEdits at: lineNumber ifAbsent: [ nil ]) ifNil: [ line ] ifNotNil: [ :edit | edit value: line ]);
						  nextPutAll: (self nextLineEndingFrom: in) ] ]
]

{ #category : 'accessing' }
MicSourceLineTransformer >> changedFiles [

	^ changedFiles
]

{ #category : 'initialization' }
MicSourceLineTransformer >> initialize [

	super initialize.
	lineEdits := Dictionary new.
	skippedElements := OrderedCollection new.
	changedFiles := OrderedCollection new
]

{ #category : 'transforming' }
MicSourceLineTransformer >> nextLineEndingFrom: aStream [
	"Answer the line ending at the position of aStream: cr, lf, crlf, or empty at the end of the text."

	^ String streamContents: [ :ending |
			  aStream peek = Character cr ifTrue: [ ending nextPut: aStream next ].
			  aStream peek = Character lf ifTrue: [ ending nextPut: aStream next ] ]
]

{ #category : 'transforming' }
MicSourceLineTransformer >> nextLineFrom: aStream [
	"Answer the characters of aStream up to the end of the line, without its ending."

	^ String streamContents: [ :line |
		  [ aStream atEnd or: [ String crlf includes: aStream peek ] ] whileFalse: [ line nextPut: aStream next ] ]
]

{ #category : 'editing' }
MicSourceLineTransformer >> replaceLineOf: anElement using: aBlock [
	"Ask to replace the first source line of anElement by what aBlock answers for it. The parser does not know the line of elements nested in some blocks (e.g. environments): I keep those in skippedElements instead, for the caller to report."

	anElement startLine ifNil: [ skippedElements add: anElement ] ifNotNil: [ :lineNumber | lineEdits at: lineNumber put: aBlock ]
]

{ #category : 'accessing' }
MicSourceLineTransformer >> skippedElements [

	^ skippedElements
]

{ #category : 'transforming' }
MicSourceLineTransformer >> transformDocument: aDocument source: aString [
	"Answer aString, the source of aDocument, with the line edits my visit of aDocument asks for."

	lineEdits := Dictionary new.
	aDocument accept: self.
	^ self applyLineEditsTo: aString
]

{ #category : 'transforming' }
MicSourceLineTransformer >> transformDocuments: documents [
	"Rewrite the file of each of documents (parsed with Microdown class>>parseFile:) whose text I change, and remember it in changedFiles."

	| worklist |
	worklist := OrderedCollection withAll: documents.
	[ worklist isEmpty ] whileFalse: [ self transformFileOf: worklist removeFirst ]
]

{ #category : 'transforming' }
MicSourceLineTransformer >> transformFileOf: aDocument [

	| file source transformed |
	file := aDocument fromFile.
	source := file contents.
	transformed := self transformDocument: aDocument source: source.
	transformed = source ifTrue: [ ^ self ].
	file ensureDelete.
	file writeStreamDo: [ :stream | stream nextPutAll: transformed ].
	changedFiles add: file
]

{ #category : 'transforming' }
MicSourceLineTransformer >> transformString: aString [
	"Answer aString in which the lines chosen by my visit methods are replaced; every other line is kept as written."

	^ self transformDocument: (Microdown parse: aString) source: aString
]
