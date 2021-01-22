// import ../TOTP.ms

// import ./config.ms

IP = "1.1.1.1"
USER = "root"

user_input("Hit enter to connect")

remote = get_shell.connect_service(IP, 22, USER, TOTP.generate(CONFIG.SEED))
if remote then
  print("Connected")
  user_input("Hit enter to start terminal")
  remote.start_terminal
end if
