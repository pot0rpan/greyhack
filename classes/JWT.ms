///
// Base64
///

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


///
// JWT
// https://tools.ietf.org/html/rfc7515
///

JWT = { "_hmac": @md5 }

// @return {Number} Seconds elapsed in Grey Hack since 1-1-1990 00:00
JWT._getTime = function()
  dateStr = current_date
  dateTime = dateStr.split(" ")
  dateParts = dateTime[0].split("-")
  timeParts = dateTime[1].split(":")

  years = dateParts[2].to_int - 1990
  months = dateParts[1].to_int - 1
  days = dateParts[0].to_int - 1
  hours = timeParts[0].to_int
  minutes = timeParts[1].to_int

  seconds = (minutes * 60) + (hours * 60 * 60) + (days * 24 * 60 * 60) + (months * 30 * 24 * 60 * 60) + (years * 12 * 30 * 24 * 60 * 60)
  return seconds
end function

// @param obj {Map} Flat map with primitive values
// @return {String} String representation of the provided object
JWT._stringifyJSON = function(obj)
  return "" + obj
end function

// @param str {String} Stringified object
// @return {Map} Native Grey Script object of the provided string
JWT._parseJSON = function(str)
  obj = {}
  for kv in str[1:-1].split(", ")
    key = kv.split(": ")[0][1:-1] // Remove "" around key
    val = kv.split(": ")[1:].join(": ")
    if val.len then
      // Fix value types
      if val[0] == """" and val[-1] == """" then // String
        val = val[1:-1]
      else if typeof(val.to_int) == "number" then // Number/Boolean
        val = val.to_int
      else if val == "null" then // Null
        val = null
      end if
    end if
    obj[key] = val
  end for
  return obj
end function

// @param payload {Map} Any flat object with primitive values
// @param key {String} Secret key for signing and verifying JWT
// @param expiration {Number} Grey Hack Seconds until token expires
// @return {String} Signed JWT
JWT.sign = function(payload, key, expiration = null)
  if typeof(payload) != "map" then return "Invalid payload, must be an object"
  if expiration and typeof(expiration) == "number" then
    payload.iat = self._getTime
    payload.exp = payload.iat + expiration
  end if

  header = self._stringifyJSON({ "alg": "md5", "typ": "JWT" })
  b64Header = Base64.encodeURL(header)
  b64Payload = Base64.encodeURL(self._stringifyJSON(payload))

  token = b64Header + "." + b64Payload

  signature = Base64.encodeURL(self._hmac(token + key))

  return token + "." + signature
end function

// @param token {String} Signed JWT
// @param key {String} Secret key for signing and verifying JWT
// @return {Map | null} Return payload object if valid, otherwise null
JWT.decode = function(token, key)
  parts = token.split(".")
  header = Base64.decodeURL(parts[0])
  payload = Base64.decodeURL(parts[1])
  signature = Base64.decodeURL(parts[2])

  if self._hmac(parts[:2].join(".") + key) != signature then return null

  parsedPayload = self._parseJSON(payload)
  if parsedPayload.hasIndex("exp") and self._getTime > parsedPayload.exp then return null

  return parsedPayload
end function

// @param token {String} Signed JWT
// @param key {String} Secret key for signing and verifying JWT
// @return {Boolean} True if token is valid
JWT.verify = function(token, key)
  return self.decode(token, key) != null
end function


///
// Usage
///

print("Testing with expiration of 1 GH minute")

payload = { "name": "Pot", "isAdmin": true }
print("\nPlain payload: " + payload)

token = JWT.sign(payload, "secret", 60)
print("\nEncoded JWT: " +  token)
print("\nDecoded payload: " + JWT.decode(token, "secret"))
