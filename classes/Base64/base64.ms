// By Sp0re#2146

band = function(x, y) 
  return bitwise("&", x, y) 
end function
bshl = function(x, y)
  return bitwise("<<", x, y)
end function
bushr = function(x, y)
  return bitwise(">>>", x, y)
end function

alph = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
Ox3f = 63
Oxff = 255

_encode = function(inp)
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
    n = bshl(inp[i], 16) + bshl(inp[i + 1], 8) + inp[i + 2]
    n = [band(bushr(n, 18), Ox3f), band(bushr(n, 12), Ox3f), band(bushr(n, 6), Ox3f), band(n, Ox3f)]
    b64e = b64e + alph[n[0]] + alph[n[1]] + alph[n[2]] + alph[n[3]]
    i = i + 3
  end while
  return b64e[:b64e.len - p.len] + p
end function

_decode = function(inp)
  b64d = []
  p = ""
  for i in range(inp.len - 2,inp.len - 1)
    if inp[i] == "=" then p = p + "A"
  end for
  inp = inp[:inp.len - p.len] + p
  i = 0
  while i < inp.len
    n = bshl(alph.indexOf(inp[i]), 18) + bshl(alph.indexOf(inp[i + 1]), 12) + bshl(alph.indexOf(inp[i + 2]), 6)+alph.indexOf(inp[i + 3])
    b64d = b64d + [band(bushr(n, 16), Oxff), band(bushr(n, 8), Oxff), band(n, Oxff)]
    i = i + 4
  end while    
  return b64d[:b64d.len - p.len]
end function

b64encode = function(plainStr)
  arr = []
  for c in plainStr
    arr.push(c.code)
  end for
  return _encode(arr)
end function

b64decode = function(encStr)
  dec = _decode(encStr)
  plain = ""
  for i in dec
    plain = plain + char(i)
  end for
  return plain
end function

b64encodeURL = function(plainStr)
  // https://tools.ietf.org/html/rfc7515#appendix-C
  return b64encode(plainStr).split("=")[0].replace("+", "-").replace("/", "_")
end function

b64decodeURL = function(encStr)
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
  return b64decode(str)
end function


enc = b64encode(params.join(" "))
print("b64 encoded: " + enc)
plain = b64decode(enc)
print("b64 decoded: " + plain)


// Usage
// base64 test
// > b64 encoded: abc=
// > b64 decoded: test
