color = { "INFO": "#4488FF", "ERROR": "#FF4488" }
color.apply = function(hex, text)
  if hex[0] != "#" then hex = "#" + hex
	if hex.len != 7 and hex.len != 9 then return text

  return "<color=" + hex + ">" + text + "</color>"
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
      print(color.apply(color.INFO, "[Cleanup]") + " Deleted " + file.path)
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
		print(color.apply(color.ERROR, "[chown]") + " File not found: " + filePath)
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
		print(color.apply(color.ERROR, "[chgrp]") + " File not found: " + filePath)
	else
		file.set_group(newGroup, isRecursive)
	end if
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
      print(color.apply(color.INFO, "[Cleanup]") + " Secured vulnerable lib: " + path)
    end if
  end for

  // Move /usr/bin to /bin, and delete /usr
  if comp.File("/usr/bin") then
    for file in comp.File("/usr/bin").get_files
      file.move("/bin", file.name)
    end for
    comp.File("/usr").delete
    print(color.apply(color.INFO, "[Cleanup]") + " Moved /usr/bin to /bin")
  end if

  count = count + deleteMatchingFiles(getFiles("Config"), [ "Mail.txt", "Bank.txt" ])
  count = count + deleteMatchingFiles(comp.File("/etc").get_files, "passwd")
  count = count + deleteMatchingFiles(getFiles(".Trash"))
  count = count + deleteMatchingFiles(comp.File("/var").get_files, "system.log")

  s = ""
  if count != 1 then s = "s"
  print(color.apply(color.INFO, "[Cleanup]") + " Found and deleted " + count + " potentially dangerous file" + s)
end function

// Remove permissions from all but a few files
lockdown = function()
  chmod("u-wrx", "/", true)
	chmod("g-wrx", "/", true)
	chmod("o-wrx", "/", true)

  chown("root", "/", true)
  chgrp("root", "/", true)

  print(color.apply(color.INFO, "[Lockdown]") + " Restricted permissions")

  if not globals.isServer then
    print(color.apply(color.INFO, "[Lockdown]") + " Allowing user access for login")
    chmod("g+x", "/bin/sudo") // allow to get root access on login
    chmod("g+x", "/bin/ssh") // allow bounce connections from Map

    // These should be in /bin by now after cleanup runs
    chmod("g+x", "/bin/CodeEditor.exe") // allow Manual view source button
    chmod("g+x", "/bin/Terminal.exe") // allow to login as root with sudo
    chmod("g+x", "/bin/Manual.exe") // allow Taskbar Help
    chmod("g+x", "/bin/Settings.exe") // allow Taskbar Preferences
  end if
end function


globals.isServer = true
if active_user != "root" then exit("Must be ran as root")
if user_bank_number or user_mail_address then globals.isServer = false

cleanup
lockdown
print(color.apply(color.INFO, "Lockdown Complete"))

if globals.isServer then
  print(color.apply(color.ERROR, "Machine fully locked down as rental server"))
  print(color.apply(color.ERROR, "If this is a user machine, undo changes while still root"))
else
  print(color.apply(color.INFO, "Machine locked down as user home computer"))
end if
