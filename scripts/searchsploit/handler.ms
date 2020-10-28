ROOT_PASS = "abriend"
SCRIPT_USER = "searchsploit"
SCRIPT_PASS = "searchsploit"
SERVER_LIB_ROOT_DIR = "/root/exploits"
LIB_NAME_VERSION_SPLIT = "_v"
VULN_SPLIT = "::"
MEM_VAL_SPLIT = ":"

serverInit = function()
  if active_user != "root" then exit("Must be ran as root")

  // Create user
  print("Creating user " + SCRIPT_USER)
  _rootShell.host_computer.create_user(SCRIPT_USER, SCRIPT_PASS)

  // Create vulns dir
  print("Creating " + SERVER_LIB_ROOT_DIR + " to store vulns")
  _rootShell.host_computer.create_folder(parent_path(SERVER_LIB_ROOT_DIR), SERVER_LIB_ROOT_DIR.split("/")[-1])

  // Lock down perms
  print("Locking down perms")
  rootDir = _rootShell.host_computer.File("/")
  rootDir.set_owner("root", 1)
  rootDir.set_group("root", 1)
  rootDir.chmod("u-wrx", 1)
  rootDir.chmod("g-wrx", 1)
  rootDir.chmod("o-wrx", 1)

  // Make this program owned and executable by script user
  print("Allowing " + SCRIPT_USER + " user to execute this program")
  thisProgram = _rootShell.host_computer.File(program_path)
  thisProgram.set_owner(SCRIPT_USER)
  thisProgram.chmod("u+x")

  // Open perms for script user to read lib files
  print("Allowing " + SCRIPT_USER + " user to access " + SERVER_LIB_ROOT_DIR)
  libDir = _rootShell.host_computer.File(SERVER_LIB_ROOT_DIR)
  if not libDir then exit(SERVER_LIB_ROOT_DIR + " was created but not found, try running again")
  libDir.set_owner(SCRIPT_USER, 1)
  libDir.chmod("u-wrx", 1)
  libDir.chmod("g-wrx", 1)
  libDir.chmod("o-wrx", 1)
  libDir.chmod("u+r", 1)

  print("Initialization complete\nServer ready for use")
end function

getLibFileName = function(name, version)
  if name[-3:] != ".so" then name = name + ".so"
  return name + LIB_NAME_VERSION_SPLIT + version
end function

parseVulnsString = function(vulnsStr)
  // Verify format and remove duplicates
  vulns = []
  for vuln in vulnsStr.split(VULN_SPLIT)
    if vuln.split(MEM_VAL_SPLIT).len == 2 and vulns.indexOf(vuln) == null then vulns.push(vuln)
  end for
  return vulns
end function

removeDuplicateStrings = function(strs)
  filtered = []
  for s in strs
    if filtered.indexOf(s) == null then
      filtered.push(s)
    end if
  end for
  return filtered
end function

addNewLib = function(name, version, vulns)
  if not vulns.len then return

  fileName = getLibFileName(name, version)
  libsDir = _rootShell.host_computer.File(SERVER_LIB_ROOT_DIR)
  _rootShell.host_computer.touch(libsDir.path, fileName)
  newLibFile = _rootShell.host_computer.File(libsDir.path + "/" + fileName)
  newLibFile.set_content(vulns.join("\n"))

  // Lock down perms for new file
  newLibFile.set_owner(SCRIPT_USER)
  newLibFile.chmod("u-wrx")
  newLibFile.chmod("g-wrx")
  newLibFile.chmod("o-wrx")
  newLibFile.chmod("u+r")
end function

appendNewVulns = function(name, version, vulns)
  fileName = getLibFileName(name, version)
  libFile = _rootShell.host_computer.File(SERVER_LIB_ROOT_DIR + "/" + fileName)
  if not libFile then return addNewLib(name, version, vulns)

  existingVulns = parseVulnsString(libFile.content.split("\n").join(VULN_SPLIT))
  libFile.set_content(removeDuplicateStrings(existingVulns + vulns).join("\n"))
end function


_rootShell = get_shell("root", ROOT_PASS)
command = params.pull
if not _rootShell then exit

if command.lower == "init" then
  serverInit
else if command == "CREATE" and params.len == 3 then
  // NAME VERSION MEM:VAL::MEM:VAL
  addNewLib(params[0], params[1], parseVulnsString(params[2]))
else if command == "UPDATE" and params.len == 3 then
  // NAME VERSION MEM:VAL::MEM:VAL
  appendNewVulns(params[0], params[1], parseVulnsString(params[2]))
end if
