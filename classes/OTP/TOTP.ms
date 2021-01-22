TOTP = {}
TOTP.CODE_LENGTH = 6
TOTP.INTERVAL = 60 * 5 // Default to 5 game minutes (20 IRL seconds)
TOTP.ALPHA = false // Default 0-9 only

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
    c = hmac[i]
    if not self.ALPHA then c = code(c) % 10
    codes.push(c)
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


// -------------- Usage --------------

// OTP Client
// runUserUI = function()
//   // A better client could store these encrypted somewhere
//   seed = user_input("Enter OTP seed >", 1)
//   lastCode = ""

//   while 1
//     otp = TOTP.format(TOTP.generate(seed))

//     if otp != lastCode then
//       clear_screen
//       print("\n\n\n\n\n")
//       print("<align=center>.------------.")
//       print("<align=center>|  <b>" + otp + "  |")
//       print("<align=center>`------------`")
//     end if

//     lastCode = otp
//     wait
//   end while
// end function

// OTP Server login checks
// simulateLoginCheck = function()
//   // Simulated input
//   print("Username > root")
//   print("Password > ********")

//   exampleSeed = "test" // Have this saved or reliably generated for each user
//   print("<i>Run OTP with the seed `test` for this example")
//   userCode = user_input("2FA code >")

//   if not TOTP.validate(userCode, exampleSeed) then exit("Invalid OTP")
//   print("Login successful")
// end function


// print("[1] Launch OTP Client\n[2] Simulate login usage")

// if user_input(">") == "1" then
//   runUserUI
// else
//   simulateLoginCheck
// end if
