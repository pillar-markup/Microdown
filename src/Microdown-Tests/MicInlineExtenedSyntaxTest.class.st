Class {
	#name : 'MicInlineExtenedSyntaxTest',
	#superclass : 'TestCase',
	#category : 'Microdown-Tests-InlineParser',
	#package : 'Microdown-Tests',
	#tag : 'InlineParser'
}

{ #category : 'asserting' }
MicInlineExtenedSyntaxTest >> assert: aString linksTo: anAddress [
	"The text of aString has one link, to anAddress, and none of its characters is lost"

	| blocks links |
	blocks := MicInlineParser parse: aString.
	links := blocks select: [ :each | each class = MicLinkBlock ].
	self assert: (links collect: [ :each | each url ]) equals: { anAddress }.
	self assert: links first bodyString equals: anAddress.
	self assert: (String streamContents: [ :stream | blocks do: [ :each | stream nextPutAll: each bodyString ] ]) equals: aString
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testBoldAndItalicAlternatives [
	"MicInlineAlternativesDelimiter should add `__` as a bold delimiter and `*` as an italic delimiter"

	| doc |
	doc := MicInlineParser parse: '__aaaa__bbbb*cccc*'.
	self
		assert: doc first class equals: MicBoldFormatBlock;
		assert: doc first children first bodyString equals: 'aaaa'.
	self
		assert: doc third class equals: MicItalicFormatBlock;
		assert: doc third children first bodyString equals: 'cccc'
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp [
	"MicInlineHttpDelimiter recognizes `http://somewhere.org` as a link (and generates a link)"

	| doc |
	doc := MicInlineParser parse: 'http://somewhere.org'.
	self
		assert: doc first class equals: MicLinkBlock;
		assert: doc first children first bodyString
		equals: 'http://somewhere.org';
		assert: doc first url equals: 'http://somewhere.org'.
	"Also https"
	doc := MicInlineParser parse: 'https://somewhere.org'.
	self
		assert: doc first class equals: MicLinkBlock;
		assert: doc first children first bodyString
		equals: 'https://somewhere.org';
		assert: doc first url equals: 'https://somewhere.org'
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_Newline [
	"The closer of inline http is a blank (or tab, newline, etc)"

	| bold |
	bold := (MicInlineParser parse: '**http://somewhere.org
**') first children.
	self
		assert: bold first class equals: MicLinkBlock;
		assert: bold first children first bodyString
		equals: 'http://somewhere.org';
		assert: bold first url equals: 'http://somewhere.org';
		assert: bold second bodyString equals: String cr
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_angleBrackets [

	self assert: 'http://somewhere.org/he<lp' linksTo: 'http://somewhere.org/he'.
	self assert: '<http://somewhere.org/>.' linksTo: 'http://somewhere.org/'
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_endOfFormat [
	"The markup that follows the address closes the format"

	{
		('**http://some_where.org**' -> MicBoldFormatBlock).
		('_http://some_where.org_' -> MicItalicFormatBlock).
		('~http://some_where.org~' -> MicStrikeFormatBlock) } do: [ :each |
			| doc |
			doc := MicInlineParser parse: each key , ' after'.
			self assert: (doc collect: [ :block | block class ]) equals: {
				each value.
				MicTextBlock }.
			self assert: doc first children first url equals: 'http://some_where.org' ]
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_finalEntityReference [

	self assert: 'http://somewhere.org/?q=a&hl;' linksTo: 'http://somewhere.org/?q=a'.
	self assert: 'http://somewhere.org/?q=a&hl' linksTo: 'http://somewhere.org/?q=a&hl'.
	self assert: 'http://somewhere.org/?q=a&;' linksTo: 'http://somewhere.org/?q=a&'
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_finalMarkupOpensNoFormat [
	"The markup that ends an address can close a format, but it opens none"

	#( '*' '_' '~' '**' '__' ) do: [ :each |
		| doc |
		self assert: 'http://somewhere.org/a' , each , ' b' , each linksTo: 'http://somewhere.org/a'.
		doc := MicInlineParser parse: 'http://somewhere.org/a' , each , ' and ' , each , 'only' , each , ' that'.
		self assert: doc size equals: 4.
		self assert: doc first url equals: 'http://somewhere.org/a'.
		self assert: doc second bodyString equals: each , ' and '.
		self assert: doc third class equals: (MicInlineDelimiter at: each) blockClass.
		self assert: doc third bodyString equals: 'only'.
		self assert: doc fourth bodyString equals: ' that' ]
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_finalParenthesis [
	"A final parenthesis is in the address only when it closes one of the address"

	self assert: '(See https://github.com/pharo-graphics/Roassal)' linksTo: 'https://github.com/pharo-graphics/Roassal'.
	self assert: '(See https://github.com/pharo-graphics/Roassal).' linksTo: 'https://github.com/pharo-graphics/Roassal'.
	#( 'http://somewhere.org/a_(b)' 'http://somewhere.org/a_((b)_c)' 'http://somewhere.org/(a))+b' ) do: [ :each |
		self assert: each linksTo: each.
		self assert: each , '.' linksTo: each ].
	self assert: '(http://somewhere.org/a_(b))' linksTo: 'http://somewhere.org/a_(b)'.
	self assert: 'http://somewhere.org/a_(b)).)' linksTo: 'http://somewhere.org/a_(b)'
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_finalPunctuation [

	'?!.,:;*_~''"' do: [ :each |
		self assert: 'See http://somewhere.org/a.b' , each asString , ' there' linksTo: 'http://somewhere.org/a.b' ].
	self assert: '"http://somewhere.org/?one=1,2;three"...' linksTo: 'http://somewhere.org/?one=1,2;three'
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_inBold [
	"The closer of inline http is a blank (or tab, newline, etc)"

	| bold |
	bold := (MicInlineParser parse: '**http://somewhere.org **') first
		        children.
	self
		assert: bold first class equals: MicLinkBlock;
		assert: bold first children first bodyString
		equals: 'http://somewhere.org';
		assert: bold first url equals: 'http://somewhere.org';
		assert: bold second bodyString equals: ' '
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_inContext [
	"The closer of inline http is a blank (or tab, newline, etc)"

	| doc |
	doc := MicInlineParser parse: 'aa http://somewhere.org bb'.
	self
		assert: doc second class equals: MicLinkBlock;
		assert: doc second children first bodyString
		equals: 'http://somewhere.org';
		assert: doc second url equals: 'http://somewhere.org'
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_inItalic [
	"The closer of inline http is a blank (or tab, newline, etc)"

	| bold |
	bold := (MicInlineParser parse: '_http://some_where.org _') first
		        children.
	self
		assert: bold first class equals: MicLinkBlock;
		assert: bold first children first bodyString
		equals: 'http://some_where.org';
		assert: bold first url equals: 'http://some_where.org';
		assert: bold second bodyString equals: ' '
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_inLinkAndFigure [
	"The address in the parentheses of a link or of a figure is the one that is written"

	#( '[See http://somewhere.org.](http://pharo.org/a.)' '![See http://somewhere.org.](http://pharo.org/a.)' ) do: [ :each |
		| doc |
		doc := MicInlineParser parse: each.
		self assert: doc size equals: 1.
		self assert: doc first url equals: 'http://pharo.org/a.'.
		self assert: doc first bodyString equals: 'See http://somewhere.org.' ]
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_tab [
	"The closer of inline http is a blank (or tab, newline, etc)"

	| bold |
	bold := (MicInlineParser parse:
		         '**http://somewhere.org' , String tab , '**') first
		        children.
	self
		assert: bold first class equals: MicLinkBlock;
		assert: bold first children first bodyString
		equals: 'http://somewhere.org';
		assert: bold first url equals: 'http://somewhere.org';
		assert: bold second bodyString equals: String tab
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_tabAndNewline [
	"The closer of inline http is a blank (or tab, newline, etc)"

	| doc |
	doc := MicInlineParser parse: 'http://somewhere.org'.
	self
		assert: doc first class equals: MicLinkBlock;
		assert: doc first children first bodyString
		equals: 'http://somewhere.org';
		assert: doc first url equals: 'http://somewhere.org'.
	"Also https"
	doc := MicInlineParser parse: 'https://somewhere.org'.
	self
		assert: doc first class equals: MicLinkBlock;
		assert: doc first children first bodyString
		equals: 'https://somewhere.org';
		assert: doc first url equals: 'https://somewhere.org'
]

{ #category : 'tests' }
MicInlineExtenedSyntaxTest >> testInlineHttp_withoutAddress [

	#( 'http://' 'http://...' '(http://)' 'http://&lt;' ) do: [ :each |
		| doc |
		doc := MicInlineParser parse: each.
		self assert: (doc collect: [ :block | block class ]) equals: { MicTextBlock }.
		self assert: doc first bodyString equals: each ]
]
