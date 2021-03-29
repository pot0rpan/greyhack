// import ./Base64.ms

///
// JWT
// https://tools.ietf.org/html/rfc7515
///

JWT = { "_hmac": @md5, "_hmac_alg": "md5" }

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
  if typeof(expiration) == "number" then
    payload.iat = self._getTime
    payload.exp = payload.iat + expiration
  end if

  header = self._stringifyJSON({ "alg": self._hmac_alg, "typ": "JWT" })
  b64Header = Base64.encodeURL(header)
  b64Payload = Base64.encodeURL(self._stringifyJSON(payload))
  token = b64Header + "." + b64Payload
  signature = Base64.encodeURL(self._hmac(token + key))

  return token + "." + signature
end function

// @param token {String} Signed JWT
// @return {Map} Return payload object without verifying signature or expiration
JWT.decode = function(token)
  payload = Base64.decodeURL(token.split(".")[1])
  return self._parseJSON(payload)
end function

// @param token {String} Signed JWT
// @param key {String} Secret key for signing and verifying JWT
// @return {Map | null} Return payload object only if valid
JWT.verify = function(token, key)
  parts = token.split(".")
  payload = Base64.decodeURL(parts[1])
  signature = Base64.decodeURL(parts[2])

  if self._hmac(parts[:2].join(".") + key) != signature then return null

  parsedPayload = self._parseJSON(payload)
  if parsedPayload.hasIndex("exp") and self._getTime > parsedPayload.exp then return null

  return parsedPayload
end function


///
// Usage
///

print("Testing with expiration of 1 GH minute")

payload = { "name": "Pot", "isAdmin": true }
print("\nPlain payload: " + payload)

token = JWT.sign(payload, "secret", 60)
print("\nEncoded JWT: " +  token)
print("\nDecoded payload: " + JWT.verify(token, "secret"))
print("Waiting 5s to invalidate token...")
wait(5)
print("Decoded payload: " + JWT.verify(token, "secret"))
