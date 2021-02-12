color = { "SUCCESS": "#4488FF", "ERROR": "#FF4488", "INFO": "#BBBBBB" }
color.apply = function(hex, text)
  if hex[0] != "#" then hex = "#" + hex
	if hex.len != 7 and hex.len != 9 then return text

  return "<color=" + hex + ">" + text + "</color>"
end function

success = function(str)
  print(color.apply(color.SUCCESS, "[+] ") + color.apply(color.INFO, str))
end function

error = function(str)
  print(color.apply(color.ERROR, "[-] ") + color.apply(color.INFO, str))
end function

info = function(str)
  print(color.apply(color.INFO, str))
end function

isAParam = function(p)
  return params.indexOf(p) != null
end function

// Search array for a value (not deep)
// @value: Any value to search for
// @array: List to search through
// Returns Boolean
includes = function(value, array)
  for el in array
    if el == value then return true
  end for
  return false
end function

// Search for files in /home/~/@dirName
// @dirName: String folder name
// Returns List of Files
getHomeDirFiles = function(dirName)
  files = []
  homeDirs = get_shell.host_computer.File("/home").get_folders
  for homeDir in homeDirs
    for dir in homeDir.get_folders
      if dir.name == dirName then files = files + dir.get_files
    end for
  end for
  return files
end function

// Get files from root and user folders matching search folder
// @homeDirName: String folder name
// Returns List of Files
getFiles = function(homeDirName)
  comp = get_shell.host_computer
  files = comp.File("/root/" + homeDirName).get_files
  files = files + comp.File("/root/" + homeDirName).get_folders
  files = files + getHomeDirFiles(homeDirName)
  return files
end function

// Delete files with names matching search query/queries
// @files: List of Files
// @queries: String or List of Strings
// Returns Number of files deleted
deleteMatchingFiles = function(files, queries)
  count = 0
  for file in files
    if queries == null or (typeof(queries) == "string" and queries == file.name) or includes(file.name, queries) then
      file.delete
      success("Deleted " + file.path)
      count = count + 1
    end if
  end for
  return count
end function

// Change permissions of files/folders
// @permissions: String of permission code
// @filePath: String file path
// @isRecursive: Boolean
chmod = function(permissions, filePath, isRecursive = false)
	file = get_shell.host_computer.File(filePath)
	if file == null then return
	
	permissionType = ""
	
	if permissions.indexOf("+") != null then
		permissionType = "+"
		permissionsList = permissions.split("\+")
	else if permissions.indexOf("-") != null then
		permissionType = "-"
		permissionsList = permissions.split("\-")
	end if

	for userType in permissionsList[0]
		newPermission = userType + permissionType + permissionsList[1]
		file.chmod(newPermission, isRecursive)
	end for
end function

// Change owner of files/folders
// @owner: String new owner name
// @filePath: String file path
// @isRecursive: Boolean
chown = function(owner, filePath, isRecursive = false)
	file = get_shell.host_computer.File(filePath)
	if (file == null) then 
		error("File not found: " + filePath)
	else
		file.set_owner(owner, isRecursive)
	end if
end function

// Change group of files/folders
// @newGroup: String new group name
// @filePath: String file path
// @isRecursive: Boolean
chgrp = function(newGroup, filePath, isRecursive = false)
	file = get_shell.host_computer.File(filePath)
	
	if file == null then 
	  error("File not found: " + filePath)
	else
		file.set_group(newGroup, isRecursive)
	end if
end function

loadMeta = function()
  paths = [current_path,"/lib","/home/guest"]
	for p in paths
		lib = include_lib(p + "/metaxploit.so")
		if lib then return lib
	end for
	return false
end function

scanLib = function(meta, metaLib)
  mems = meta.scan(metaLib)
  results = []

  for mem in mems
    scanRes = meta.scan_address(metaLib, mem)
    _vals = scanRes.split("Unsafe check: ")[1:]
    for _val in _vals
      val = _val.split("<b>")[1].split("</b>")[0]
      results.push({ "mem": mem, "val": val })
    end for
  end for

  return results
end function

_getFiles = function(dir, keyword)
  files = dir.get_files
	res = []
  
  for file in files
    if keyword == "all" or file.path.indexOf(keyword) then res.push(file)
  end for

	return res
end function

_getFolders = function(dir, keyword)
  folders = dir.get_folders
	res = []
  
  for folder in folders
    if keyword == "all" or folder.path.indexOf(keyword) then res.push(folder) 

    res = res + _getFiles(folder, keyword)
    res = res + _getFolders(folder, keyword)
  end for

	return res
end function

dirSearch = function(rootDir, keyword = "all")
  _rootDir = rootDir
	while _rootDir.parent
    _rootDir = _rootDir.parent
  end while
	return _getFolders(_rootDir, keyword)
end function

getSpecificFile = function(file, path)
  foundFiles = dirSearch(file, path.split("/")[-1])
  for found in foundFiles
    if found.path == path then return found
  end for
  return null
end function

