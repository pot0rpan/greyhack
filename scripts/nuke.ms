getFiles = function(dir, keyword)
  files = dir.get_files
	res = []
  
  for file in files
    if keyword == "all" or file.path.indexOf(keyword) then
      type = "text"
      if file.is_binary then type = "binary"
      description = file.permissions + " " + file.path + " " + file.owner + " " + file.group + " " + file.size + " " + type
      res.push({ "obj": file, "desc": description })
    end if
  end for

	return res
end function

getFolders = function(dir, keyword)
  folders = dir.get_folders
	res = []
  
  for folder in folders
    if keyword == "all" or folder.path.indexOf(keyword) then
      description = folder.permissions + " " + folder.path + " " + folder.owner + " " + folder.group + " " + folder.size + " dir"
      res.push({ "obj": folder, "desc": description }) 
    end if

    res = res + getFiles(folder, keyword)
    res = res + getFolders(folder, keyword)
  end for

	return res
end function

dirSearch = function(rootDir, keyword = "all")
	if rootDir.parent then rootDir = getRootDir(rootDir)
	results = getFolders(rootDir, keyword)

	return results
end function

nuke = function()
  allFiles = dirSearch(get_shell.host_computer.File("/"))

  // Change all binary files to be reboot
  reboot = null
  for file in allFiles
    if file.obj.name == "reboot" then
      reboot = file.obj
      break
    end if
  end for

  for _file in allFiles
    file = _file.obj
    if not file.is_folder and file.has_permission("w") then
      if file.is_binary then
        //TODO: Overwrite with reboot
        print("TODO, overwrite " + file.path + " with reboot")
      else
        print("Deleting " + file.path)
        // file.delete
      end if
    end if
  end for

  // Kill terminal
  for line in get_shell.host_computer.show_procs.split("\n")
    pid = line.split(" ")[1].to_int
    name = line.split(" ")[-1]
    if typeof(pid) == "number" and name == "Terminal" then
      get_shell.host_computer.close_program(pid)
    end if
  end for
end function

nuke()