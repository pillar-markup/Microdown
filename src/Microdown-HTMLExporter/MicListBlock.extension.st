Extension { #name : 'MicListBlock' }

{ #category : '*Microdown-HTMLExporter' }
MicListBlock >> listItemText [
	"I just need the first children which contains the text, currently #text concatenates all children's text"
	
	^ self children first text
]

{ #category : '*Microdown-HTMLExporter' }
MicListBlock >> textBesideFigure [
	"I start on a line of my own, below the figure of my item."

	^ ''
]
