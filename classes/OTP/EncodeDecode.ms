TOTP = {}
TOTP.CODE_LENGTH = 6
TOTP.INTERVAL = 60 * 10 // Default to 5 game minutes (20 IRL seconds)

TOTP._getTime = function()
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

TOTP._getSteps = function()
  return floor(self._getTime / self.INTERVAL)
end function

TOTP.generate = function(seed)
  steps = self._getSteps
  hmac = md5(seed + steps)
  i = code(hmac[0]) % hmac.len
  codes = []

  while codes.len < self.CODE_LENGTH
    if i >= hmac.len then i = 0
    codes.push(code(hmac[i]) % 10)
    i = i + 1
  end while

  return codes.join("")
end function

TOTP.validate = function(inputCode, seed)
  return inputCode == self.generate(seed)
end function

TOTP.format = function(otp, sep = " ")
  split = floor(otp.len / 2)
  return otp[:split] + sep + otp[split:]
end function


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
