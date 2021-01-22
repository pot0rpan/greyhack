// This file is not used in Encode.src, so it can contain secrets

CONFIG = {}
CONFIG.SEED = "this_is_the_real_secret"

TOTP.CODE_LENGTH = 15
TOTP.INTERVAL = 60 // 1 game minute (4 IRL seconds)
TOTP.ALPHA = true

// Overwrite md5 for use in TOTP.generate inside Decode
// TODO: This sucks
globals.md5 = function(input)
  chars = input.values
  chars.reverse
  return Caesar(chars.join(""), "enc")
end function