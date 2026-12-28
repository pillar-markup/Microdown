Extension { #name : 'MicBlockQuoteBlock' }

{ #category : '*Microdown-HTMLExporter' }
MicBlockQuoteBlock >> leavesAlone: aFigure [

	^ children noneSatisfy: [ :each | each isTextBesideFigure ]
]
