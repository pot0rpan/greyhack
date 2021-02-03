// import ./config.ms

IP = CONFIG.SERVER_IP
PORT = 22
USER = CONFIG.LOGIN_USER
PASS = CONFIG.ALPHA + hmac(current_date + CONFIG.HMAC_SECRET)

res = get_shell.connect_service(IP, PORT, USER, PASS)
if not res then exit("Could not connect")
user_input("Hit enter to launch terminal")
res.start_terminal
