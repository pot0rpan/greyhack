// import ./config.ms

Decode = function(password)
  // Sign either 1 or -1, to obfuscate shift direction
  crypt = function(char, nr, sign)
    return CONFIG.ALPHA[(CONFIG.ALPHA.indexOf(char) + (nr * sign)) % CONFIG.ALPHA.len]
  end function

  o = []
  i = 3
  for char in password
    o.push(crypt(char, i, -1))
    i = i + 2
  end for
  decoded = o.join("")

  // Verify hmac of current_date appended to password,
  // it should only be valid if the entire password was valid and it got decoded properly
  validHmac = hmac(current_date + CONFIG.HMAC_SECRET)
  isValid = false
  if decoded[-32:] == validHmac then isValid = true
  
  wait(5) // Invalidate the current OTP

  if isValid then return CONFIG.LOGIN_PASS
  return decoded
end function
