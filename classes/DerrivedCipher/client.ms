// import ./config.ms

IP = CONFIG.SERVER_IP
PORT = 22
USER = CONFIG.LOGIN_USER
PASS = CONFIG.ALPHA + hmac(current_date + CONFIG.HMAC_SECRET)

server = get_shell.connect_service(IP, PORT, USER, PASS)
if not server then exit("Could not connect")

// Get new binary and version #
localBinaryPath = user_input("Enter path to local updated binary >")
newVersion = user_input("Enter new version number > ")

// Update files on server
server.host_computer.touch("/root/version")
serverVersionFile = server.host_computer.File("/root/version")

res = get_shell.scp(localBinaryPath, "/root", server)
if res != 1 then exit(res)

serverVersionFile.set_content(newVersion.trim)

// Lock down perms
serverFs = server.host_computer.File("/")
serverFs.set_owner("root", 1)
serverFs.set_group("root", 1)
serverFs.chmod("u-wrx", 1)
serverFs.chmod("g-wrx", 1)
serverFs.chmod("o-wrx", 1)
print("Server perms locked down")


print("\n-- Process Report --")
print(format_columns(server.host_computer.show_procs))

print("Update complete")
