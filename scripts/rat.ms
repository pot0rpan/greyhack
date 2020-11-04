SERVER_IP = ""
SERVER_PORT = 22
SERVER_USER = "root"
SERVER_PASS = ""
// Guest dir allows controlling from NPC with SSH and guest File exploit
SERVER_CMD_FILE_PATH = "/home/guest/cmd"
HOST_BUILD_PATH = "/home/guest/Downloads/x.src"

getHiddenServerShell = function(ip, port, user, pass)
	comp = get_shell.host_computer

	// Verify root user for moving system.log
	if not active_user == "root" then return
	
	// Move log
	log = comp.File("/var/system.log")
	if not log then
		// Create and delete a file so log file is created
		comp.touch("/root", "setup")
		comp.File("/root/setup").delete
		log = comp.File("/var/system.log")
		if not log then return
	end if
	log.move("/var", "system.log.bak")
	
	// Connect to server
	serverShell = get_shell.connect_service(ip, port, user, pass)
	
	// Return log
	bak = comp.File("/var/system.log.bak")
	if bak then	bak.move("/var", "system.log")
	
	return serverShell
end function

runRat = function(ip, port, user, pass)
  // Connect to command and control server
  host = get_shell
  server = getHiddenServerShell(ip, port, user, pass)
  if not server then return
  
  // Check for commands
  cmdFile = server.host_computer.File(SERVER_CMD_FILE_PATH)
  if not cmdFile or cmdFile.content == "" then return

  // Build and run binary to do the RCE
  host.host_computer.touch(parent_path(HOST_BUILD_PATH), HOST_BUILD_PATH.split("/")[-1])
  ratFile = host.host_computer.File(HOST_BUILD_PATH)
  if not ratFile then return
  ratFile.set_content(cmdFile.content)
  host.build(ratFile.path, parent_path(ratFile.path))
  ratFile.set_content("")
  host.launch(ratFile.path.remove(".src"))
end function

runRat(SERVER_IP, SERVER_PORT, SERVER_USER, SERVER_PASS)
