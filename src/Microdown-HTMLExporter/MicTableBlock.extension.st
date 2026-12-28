Extension { #name : 'MicTableBlock' }

{ #category : '*Microdown-HTMLExporter' }
MicTableBlock >> leavesAlone: aFigure [
	"Only the cell of aFigure counts."

	^ rows anySatisfy: [ :row |
		  row anySatisfy: [ :cell | (cell includes: aFigure) and: [ cell noneSatisfy: [ :each | each isTextBesideFigure ] ] ] ]
]
