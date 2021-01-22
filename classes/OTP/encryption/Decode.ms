// import ../TOTP.ms
// import ../../Caesar/Caesar.ms

// import ./config.ms

Decode = function(otp)
  // SSH OTP will only work with whatever user has this password
  LOGIN_PW = "hargers"

  if TOTP.validate(Caesar(otp, "dec"), CONFIG.SEED) then return LOGIN_PW
  return otp
end function



