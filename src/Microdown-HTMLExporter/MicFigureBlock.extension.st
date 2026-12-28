Extension { #name : 'MicFigureBlock' }

{ #category : '*Microdown-HTMLExporter' }
MicFigureBlock >> isLoneFigure [

	^ parent isNil or: [ parent leavesAlone: self ]
]

{ #category : '*Microdown-HTMLExporter' }
MicFigureBlock >> isTextBesideFigure [

	^ false
]
