// By Sp0re#2146

Base64 = {}

Base64._alph = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
Base64._Ox3f = 63
Base64._Oxff = 255

Base64._band = function(x, y) 
  return bitwise("&", x, y) 
end function
Base64._bshl = function(x, y)
  return bitwise("<<", x, y)
end function
Base64._bushr = function(x, y)
  return bitwise(">>>", x, y)
end function

Base64._encode = function(inp)
  i = 0
  b64e = ""
  p = ""
  c = inp.len % 3
  if c > 0 then
    for _ in range(1, c - 1)
      p = p + "="
      inp.push(0)
    end for
  end if
  while i < inp.len - 1
    n = self._bshl(inp[i], 16) + self._bshl(inp[i + 1], 8) + inp[i + 2]
    n = [self._band(self._bushr(n, 18), self._Ox3f), self._band(self._bushr(n, 12), self._Ox3f), self._band(self._bushr(n, 6), self._Ox3f), self._band(n, self._Ox3f)]
    b64e = b64e + self._alph[n[0]] + self._alph[n[1]] + self._alph[n[2]] + self._alph[n[3]]
    i = i + 3
  end while
  return b64e[:b64e.len - p.len] + p
end function

Base64._decode = function(inp)
  b64d = []
  p = ""
  for i in range(inp.len - 2, inp.len - 1)
    if inp[i] == "=" then p = p + "A"
  end for
  inp = inp[:inp.len - p.len] + p
  i = 0
  while i < inp.len
    n = self._bshl(self._alph.indexOf(inp[i]), 18) + self._bshl(self._alph.indexOf(inp[i + 1]), 12) + self._bshl(self._alph.indexOf(inp[i + 2]), 6) + self._alph.indexOf(inp[i + 3])
    b64d = b64d + [self._band(self._bushr(n, 16), self._Oxff), self._band(self._bushr(n, 8), self._Oxff), self._band(n, self._Oxff)]
    i = i + 4
  end while    
  return b64d[:b64d.len - p.len]
end function

Base64.encode = function(plainStr)
  arr = []
  for c in plainStr
    arr.push(c.code)
  end for
  return self._encode(arr)
end function

Base64.decode = function(encStr)
  dec = self._decode(encStr)
  plain = ""
  for i in dec
    plain = plain + char(i)
  end for
  return plain
end function

Base64.encodeURL = function(plainStr)
  // https://tools.ietf.org/html/rfc7515#appendix-C
  return self.encode(plainStr).split("=")[0].replace("+", "-").replace("/", "_")
end function

Base64.decodeURL = function(encStr)
  // https://tools.ietf.org/html/rfc7515#appendix-C
  str = encStr.replace("-", "+").replace("_", "/")
  padLen = str.len % 4
  if padLen == 3 then
    str = str + "="
  else if padLen == 2 then
    str = str + "=="
  else if padLen == 1 then
    return null
  end if
  return self.decode(str)
end function


// Usage
// enc = Base64.encode(params.join(" "))
// encUrl = Base64.encodeURL(params.join(" "))

// print("b64 encoded: " + enc)
// print("b64 URL encoded: " + encUrl)

// plain = Base64.decode(enc)
// plainUrl = Base64.decodeURL(encUrl)

// print("b64 decoded: " + plain)
// print("b64 URL decoded: " + plainUrl)
