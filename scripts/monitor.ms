getFiles = function(dir, keyword)
  files = dir.get_files
	res = []
  
  for file in files
    if keyword == "all" or file.path.indexOf(keyword) then
      res.push(file)
    end if
  end for

	return res
end function

getFolders = function(dir, keyword)
  folders = dir.get_folders
	res = []
  
  for folder in folders
    if keyword == "all" or folder.path.indexOf(keyword) then
      res.push(folder) 
    end if

    res = res + getFiles(folder, keyword)
    res = res + getFolders(folder, keyword)
  end for

	return res
end function

dirSearch = function(rootDir, keyword = "all")
	return getFolders(rootDir, keyword)
end function

getAllFiles = function()
	return dirSearch(get_shell.host_computer.File("/"))
end function

getTimeStr = function()
  return current_date.split(" ")[1]
end function

green = function(s)
  print("<color=green>[" + getTimeStr + "] " + s)
end function

red = function(s)
  print("<color=red>[" + getTimeStr + "] " + s)
end function

checkFiles = function(lastFiles)
  ignoreFiles = ["/var/system.log"]
  currentFiles = getAllFiles

  // Check file changes (Deletions)
  i = 0
  while i < lastFiles.len
    last = lastFiles[i]
    match = false
    for curr in currentFiles
      if last.path == curr.path then
        match = true
        break
      end if
    end for
    if match then
      i = i + 1
    else
      red("File deleted: " + last.path)
      lastFiles.remove(i)
    end if
  end while

  // Check file changes (Creations)
  for curr in currentFiles
    match = false
    for last in lastFiles
      if last.path == curr.path then
        match = true
        break
      end if
    end for
    if not match and ignoreFiles.indexOf(curr.path) == null then
      red("File created: " + curr.path)
      if user_input("<color=yellow>Delete? Y/n >").lower == "n" then
        lastFiles.push(curr)
        green("File allowed")
      else
        curr.delete
        green("File deleted")
      end if
    end if
  end for
end function

getProcs = function()
  procs = []
  for p in get_shell.host_computer.show_procs.split("\n")
    if p.indexOf("USER") == 0 then continue
    split = p.split(" ")
    procs.push({ "pid": split[1].to_int, "user": split[0], "program": split[-1] })
  end for
  return procs
end function

checkProcs = function(allowedProcs)
  // Find and kill new procs
  for proc in getProcs
    isAllowed = false
    for allowed in allowedProcs
      if proc.pid == allowed.pid then isAllowed = true
    end for
    if isAllowed then continue
    get_shell.host_computer.close_program(proc.pid)
    red("Killed new process: " + proc.pid + " " + proc.user + " " + proc.program)
  end for

  // Find killed procs
  i = 0
  while i < allowedProcs.len
    allowed = allowedProcs[i]
    noChange = false
    for proc in getProcs
      if proc.pid == allowed.pid then noChange = true
    end for
    if noChange then
      i = i + 1
    else
      red("Process killed: " + allowed.pid + " " + allowed.user + " " + allowed.program)
      allowedProcs.remove(i)
    end if
  end while
end function

clear_screen
print("Monitor: watching...")
allowedProcs = getProcs
lastFiles = getAllFiles

while 1
  checkProcs(allowedProcs)
  checkFiles(lastFiles)
  wait
end while
