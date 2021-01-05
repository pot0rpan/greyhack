// import ./TOTP.ms

// Overwrite md5 for use in Decoding OTP
// TODO: This sucks
globals.md5 = function(input)
  chars = input.values
  chars.reverse
  return Caesar(chars.join(""), "enc")
end function


Caesar = function(pass, type)
  nr = pass.len % 10
  crypt = function(char, nr, type)
    if type == "enc" then return char+nr
    if type == "dec" then return char-nr
  end function    
  out = []
  for i in range(0, pass.len - 1)
    c = pass[i].code    
    if c >= 48 and c <= 57 then 
      c = crypt(c, nr, type)
      if c < 48 then c = c + 10
      if c > 57 then c = c - 10    
    else if c >= 65 and c <= 90 then 
      c = crypt(c, nr, type)
      if c < 65 then c = c + 26
      if c > 90 then c = c - 26
    else if c >= 97 and c <= 122 then 
      c = crypt(c, nr, type)
      if c < 97 then c = c + 26
      if c > 122 then c = c - 26
    end if        
    out.push(char(c))
  end for
  return out.join("")
end function

Encode = function(password)
  return Caesar(password, "enc")
end function

Decode = function(otp)
  SEED = "test"
  ROOT_PW = "hargers"

  if TOTP.validate(Caesar(otp, "dec"), SEED) then return ROOT_PW
  return otp
end function


///
// Custom OTP client to use makeshift md5
///
seed = user_input("Enter OTP seed >", 1)
lastCode = ""

while 1
  otp = TOTP.format(TOTP.generate(seed))

  if otp != lastCode then
    clear_screen
    print("\n\n\n\n\n")
    print("<align=center>.------------.")
    print("<align=center>|  <b>" + otp + "  |")
    print("<align=center>`------------`")
  end if

  lastCode = otp
  wait
end while
