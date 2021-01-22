// import ../TOTP.ms

// import ./config.ms

lastCode = ""

while 1
  otp = TOTP.format(TOTP.generate(CONFIG.SEED))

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