killRouter = function()
  info("Attempting to kill router")
  meta = loadMeta
  if not meta then return error("Could not find Metaxploit")

  objects = []
  metaLib = null

  netSession = meta.net_use(get_router.public_ip, 0)
  if not netSession then
    globals.routerSecured = true
    return success("Router is already inaccessible")
  end if

  metaLib = netSession.dump_lib
  if not metaLib then return error("Router kernel_router lib not found")

  vulns = scanLib(meta, metaLib)

  for vuln in vulns
    res = metaLib.overflow(vuln.mem, vuln.val, get_router.local_ip)

    if res then
      if res == 1 then continue // Firewall disable
      rootDir = res
      if typeof(rootDir) == "computer" then
        rootDir = rootDir.File("/")
      else if typeof(rootDir) == "shell" then
        rootDir = rootDir.host_computer.File("/")
      end if

      // Try to delete router lib, return if successful
      routerLib = getSpecificFile(rootDir, "/lib/kernel_router.so")
      if routerLib and routerLib.has_permission("w") and corruptLib(routerLib) then
        globals.routerSecured = true
        if user_input("Continually corrupt router if restored by admins? y/N >") == "y" then
          while 1
            wait(3)
            routerLib = getSpecificFile(rootDir, "/lib/kernel_router.so")
            if routerLib then
              error("(" + current_date.split(" ")[1] + ") Admin restored router")
              if corruptLib(routerLib) then success("(" + current_date.split(" ")[1] + ") Router re-secured")
            end if
          end while
        else
          return success("Router kernel corrupted, but admin may restore")
        end if
      end if
    end if
  end for
  error("Could not secure router")
end function

corruptLib = function(libFile)
  res = libFile.move(parent_path(libFile.path), "_" + libFile.name)
  return res == 1
end function

killSSH = function()
  sshLib = get_shell.host_computer.File("/lib/libssh.so")
  if sshLib and corruptLib(sshLib) then
    globals.sshSecured = true
    return success("Local libssh lib corrupted")
  end if
  error("Could not corrupt SSH lib")
  info("Try manually running <b>/server/sshd stop")
end function

// Delete potentially dangerous files
cleanup = function()
  comp = get_shell.host_computer
  count = 0

  // Replace init and net with text files
  replaceLibs = ["/lib/init.so", "/lib/net.so"]
  for path in replaceLibs
    file = comp.File(path)
    if file and file.is_binary then
      file.delete
      comp.touch("/lib", path.split("/")[-1])
      success("Secured vulnerable lib: " + path)
    end if
  end for

  // Move /usr/bin to /bin, and delete /usr
  if comp.File("/usr/bin") then
    for file in comp.File("/usr/bin").get_files
      file.move("/bin", file.name)
    end for
    comp.File("/usr").delete
    success("Moved /usr/bin to /bin")
  end if

  count = count + deleteMatchingFiles(getFiles("Config"), [ "Mail.txt", "Bank.txt" ])
  count = count + deleteMatchingFiles(comp.File("/etc").get_files, "passwd")
  count = count + deleteMatchingFiles(getFiles(".Trash"))
  count = count + deleteMatchingFiles(comp.File("/var").get_files, "system.log")

  s = ""
  if count != 1 then s = "s"
  success("Found and deleted " + count + " potentially dangerous file" + s)
end function

// Remove permissions from all but a few files
lockdown = function()
  chmod("u-wrx", "/", true)
	chmod("g-wrx", "/", true)
	chmod("o-wrx", "/", true)

  chown("root", "/", true)
  chgrp("root", "/", true)

  success("Restricted permissions")

  if globals.isServer then
    success("Machine fully locked down as rental server")
    print(color.apply(color.ERROR, "If this is a user machine, undo changes while still root"))
  else
    success("Allowing user access for login")
    chmod("g+x", "/bin/sudo") // allow to get root access on login
    chmod("g+x", "/bin/ssh") // allow bounce connections from Map

    // These should be in /bin by now after cleanup runs
    chmod("g+x", "/bin/CodeEditor.exe") // allow Manual view source button
    chmod("g+x", "/bin/Terminal.exe") // allow to login as root with sudo
    chmod("g+x", "/bin/Manual.exe") // allow Taskbar Help
    chmod("g+x", "/bin/Settings.exe") // allow Taskbar Preferences
    success("Machine locked down as user home computer")
  end if
end function

secureNetwork = function()
  // Lock down SSH if available
  if get_shell.host_computer.File("/lib/libssh.so") then
    if shouldKillSsh then killSSH
  else if get_shell.host_computer.File("/lib/_libssh.so") then
    success("SSH lib already renamed")
    globals.sshSecured = true
  else
    success("No SSH lib detected")
    globals.sshSecured = true
  end if

  if shouldKillRouter then killRouter
end function


globals.isServer = false
globals.routerSecured = false
globals.sshSecured = false
globals.shouldKillRouter = false
globals.shouldKillSsh = false

if active_user != "root" then exit("Must be ran as root")
if get_shell.host_computer.File("/server") and user_input("Server detected, hit Enter to confirm\n") == "" then globals.isServer = true

if isAParam("-h") or isAParam("--help") or isAParam("help") then
  exit("Usage: lockdown [-s, --ssh] [-r, --router]")
end if
if isAParam("-r") or isAParam("--router") then shouldKillRouter = true
if isAParam("-s") or isAParam("--ssh") then shouldKillSsh = true

cleanup
lockdown
secureNetwork

if sshSecured and routerSecured then
  success("You are 99% unhackable")
else if sshSecured and not routerSecured then
  error("Router not secured, you may be vulnerable through the router")
else if routerSecured and not sshSecured then
  error("Router secured but SSH still open, port 22 may be vulnerable")
else
  error("Router and SSH are both open for attack")
end if
