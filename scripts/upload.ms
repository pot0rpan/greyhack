if params.len < 4 then exit("Usage: upload <ip> <port> <user> <pass> [service]")

IP = params[0]
PORT = params[1].to_int
USER = params[2]
PASS = params[3]
SERVICE = "ssh"
if params.len > 4 then SERVICE = params[4]

remote = get_shell.connect_service(IP, PORT, USER, PASS, SERVICE)
if not remote then exit("Could not connect")

while 1
  upload = true
  if user_input("Upload or download? U/d >").lower == "d" then upload = false
  filePath = user_input("Enter source file path >")
  folderPath = user_input("Enter dest folder path >")

  if upload then
    get_shell.scp(filePath, folderPath, remote)
  else
    remote.scp(filePath, folderPath, get_shell)
  end if
end while
