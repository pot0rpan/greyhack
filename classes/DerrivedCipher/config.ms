// password = alphabet + hmac
// 64 char alphabet
CONFIG = {}
CONFIG.ALPHA = "SfMQ8VYHyWlvEh2bnza5FCsLPrwoJ96kX4upK0xqtci+BNmOIdD-1GR73TjAgZUe"

// Log in as a user if a secure lib can be found,
// otherwise root _should_ be safe
CONFIG.SERVER_IP = "215.29.222.227"
CONFIG.LOGIN_USER = "root"
CONFIG.LOGIN_PASS = "2zFLwBODG39Xpxc"
CONFIG.HMAC_SECRET = "eMVyv2zFLw9XpxcBODG3AUf8Hl"

// Used for simple appended OTP for client and Decode
hmac = function(input)
  alph = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
  chars = input.values
  hash = ""
  i = current_date.split(" ")[1].split(":")[1].to_int
  ii = 0
  for _ in range(0, 31)
    if i >= alph.len then i = 0
    if ii >= chars.len then ii = 0
    hash = hash + alph[(i * code(chars[ii])) % alph.len]
    i = i + 1
    ii = ii + 1
  end for
  return hash
end function
