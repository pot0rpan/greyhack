SERVER_IP = ""
SERVER_PORT = 22
SERVER_USER = "root"
SERVER_PASS = ""
// Guest dir allows controlling from NPC with SSH and guest File exploit
SERVER_CMD_FILE_PATH = "/home/guest/cmd"
HOST_BUILD_PATH = "/home/guest/Downloads/x.src"

runRat = function(ip, port, user, pass)
  // Connect to command and control server
  host = get_shell.host_computer
  server = get_shell.connect_service(ip, port, user, pass)
  if not server then return
  
  // Check for commands
  cmdFile = server.host_computer.File(SERVER_CMD_FILE_PATH)
  if not cmdFile or cmdFile.content == "" then return

  // Build and run binary to do the RCE
  host.touch(parent_path(HOST_BUILD_PATH), HOST_BUILD_PATH)
  ratFile = host.File(HOST_BUILD_PATH)
  if not ratFile then return
  ratFile.set_content(cmdFile.content)
  get_shell.build(ratFile.path, parent_path(ratFile.path))
  ratFile.set_content("")
  get_shell.launch(ratFile.path.remove(".src"))
end function

runRat(SERVER_IP, SERVER_PORT, SERVER_USER, SERVER_PASS)
