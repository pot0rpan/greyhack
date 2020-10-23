color = { "SUCCESS": "#44FF88", "ERROR": "#FF4488", "INFO": "#4488FF" }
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

  init = comp.File("/lib/init.so")
  net = comp.File("/lib/net.so")
  if init.is_binary or net.is_binary then print(color.apply(color.INFO, "[Cleanup]") + " Secured vulnerable libs")
  if init.is_binary then
    init.delete
    comp.touch("/lib", "init.so")
  end if
  if net.is_binary then
    net.delete
    comp.touch("/lib", "net.so")
  end if

  count = count + deleteMatchingFiles(getFiles("Config"), [ "Mail.txt", "Bank.txt" ])
  count = count + deleteMatchingFiles(comp.File("/etc").get_files, "passwd")
  count = count + deleteMatchingFiles(getFiles(".Trash"))

  if not globals.background then
    // This immediately gets replaced with a new log saying log was deleted
    // Deletes repeatedly if running in background mode
    count = count + deleteMatchingFiles(comp.File("/var").get_files, "system.log")

    s = ""
    if count != 1 then s = "s"
    print(color.apply(color.SUCCESS, "[Cleanup]") + " Found and deleted " + count + " potentially dangerous file" + s)
  end if
end function

// Remove permissions from all but a few files
lockdown = function()
  chmod("u-wrx", "/", true)
	chmod("g-wrx", "/", true)
	chmod("o-wrx", "/", true)

  chmod("g+x", "/bin/sudo")
  chmod("g+x", "/bin/ssh") // allow bounce connections from Map
  chmod("g+x", "/usr/bin/CodeEditor.exe") // allow Manual view source button
  chmod("g+x", "/usr/bin/Terminal.exe") // allow for sudo
  chmod("g+x", "/usr/bin/Manual.exe") // allow Taskbar Help
  chmod("g+x", "/usr/bin/Settings.exe") // allow Taskbar Preferences

  chown("root", "/", true)
  chgrp("root", "/", true)

  print(color.apply(color.SUCCESS, "[Lockdown]") + " Restricted permissions")
end function

hasParam = function(targetParam)
  for param in params
    if param == targetParam then return true
  end for
  return false
end function


if (hasParam("-h") or hasParam("--help")) then
  exit("Usage: <b>lockdown [opt: -w, --watch]</b>")
end if

globals.background = false

if hasParam("-w") or hasParam("--watch") then
  globals.background = true

  // Run lockdown once to ensure program doesn't exit
  // before perms are replaced after removing all of them
  lockdown

  // Delete log file once, but not each loop
  // Deleting it creates a new log so this would delete infinitely
  deleteMatchingFiles(get_shell.host_computer.File("/var").get_files, "system.log")
  print("Watching files...")

  while true
    cleanup
  end while
else
  cleanup
  lockdown
  print(color.apply(color.INFO, "Lockdown Complete"))
end if
