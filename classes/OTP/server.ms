// import ./TOTP.ms

register = function()
  // Get username and password
  username = user_input("Username >")
  password = user_input("Password >", 1)

  // Generate OTP seed and give to user
  otpSeed = md5(username + password + current_date) // Anything unguessable

  print("Add this OTP seed to your Grey Hack OTP client")
  print("<b>" + otpSeed)
  print("Then enter the code you are shown")
  checkOtp = user_input(">")
  
  if TOTP.validate(checkOtp, otpSeed) then
    print("Valid token, completing registration")

    // ... Save to DB ...

    exit("User created")
  else
    exit("Invalid OTP code, retry registration")
  end if
end function

login = function()
  username = user_input("Username >")
  password = user_input("Password >", 1)

  // ... Verify correct password with DB, and get seed for this user

  if TOTP.validate(user_input("OTP code >"), "saved_seed_for_this_user") then
    print("Login successful")
  else
    exit("Invalid OTP")
  end if
end function

print("[1] Register\n[2] Login")

if user_input(">") == "1" then
  register
else
  login
end if
