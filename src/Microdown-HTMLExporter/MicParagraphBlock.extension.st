Extension { #name : 'MicParagraphBlock' }

{ #category : '*Microdown-HTMLExporter' }
MicParagraphBlock >> leavesAlone: aFigure [

	^ self showOnlyFigures: children
]
