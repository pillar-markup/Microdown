"
I implement the inline use of `https://somewhere.com` as a link directly in Microdown.
I am recognized by `http[s]://` followed by characters that are neither a whitespace nor one of `]`, `<` and `>`.

The punctuation that ends an address is no part of it, as in the [autolinks of GitHub](https://github.github.com/gfm/#autolinks-extension-).
A final `)` is part of the address only when it closes a `(` of the address:

```
(See https://en.wikipedia.org/wiki/Matching_(graph_theory)).
```

is a link to `https://en.wikipedia.org/wiki/Matching_(graph_theory)`, and `).` is the text after it.
For the same reason I can end a format, as in `**https://somewhere.org**`.
"
Class {
	#name : 'MicInlineHttpDelimiter',
	#superclass : 'MicInlineDelimiter',
	#pools : [
		'MicSharedPool'
	],
	#category : 'Microdown-InlineParser',
	#package : 'Microdown',
	#tag : 'InlineParser'
}

{ #category : 'initialization' }
MicInlineHttpDelimiter class >> initializeDelimiters [
	self new addMe.
	
]

{ #category : 'accessing' }
MicInlineHttpDelimiter >> blockClass [
	^ MicInlineHttpBlock
]

{ #category : 'accessing' }
MicInlineHttpDelimiter >> closer [
	^ String space
]

{ #category : 'accessing' }
MicInlineHttpDelimiter >> finalPunctuation [
	"The characters that are no part of an address when they end it"

	^ '?!.,:;*_~''"'
]

{ #category : 'testing' }
MicInlineHttpDelimiter >> isRawkind [
	"I am an opener whose resulting nodes body is not further parsed"
	^ true
]

{ #category : 'accessing' }
MicInlineHttpDelimiter >> markup [
	^ 'http'
]

{ #category : 'accessing' }
MicInlineHttpDelimiter >> markupAsRegex [
	"We end the link if we find a character that is a whitespace, $<, $> OR a $]. $] should be valid in links but it causes conflicts with the closing bracket of the body of link syntax with the way microdown is coded. Thus, this is a hack to limit the impact of this conflict. We prefer to be able to parse things such as: `[http://mylink.fr](http://mylink.fr)` than matching links containing a $].
	The first character is none that `ownPartOf:` removes, so that an address never becomes empty."

	^ 'http(s)?\://[^]\s<>)&' , self finalPunctuation , '][^]\s<>]*'
]

{ #category : 'parsing' }
MicInlineHttpDelimiter >> ownPartOf: aString [
	"I follow the autolinks of GitHub, see https://github.github.com/gfm/#autolinks-extension-
	The final punctuation is no part of the address. The same holds for a final entity reference such as `&lt;`, and for a final `)` when the address has more `)` than `(`."

	| end unopened last |
	end := aString size.
	unopened := (aString occurrencesOf: $)) - (aString occurrencesOf: $().
	[
		last := aString at: end.
		last = $)
			ifTrue: [ unopened > 0 ]
			ifFalse: [ self finalPunctuation includes: last ] ] whileTrue: [
			last = $) ifTrue: [ unopened := unopened - 1 ].
			last = $; ifTrue: [ end := self startOfEntityReferenceIn: aString endingAt: end ].
			end := end - 1 ].
	^ aString first: end
]

{ #category : 'parsing' }
MicInlineHttpDelimiter >> startOfEntityReferenceIn: aString endingAt: end [
	"Answer the index of the $& when an entity reference such as `&lt;` ends at end, else answer end"

	| start |
	start := end - 1.
	[ (aString at: start) isAlphaNumeric ] whileTrue: [ start := start - 1 ].
	^ ((aString at: start) = $& and: [ start < (end - 1) ])
		  ifTrue: [ start ]
		  ifFalse: [ end ]
]
