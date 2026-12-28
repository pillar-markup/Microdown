Extension { #name : 'MicElement' }

{ #category : '*Microdown-HTMLExporter' }
MicElement >> isLoneFigure [
	"Answer whether I am a figure with no text beside it, which HTML can hold in a figure element."

	^ false
]

{ #category : '*Microdown-HTMLExporter' }
MicElement >> leavesAlone: aFigure [
	"Answer whether aFigure, one of my children, has no text beside it and may be a figure element in HTML. Headers, links and formatted texts hold only text and images there."

	^ false
]

{ #category : '*Microdown-HTMLExporter' }
MicElement >> showOnlyFigures: elements [
	"Answer whether HTML shows no text for elements, which are next to each other. A comment is not shown, and it may be cut in several elements, as <!-- **a** -->."

	| texts |
	texts := (String streamContents: [ :stream | elements do: [ :each | stream << each textBesideFigure ] ]) readStream.
	[ texts atEnd ] whileFalse: [
		(texts upToAll: '<!--') isAllSeparators ifFalse: [ ^ false ].
		texts upToAll: '-->' ].
	^ true
]

{ #category : '*Microdown-HTMLExporter' }
MicElement >> textBesideFigure [
	"Answer the text that HTML shows for me next to a figure, empty when it shows none. Only whether there is one matters, so dots stand for any contents."

	^ '...'
]
