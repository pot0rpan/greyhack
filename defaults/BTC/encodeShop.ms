// Encrypted pass dumped by sniffer: H3I1PcA7Mexep21bzbE596xek8I1zb85

// Encode = function(p)
// 	p = p.values
// 	a = range(97,122)+range(48,57)+range(65,90)
// 	for i in range(0, (p.len/2)-1)
// 		p[2*i] = char(a[(a.indexOf(p[2*i].code)-p[2*i+1].code-1)%62])
// 	end for
// 	return p.join("")
// end function


//
// THIS WORKS
//
Decode = function(p)
	p = p.values
	a = range(97,122)+range(48,57)+range(65,90)
	for i in range(0, (p.len/2)-1)
		p[2*i] = char(a[(a.indexOf(p[2*i].code) + p[2*i+1].code+1)%62])
	end for
	return p.join("")
end function
//
//
//


Encode = function(p)
	p = p.values
	a = range(97,122)+range(48,57)+range(65,90)
	for i in range(0, (p.len/2)-1)
		p[2*i] = char(a[(a.indexOf(p[2*i].code) - p[2*i+1].code-1)%62])
	end for
	return p.join("")
end function

enc = "H3I1PcA7Mexep21bzbE596xek8I1zb85"
print(enc)
plain = Decode(enc)
print(plain)
encoded = Encode(plain)
print(encoded)
print(enc == encoded)