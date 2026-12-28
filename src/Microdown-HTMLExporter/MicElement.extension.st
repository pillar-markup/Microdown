Extension { #name : 'MicElement' }

{ #category : '*Microdown-HTMLExporter' }
MicElement >> isLoneFigure [
	"Answer whether I am a figure with no text beside it, which HTML can hold in a figure element."

	^ false
]

{ #category : '*Microdown-HTMLExporter' }
MicElement >> isTextBesideFigure [
	"Answer whether a figure next to me is inside a sentence."

	^ true
]

{ #category : '*Microdown-HTMLExporter' }
MicElement >> leavesAlone: aFigure [
	"Answer whether aFigure, one of my children, has no text beside it and may be a figure element in HTML. Headers, links and formatted texts hold only text and images there."

	^ false
]
