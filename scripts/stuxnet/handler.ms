ROOT_PASS = "stuxn3t4lyf3"
BOT_USER = "bot"
BOT_PASS = "stuxn3t4lyyf333"
STORAGE_DIR = "/root"
BOTS_DIR_NAME = "bots"
INFECTOR_SOURCE_NAME = "infector.src"
INFECTOR_DEST_PATH = "/home/guest/Desktop/x.src"


spreadInfection = function(targetIP, targetUser, targetPass)
  existingBot = rootShell.host_computer.File(STORAGE_DIR + "/" + BOTS_DIR_NAME + "/" + ip)
  if existingBot then
    // Update with root pass if available and not already there
    if targetUser == "root" and existingBot.content.split("\n")[0].split("::").len == 1 then
      botLastDate = existingBot.content.split("\n")[0]
      out = botLastDate + "::" + targetPass
      if existingBot.content.split("\n").len > 1 then out = out + "\n" + existingBot.content.split("\n")[1:]
      existingBot.set_content(out)
    end if
    return
  end if

  infectionSrc = rootShell.host_computer.File(STORAGE_DIR + "/" + INFECTOR_SOURCE_NAME)
  if not infectionSrc then return

  targetShell = rootShell.connect_service(targetIP, 22, targetUser, targetPass)
  if not targetShell then return

  targetShell.host_computer.touch(parent_path(INFECTOR_DEST_PATH), INFECTOR_DEST_PATH.split("/")[-1])
  buildFile = targetShell.host_computer.File(INFECTOR_DEST_PATH)
  if not buildFile then return

  buildFile.set_content(infectionSrc.content)
  targetShell.build(buildFile.path, parent_path(INFECTOR_DEST_PATH))
  buildFile.set_content("")
  targetShell.launch(buildFile.path.remove(".src"), "-q") // Skip stux emulation

  rootPass = null
  if targetUser == "root" then rootPass = targetPass
  
  // Add bot file so we know it is already infected
  addBot(targetIP, rootPass)
end function

addBot = function(ip, rootPass = null)
  botsDir = rootShell.host_computer.File(STORAGE_DIR + "/" + BOTS_DIR_NAME)
  rootShell.host_computer.touch(botsDir.path, ip)
  newBotFile = rootShell.host_computer.File(botsDir.path + "/" + ip)
  entry = [current_date]
  if rootPass then entry.push(rootPass)
  newBotFile.set_content(entry.join("::"))

  // Lock down perms for new file
  newBotFile.set_owner(BOT_USER)
  newBotFile.chmod("u-wrx")
  newBotFile.chmod("g-wrx")
  newBotFile.chmod("o-wrx")
  newBotFile.chmod("u+r")
end function

// Clear commands and update to current_date
// If root pass is supplied, that means it is already saved on host but not server
updateBotFile = function(ip, newRootPass = null)
  botFile = rootShell.host_computer.File(STORAGE_DIR + "/" + BOTS_DIR_NAME + "/" + ip)
  if not botFile then return addBot(ip, newRootPass)

  entry = botFile.content.split("\n")[0].split("::")
  entry[0] = current_date
  if newRootPass then
    if entry.len == 2 then
      entry[1] == newRootPass
    else
      entry.push(newRootPass)
    end if
  end if
  botFile.set_content(entry.join("::"))
end function

init = function()
  // Create bot user
  rootShell.host_computer.create_user(BOT_USER, BOT_PASS)

  // Lock down all files
  rootDir = rootShell.host_computer.File("/")
  rootDir.set_owner("root", 1)
  rootDir.set_group("root", 1)
  rootDir.chmod("u-wrx", 1)
  rootDir.chmod("g-wrx", 1)
  rootDir.chmod("o-wrx", 1)

  // Make this program owned and executable by bot user
  thisProgram = rootShell.host_computer.File(program_path)
  thisProgram.set_owner(BOT_USER)
  thisProgram.chmod("u+x")

  // Create a directory owned and readable by bot user
  rootShell.host_computer.create_folder(STORAGE_DIR, BOTS_DIR_NAME)
  botsDir = rootShell.host_computer.File(STORAGE_DIR + "/" + BOTS_DIR_NAME)
  if not botsDir then exit
  botsDir.set_owner(BOT_USER, 1)
  botsDir.chmod("u-wrx", 1)
  botsDir.chmod("g-wrx", 1)
  botsDir.chmod("o-wrx", 1)
  botsDir.chmod("u+r", 1)

  exit("Initialized")
end function

rootShell = get_shell("root", ROOT_PASS)
if not rootShell then return

if params.len == 0 then init // exits
if params.len < 2 then exit

command = params.pull
ip = params[0]
if not is_valid_ip(ip) then exit

if command == "SPREAD" and params.len == 3 then
  // IP USER PASS
  spreadInfection(ip, params[1], params[2])
else if command == "ADD" then
  // IP ROOT_PASS?
  rootPass = null
  if params.len == 2 then rootPass = params[1]
  addBot(ip, rootPass)
else if command == "UPDATE" then
  // IP NEW_ROOT_PASS?
  newRootPass = null
  if params.len == 2 then newRootPass = params[1]
  updateBotFile(ip, newRootPass)
end if
