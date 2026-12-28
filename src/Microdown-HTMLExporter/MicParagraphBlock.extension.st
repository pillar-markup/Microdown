Extension { #name : 'MicParagraphBlock' }

{ #category : '*Microdown-HTMLExporter' }
MicParagraphBlock >> leavesAlone: aFigure [

	^ children noneSatisfy: [ :each | each isTextBesideFigure ]
]
