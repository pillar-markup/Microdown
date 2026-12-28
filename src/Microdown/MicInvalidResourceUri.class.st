"
I represent an address that `ZnUrl` cannot parse, for example `https://example.com/100%` or `http://localhost:port/x`.

I keep the text of the address as it is written: my `uri` is a string, not a `ZnUrl`. So one wrong address does not make the whole document fail, and a web browser can still try to open it.

```
(MicResourceReference fromUri: 'https://example.com/100%') fullName
>>> 'https://example.com/100%'
```
"
Class {
	#name : 'MicInvalidResourceUri',
	#superclass : 'MicUnknownResourceUri',
	#category : 'Microdown-Core',
	#package : 'Microdown',
	#tag : 'Core'
}

{ #category : 'accessing' }
MicInvalidResourceUri >> path [
	"The parts of my address are not known, so answer all of it"

	^ uri
]

{ #category : 'accessing' }
MicInvalidResourceUri >> uriString [

	^ uri
]
