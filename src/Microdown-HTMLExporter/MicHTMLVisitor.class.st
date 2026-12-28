"
A first version of an HTML writer. 
We should rewrite it once the templatedWriter is working.
"
Class {
	#name : 'MicHTMLVisitor',
	#superclass : 'MicrodownVisitor',
	#instVars : [
		'canvas',
		'configuration',
		'ignoresMetaData'
	],
	#category : 'Microdown-HTMLExporter-Visitor',
	#package : 'Microdown-HTMLExporter',
	#tag : 'Visitor'
}

{ #category : 'converting' }
MicHTMLVisitor class >> asHTMLDocument: aMicrodownString [
	"Answer a <String> formatted as HTML with UTF-8 encoding from aMicrodownString as input"

	^ self new convertMicStringToDoc: aMicrodownString
]

{ #category : 'converting' }
MicHTMLVisitor class >> asHTMLString: aMicrodownString [
	"Answer a <String> formatted as HTML from aMicrodownString as input"

	^ self new convertMicString: aMicrodownString
]

{ #category : 'converting' }
MicHTMLVisitor class >> asHTMLString: aMicrodownString configuration: aMicHTMLConfiguration [
	"Answer a <String> formatted as HTML from aMicrodownString as input"

	^ self new 
		configuration: aMicHTMLConfiguration;
		convertMicString: aMicrodownString
]

{ #category : 'examples' }
MicHTMLVisitor class >> exampleHTMLDocument [

	<example>
	^ (Microdown asHTMLDocument: self sampleMicrodownText) inspect
]

{ #category : 'examples' }
MicHTMLVisitor class >> exampleHTMLDocumentWithFigure [
	<example>
	
	^ (Microdown asHTMLDocument: '![AltText](my_directory/image.png label=42&width=90)') inspect.
]

{ #category : 'examples' }
MicHTMLVisitor class >> exampleHTMLDocumentWithLink [
	<example>
	
	^ (Microdown asHTMLDocument: '[Pharo Website](http://pharo.org target=blank&rel=bookmark)') inspect.
]

{ #category : 'examples' }
MicHTMLVisitor class >> exampleHTMLString [

	<example>
	^ (Microdown asHTMLString: self sampleMicrodownText) inspect
]

{ #category : 'examples' }
MicHTMLVisitor class >> exampleHTMLStringWithLink [
	<example>
	
	^ (Microdown asHTMLString: '[Pharo Website](http://pharo.org target=_blank&rel=bookmark)') inspect.
]

{ #category : 'private - demo' }
MicHTMLVisitor class >> sampleMicrodownText [
	"A short Microdown document with the main kinds of elements, used by the examples."

	^ '# A sample document

A paragraph with **bold**, _italic_, `monospace` and a [link](http://pharo.org).

## Lists and code

- one
- two

1. first
2. second

```language=Smalltalk
3 + 4
```

| Name | Value |
| --- | --- |
| a | 1 |

> A quote.'
]

{ #category : 'converting' }
MicHTMLVisitor class >> serializeToHTMLDoc: aMicrodownString [
	"Serialize aMicrodownString <String> to a HTML file with default for output name, directory and CSS"

	self
		serializeToHTMLDoc: aMicrodownString
		withStyle: MicCSSProvider defaultFramework
]

{ #category : 'converting' }
MicHTMLVisitor class >> serializeToHTMLDoc: aMicrodownString withStyle: aStyleName [
	"Serialize aMicrodownString <String> to a HTML file with CSS style named aStyleName and default for output directory and file name"

	MicHTMLDocument new
		addCSSNamed: aStyleName;
		fromMicrodown: aMicrodownString;
		writeToFile

]

{ #category : 'accessing' }
MicHTMLVisitor class >> writerName [
	"The name Pillar finds me by (htmlWriter in pillar.conf): the plain HTML writer. michtml is MicBookHTMLVisitor, which also shows the numbers of a book."

	^ #micbasichtml
]

{ #category : 'initialization' }
MicHTMLVisitor >> canvasClass [

	^ MicHTMLCanvas
]

{ #category : 'accessing' }
MicHTMLVisitor >> configuration [

	^ configuration
		ifNil: [ configuration := MicHTMLConfiguration new ]
]

{ #category : 'accessing' }
MicHTMLVisitor >> configuration: anObject [

	configuration := anObject
]

{ #category : 'accessing' }
MicHTMLVisitor >> contents [ 
	"Answer a <String> of HTML formatted receiver's canvas"

	^ canvas contents
]

{ #category : 'converting' }
MicHTMLVisitor >> convertMicFile: aFilename [

	| fileRef |

	fileRef := aFilename asFileReference.
	self visit: (Microdown parse: fileRef contents).
	(fileRef parent / (fileRef basenameWithoutExtension: 'md') , 'html') asFileReference 
		writeStreamDo: [ : writeStream | writeStream nextPutAll: self contents ]
]

{ #category : 'converting' }
MicHTMLVisitor >> convertMicString: aMicString [
	"Answer a <String> representing the HTML equivalent of Microdown formatted aMicString "

	self visit: (Microdown parse: aMicString).
	^ self contents
]

{ #category : 'converting' }
MicHTMLVisitor >> convertMicStringToDoc: aMicString [
	"Answer a <String> representing the HTML equivalent of Microdown formatted aMicString "

	self visit: (Microdown parse: aMicString).
	^ MicHTMLDocument new
		configuration: self configuration;
		writeDocument: self contents;
		contents
]

{ #category : 'initialization' }
MicHTMLVisitor >> crAsNewLine [ 
	canvas crAsNewLine
]

{ #category : 'initialization' }
MicHTMLVisitor >> crlfAsNewLine [ 
	canvas crlfAsNewLine
]

{ #category : 'accessing' }
MicHTMLVisitor >> doNotIgnoreMetaData [
	ignoresMetaData := false
]

{ #category : 'escaping' }
MicHTMLVisitor >> escaped: aString [
	"Answer aString with the characters that HTML reads as markup written as entities, so that code is shown as written. Text outside code is not escaped: as in GitHub Markdown, it may hold raw HTML."

	^ ((aString copyReplaceAll: '&' with: '&amp;')
		   copyReplaceAll: '<'
		   with: '&lt;') copyReplaceAll: '>' with: '&gt;'
]

{ #category : 'accessing' }
MicHTMLVisitor >> folderName [
	^ #html
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> hasFigureTemplate [

	^ false
]

{ #category : 'visiting' }
MicHTMLVisitor >> hasLoneFigure: anElement writtenBy: aVisitor [
	"Answer whether aVisitor (myself or a templated writer) writes a figure element among the children of anElement. A template of figures may write anything, so what is around its result stays as it is."

	^ aVisitor hasFigureTemplate not and: [
		  anElement children anySatisfy: [ :each | each isLoneFigure ] ]
]

{ #category : 'visiting' }
MicHTMLVisitor >> headerTagOf: aHeader [
	"Answer the tag of aHeader (h1, h2...), with the id of aHeader when it has one (its #id property, given by MicHeaderIdentifier>>#identify:)."

	| tag |
	tag := canvas tag name: 'h' , aHeader level asString.
	(aHeader propertyAt: #id ifAbsent: [ nil ]) ifNotNil: [ :id |
		tag parameterAt: 'id' put: id ].
	^ tag
]

{ #category : 'accessing' }
MicHTMLVisitor >> ignoreMetaData [
	ignoresMetaData := true
]

{ #category : 'initialization' }
MicHTMLVisitor >> initialize [

	| stream |
	super initialize.
	stream := MicOutputStream new setStream:
		          (WriteStream on: String empty).
	canvas := self canvasClass on: stream.
	ignoresMetaData := true.
]

{ #category : 'initialization' }
MicHTMLVisitor >> lfAsNewLine [ 
	canvas lfAsNewLine
]

{ #category : 'accessing' }
MicHTMLVisitor >> mainDocumentTemplateName [
	
	^ 'template'
]

{ #category : 'visiting - list' }
MicHTMLVisitor >> metaDataFromAssociations: aDictionary [
	"Write the receiver's metadata from aDictionary"

	aDictionary associationsDo: [ : metadataAssociation |
		self configuration writeFromMetadataAssociation: metadataAssociation ].

]

{ #category : 'defaults' }
MicHTMLVisitor >> minQuoteThreshold [
	"Answer a <Number> which is the number of characters used as the limit between short and long quotations"
	
	^ 50
]

{ #category : 'initialization' }
MicHTMLVisitor >> stream: aStream [

	| stream |
	stream := MicOutputStream new setStream: aStream.
	canvas := self canvasClass on: stream
]

{ #category : 'visiting' }
MicHTMLVisitor >> tag: aTagName identifiedBy: anElement [
	"Answer a new tag named aTagName, with the anchor of anElement (a figure or a code block) as id when it has one, so that references to this anchor reach it."

	| tag |
	tag := canvas tag name: aTagName.
	anElement anchor ifNotNil: [ :anchor |
		tag parameterAt: 'id' put: anchor ].
	^ tag
]

{ #category : 'templating' }
MicHTMLVisitor >> templateForConfiguration: aConfiguration [
   "Probably used by pillar."

	| inputFile templateName |
	configuration := aConfiguration.
	inputFile := configuration inputFile.
	
	(configuration hasProperty: #mainDocument)
		ifFalse: [ ^ configuration 
						propertyAt: self mainDocumentTemplateName 
						ifAbsent: [ 'main.mustache' ] ].
	
	
	self flag: #revisitThis.
	"This logic looks a bit heavy at the minimum we should document it"
	
	templateName := inputFile fullName
		= ((configuration baseDirectory resolve: configuration mainDocument) , 'pillar') fullName
		ifTrue: [ self mainDocumentTemplateName ]
		ifFalse: [ self chapterTemplateName ].
		
	^ configuration propertyAt: templateName
]

{ #category : 'initialization' }
MicHTMLVisitor >> usedNewLine [
	"Return the encoded new line. Useful for tests."
	
	^ canvas stream usedNewLine
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitAnchor: anAnchor [
	"Target could be any tag, h1, h2, a, etc., it is only a placeholder for a hyperlink"

	canvas tag
		name: 'a';
		parameterAt: 'id' put: anAnchor label;
		with: String empty

]

{ #category : 'visiting - inline elements' }
MicHTMLVisitor >> visitAnchorReference: anAnchor [
	"Link to the anchor: in its page when anAnchor was given one (its #page property, see MicPageReferenceResolver), else in the current page."

	canvas tag
		name: 'a';
		parameterAt: 'href' put: (String streamContents: [ :stream |
						 stream << (anAnchor propertyAt: #page ifAbsent: [ '' ]) << '#'
						 << anAnchor bodyString ]);
		with: anAnchor bodyString
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitAnnotated: anAnnotatedParagraph [

	canvas newLine.
	canvas tag
		name: 'q';
		parameterAt: 'id' put: anAnnotatedParagraph label;
		with: [ super visitAnnotated: anAnnotatedParagraph ].
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitAnnotated: anAnnotatedParagraph from: templated [
	"Write anAnnotatedParagraph for a templated writer that has no template for it: its children go back to the templated writer."

	canvas newLine.
	canvas tag
		name: 'q';
		parameterAt: 'id' put: anAnnotatedParagraph label;
		with: [ templated visitChildrenOf: anAnnotatedParagraph ]
]

{ #category : 'visiting - inline elements' }
MicHTMLVisitor >> visitBold: aBoldText [

	canvas tag
		name: 'strong';
		with: [ super visitBold: aBoldText ]
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitBold: aBoldText from: templated [

	canvas tag
		name: 'strong';
		with: [ templated visitChildrenOf:aBoldText ]
]

{ #category : 'visiting - extensions' }
MicHTMLVisitor >> visitCitation: aCitation [

	canvas tag
		name: 'cite';
		with: aCitation ref.

]

{ #category : 'visiting' }
MicHTMLVisitor >> visitCode: aCodeBlock [

	canvas newLine.
	(self tag: 'pre' identifiedBy: aCodeBlock) with: [
			| code |
			code := canvas tag
				        name: 'code';
				        yourself.
			"language := self languageForScript: aCodeBlock.
			language isSyntaxHighlightingPossible ifTrue: [ 
			code parameterAt: 'class' put: language printString ]."
			code with: [ canvas lines: (self escaped: aCodeBlock body) ] ].
	"canvas tag
				name: 'figcaption';
				with: [ 
					aCodeBlock hasLabel ifTrue: [ 
							self createAnchorWith: aCodeBlock label.
							self writeCounterForScript: aCodeBlock ].
					aCodeBlock hasCaption ifTrue: [ 
							self visitAll: aCodeBlock caption children ] ]"
	canvas newLine
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitColumn: aMicColumnsBlock [ 
	"??"
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitColumns: aMicColumnsBlock [ 
	"??"
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitEnvironment: anEnvironment from: templated [
	"Write anEnvironment for a templated writer that has no template for it: HTML has no markup for it, so only its children are written, by the templated writer."

	templated visitChildrenOf: anEnvironment
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitFigCaption: aFigCaptionBlock [

	self visitFigCaption: aFigCaptionBlock from: self
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitFigCaption: aFigCaptionBlock from: aVisitor [
	"Write the caption tag of aFigCaptionBlock; aVisitor writes its children."

	canvas tag
		name: 'figcaption';
		with: [ aVisitor visitChildrenOf: aFigCaptionBlock ]
]

{ #category : 'visiting - inline elements' }
MicHTMLVisitor >> visitFigure: aFigure [
	"Write mark up elements related with photo in the receiver's canvas"

	self visitFigure: aFigure from: self
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitFigure: aFigure from: templated [
	"Write aFigure for a visitor (myself or a templated writer that has no template for it), which writes the children of its caption.
	A figure inside a sentence is its image alone: a p element ends where a figure element starts, so a figure element would cut the sentence in two paragraphs. Its caption is then the alternate text."

	aFigure isLoneFigure ifFalse: [
		^ self writeImg: aFigure on: (self tag: 'img' identifiedBy: aFigure) ].
	(self tag: 'figure' identifiedBy: aFigure) with: [
		self visitImg: aFigure.
		self visitFigCaption: aFigure from: templated ]
]

{ #category : 'visiting - html extensions' }
MicHTMLVisitor >> visitHTMLTagParagraph: anHTMLTagParagraph [

	self visitHTMLTagParagraph: anHTMLTagParagraph from: self
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitHTMLTagParagraph: anHTMLTagParagraph from: aVisitor [
	"Write the tag of anHTMLTagParagraph; aVisitor (myself or a templated writer without a template for it) writes its children."

	canvas
		newLine;
		raw: '<' , anHTMLTagParagraph label.
	anHTMLTagParagraph hasArguments ifTrue: [
			canvas
				space;
				raw: anHTMLTagParagraph argumentString ].
	canvas raw: '>'.
	aVisitor visitChildrenOf: anHTMLTagParagraph.
	canvas
		newLine;
		raw: anHTMLTagParagraph lineStopMarkup
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitHeader: aHeader [

	canvas newLine.
	(self headerTagOf: aHeader) with: [ self visitChildrenOf: aHeader ]
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitHeader: aHeader from: templated [
	"Write aHeader for a templated writer that has no template for it: its children go back to the templated writer."

	canvas newLine.
	(self headerTagOf: aHeader) with: [
		templated visitChildrenOf: aHeader ]
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitHorizontalLine: aHorizontalLine [

	canvas tag
		name: 'hr';
		with: ''
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitImg: aMicFigureBlock [
	"Write the image tag of aMicFigureBlock in the receiver's canvas."

	self writeImg: aMicFigureBlock on: (canvas tag name: 'img')
]

{ #category : 'visiting - html extensions' }
MicHTMLVisitor >> visitInlineSpace: anInlineSpace [
	"<br> in Microdown is an explicit line break."

	canvas nextPutAll: '<br>'
]

{ #category : 'visiting - inline elements' }
MicHTMLVisitor >> visitItalic: aItalicText [

	canvas tag
		name: 'i';
		with: [ super visitItalic: aItalicText ]
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitItalic: anItalic from: templated [
	"Write anItalic for a templated writer that has no template for it: its children go back to the templated writer."

	canvas tag
		name: 'i';
		with: [ templated visitChildrenOf: anItalic ]
]

{ #category : 'visiting - inline elements' }
MicHTMLVisitor >> visitLink: aLink [
	"Write markup hyperlink, which is used to link from one page to another"

	canvas tag
		name: 'a';
		parameterAt: 'target' put: self configuration targetAttribute;
		parameterAt: 'href' put: aLink referencePath;
		addArguments: aLink;
		with: [ self visitChildrenOf: aLink ]

]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitLink: aLink from: templated [ 
	"Write markup hyperlink, which is used to link from one page to another"

	canvas tag
		name: 'a';
		parameterAt: 'target' put: self configuration targetAttribute;
		parameterAt: 'href' put: aLink referencePath;
		addArguments: aLink;
		with: [ templated visitChildrenOf: aLink ]

]

{ #category : 'visiting - list' }
MicHTMLVisitor >> visitListItem: anItem [
	"A task item (- [ ] or - [x]) starts with a disabled checkbox, as GitHub Markdown writes it."

	anItem isTask ifTrue: [
			canvas nextPutAll: (anItem isChecked
					 ifTrue: [ '<input type="checkbox" disabled checked> ' ]
					 ifFalse: [ '<input type="checkbox" disabled> ' ]) ].
	canvas raw: [ super visitListItem: anItem ]
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitListItem: anItem from: templated [
	"Write anItem for a templated writer that has no template for it: its children go back to the templated writer."

	templated visitChildrenOf: anItem
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitMath: anObject [

	"<script src=""https://polyfill.io/v3/polyfill.min.js?features=es6""></script>
<script id=""MathJax-script"" async src=""https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js""></script>"

]

{ #category : 'visiting' }
MicHTMLVisitor >> visitMetaData: aMetaData [

	ignoresMetaData ifTrue: [ 
	self metaDataFromAssociations: aMetaData body.
	super visitMetaData: aMetaData ]
]

{ #category : 'visiting - inline elements' }
MicHTMLVisitor >> visitMonospace: aMonospace [

	canvas tag
		name: 'code';
		with: [ canvas nextPutAll: (self escaped: aMonospace bodyString) ]
]

{ #category : 'visiting - list' }
MicHTMLVisitor >> visitOrderedList: anUnorderedList [

	canvas newLine.
	canvas tag
		name: 'ol';
		with: [ 
			canvas newLine. 
			super visitOrderedList: anUnorderedList  ]
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitOrderedList: anOrderedList from: templated [
	"Write anOrderedList for a templated writer that has no template for it: the templated writer writes the contents of its items."

	canvas newLine.
	canvas tag
		name: 'ol';
		with: [
				canvas newLine.
				anOrderedList children do: [ :each | self writeListItem: each from: templated ] ]
]

{ #category : 'visiting - list' }
MicHTMLVisitor >> visitOrderedListItem: anOrderedListItem [
	"This is not really nice because we cannot have some other entities in the list. But when we are going over an item this is important to know its parent to support for example contextual generation."
	
	canvas tag
		name: 'li';
		with: [ super visitOrderedListItem: anOrderedListItem ].
	canvas newLine.

]

{ #category : 'visiting' }
MicHTMLVisitor >> visitParagraph: aParagraph [

	self visitParagraph: aParagraph from: self
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitParagraph: aParagraph from: templated [ 
	"A p element cannot hold a figure element, so figures without text beside them are written without it."

	canvas newLine.
	(self hasLoneFigure: aParagraph writtenBy: templated)
		ifTrue: [ templated visitChildrenOf: aParagraph ]
		ifFalse: [
			canvas tag
				name: 'p';
				with: [ templated visitChildrenOf: aParagraph ] ].
	canvas newLine.
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitQuote: aQuote [

	self visitQuote: aQuote from: self
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitQuote: aQuote from: templated [
	"If the quote text size exceeds a minimum threshold, use blockquote which is appropriate for long quotations. A q element holds only text and images, so a figure element needs blockquote too."

	| tagName |
	tagName := (aQuote text size > self minQuoteThreshold or: [
		            self hasLoneFigure: aQuote writtenBy: templated ])
		           ifTrue: [ 'blockquote' ]
		           ifFalse: [ 'q' ].
	canvas tag
		name: tagName;
		with: [ templated visitChildrenOf: aQuote ]
]

{ #category : 'visiting - html extensions' }
MicHTMLVisitor >> visitRaw: aMicRaw [
	"Raw should be raw and it should NOT go the next line or whatever"
	"Pay attention aMicRaw is not a paragraph but an inline element."
	
	canvas raw: aMicRaw bodyString
]

{ #category : 'visiting - html extensions' }
MicHTMLVisitor >> visitRawParagraph: aParagraph [
	
	canvas raw: aParagraph body
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitRoot: aRoot from: templated [
	
	^ templated visitChildrenOf: aRoot
]

{ #category : 'visiting - inline elements' }
MicHTMLVisitor >> visitStrike: aStrike [

	canvas tag
		name: 'strike';
		with: [ super visitStrike: aStrike ]
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitStrike: aStrike from: templated [
	"Write aStrike for a templated writer that has no template for it: its children go back to the templated writer."

	canvas tag
		name: 'strike';
		with: [ templated visitChildrenOf: aStrike ]
]

{ #category : 'visiting' }
MicHTMLVisitor >> visitTable: aTable [

	canvas newLine.
	canvas tag
		name: 'table';
		with: [ 
			canvas newLine.
			self visitTableRows: aTable ]
]

{ #category : 'writing' }
MicHTMLVisitor >> visitTableHeaders: header [

	self visitTableRow: header withTag: 'th'.
		
]

{ #category : 'writing' }
MicHTMLVisitor >> visitTableRow: row [

	self visitTableRow: row withTag: 'td'
]

{ #category : 'writing' }
MicHTMLVisitor >> visitTableRow: row withTag: aString [
	"Private - Generalized visiting row to handle both table header and table row (td)"

	canvas tag
		name: 'tr';
		with: [ 
			row do: [ : cell |
				canvas tag 
					name: aString; 
					with: [ self visitAll: cell ] ] ].
	canvas newLine			
]

{ #category : 'writing' }
MicHTMLVisitor >> visitTableRows: aTable [

	| remainingRows |

	aTable hasHeader
		ifTrue: [ 
			self visitTableHeaders: aTable rows first. 
			remainingRows := aTable rows allButFirst  ] 
		ifFalse: [ remainingRows := aTable rows ].

	remainingRows do: [ : row | self visitTableRow: row ]
]

{ #category : 'visiting - inline elements' }
MicHTMLVisitor >> visitText: aText [
	"Write the text of a paragraph. A new line inside a paragraph is a soft break, as in Markdown: it is written as a new line, which browsers show as a space. Only <br> (visitInlineSpace:) breaks a line."

	((aText text copyReplaceAll: String crlf with: String cr)
		 copyReplaceAll: String lf
		 with: String cr) do: [ :each |
			each = Character cr
				ifTrue: [ canvas newLine ]
				ifFalse: [ canvas nextPut: each ] ]
]

{ #category : 'visiting - list' }
MicHTMLVisitor >> visitUnorderedList: anUnorderedList [

	canvas newLine.
	canvas tag
		name: 'ul';
		with: [ 
			canvas newLine. 
			super visitUnorderedList: anUnorderedList  ]
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> visitUnorderedList: anUnorderedList from: templated [
	"Write anUnorderedList for a templated writer that has no template for it: the templated writer writes the contents of its items."

	canvas newLine.
	canvas tag
		name: 'ul';
		with: [
				canvas newLine.
				anUnorderedList children do: [ :each | self writeListItem: each from: templated ] ]
]

{ #category : 'visiting - list' }
MicHTMLVisitor >> visitUnorderedListItem: anUnorderedListItem [
	
	canvas tag
		name: 'li';
		with: [ super visitUnorderedListItem: anUnorderedListItem ].
	canvas newLine.

]

{ #category : 'writing' }
MicHTMLVisitor >> write: aMicElement [
	"for now for integration with Pillar."
	
	self visit: aMicElement.
	^ self contents
]

{ #category : 'visiting' }
MicHTMLVisitor >> writeCounter: aCounter [

	"Write on the canvas the string representation of ==aCounter=="

	^ aCounter elements
		  do: [ :each | self writeCounterElement: each ]
		  separatedBy: [ self writeCounterElementSeparator ]
]

{ #category : 'visiting' }
MicHTMLVisitor >> writeCounterDefinitionSeparator [

	canvas nextPutAll: '. '
]

{ #category : 'visiting' }
MicHTMLVisitor >> writeCounterElement: aCounterElement [

	canvas nextPutAll: aCounterElement asString
]

{ #category : 'visiting' }
MicHTMLVisitor >> writeCounterElementSeparator [

	self shouldBeImplemented
]

{ #category : 'visiting' }
MicHTMLVisitor >> writeCounterForScript: aScript [

	aScript counter isValidCounter ifFalse: [ ^ self ].
	self writeCounter: aScript counter.
	self writeCounterDefinitionSeparator
]

{ #category : 'visiting' }
MicHTMLVisitor >> writeImg: aFigure on: aTag [
	"Write aFigure on aTag, an img tag, which has no contents and no end tag.
	Mandatory attributes:
		src - Specifies the path to the image
		alt - Specifies an alternate text for the image, if the image for some reason cannot be displayed. A quote of the caption would end the attribute, so it is written as an entity."

	aTag
		parameterAt: 'src' put: aFigure reference path;
		parameterAt: 'alt' put: (aFigure altText copyReplaceAll: '"' with: '&quot;');
		addArguments: aFigure;
		close
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> writeListItem: anItem from: templated [
	"Write the li tag of anItem; the templated writer writes its contents, with the list item template if there is one."

	canvas tag
		name: 'li';
		with: [ templated visitEach: anItem ].
	canvas newLine
]

{ #category : 'templating ping pong' }
MicHTMLVisitor >> writeTemplatedText: aString [
	"Write aString, the result of a template applied by a templated writer, as is: its line ends are not turned into breaks."

	canvas raw: aString
]
