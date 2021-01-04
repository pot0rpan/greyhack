// https://tools.ietf.org/html/rfc7515

JWT = { "_hmac": @md5 }

JWT.sign = function(payload, key)
  header = "{""alg"":""md5""}"
  b64Header = b64encodeURL(header)
  b64Payload = b64encodeURL(payload)

  token = b64Header + "." + b64Payload

  signature = b64encodeURL(self._hmac(token + key))

  return token + "." + signature
end function

JWT.decode = function(token, key)
  parts = token.split(".")
  header = b64decodeURL(parts[0])
  payload = b64decodeURL(parts[1])
  signature = b64decodeURL(parts[2])

  if self._hmac(parts[:2].join(".") + key) != signature then return null

  return payload
end function

JWT.verify = function(token, key)
  return self.decode(token, key) != null
end function


// Usage
encoded = JWT.sign("{""test"":""test""}", "secret")
print("Encoding and decoding {""test"":""test""}:")
print(encoded)
print(JWT.decode(encoded, "secret"))
