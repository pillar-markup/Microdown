Extension { #name : 'MicTextBlock' }

{ #category : '*Microdown-HTMLExporter' }
MicTextBlock >> isTextBesideFigure [
	"The line end between two figures is no text."

	^ bodyString isAllSeparators not
]
