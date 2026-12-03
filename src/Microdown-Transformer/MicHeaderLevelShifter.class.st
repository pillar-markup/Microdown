"
I move every header of a Microdown text one level down: `#` becomes `##`, `##` becomes `###`, and so on. A header of level 6 stays as it is, since Microdown has no level 7. See `MicSourceLineTransformer` for how the rest of the text is kept as written.

## Examples

```
MicHeaderLevelShifter exampleChapterGoesOneLevelDown
```

## Life cycle

`ClapPillarDownHeadersCommand>>downHeadersFrom:on:` (`pillar downHeaders`) creates me and sends me `transformDocuments:` with the files of a book.
"
Class {
	#name : 'MicHeaderLevelShifter',
	#superclass : 'MicSourceLineTransformer',
	#category : 'Microdown-Transformer',
	#package : 'Microdown-Transformer'
}

{ #category : 'examples' }
MicHeaderLevelShifter class >> exampleChapterGoesOneLevelDown [

	<example>
	(self instanceDefault transformString:
		 (String cr join: #( '# Chapter' 'Some *text*,   kept as written.' '```' '# not a header' '```' '## Section' ))) inspect
]

{ #category : 'instances' }
MicHeaderLevelShifter class >> instanceDefault [

	<sampleInstance>
	^ self new
]

{ #category : 'visiting' }
MicHeaderLevelShifter >> visitHeader: aHeader [
	"Put each header one level down (# becomes ##). A header of level 6 stays as it is: Microdown has no level 7."

	aHeader level < 6 ifTrue: [ self replaceLineOf: aHeader using: [ :line | '#' , line ] ].
	super visitHeader: aHeader
]
