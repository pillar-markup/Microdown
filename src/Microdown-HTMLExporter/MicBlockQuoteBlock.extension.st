Extension { #name : 'MicBlockQuoteBlock' }

{ #category : '*Microdown-HTMLExporter' }
MicBlockQuoteBlock >> leavesAlone: aFigure [

	^ self showOnlyFigures: children
]
