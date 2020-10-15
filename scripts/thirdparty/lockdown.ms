runCamouflage = function()
	//command: chgrp
	if params.len < 2 or (params.len == 3 and params[0] != "-R") then exit(command_info("chgrp_usage"))
	
	group = params[0]
	pathFile = params[1]
	isRecursive = 0
	
	if params.len == 3 then
		group = params[1]
		pathFile = params[2]
		isRecursive = 1
	end if
	
	file = get_shell.host_computer.File(pathFile)
	if file == null then exit("chgrp: file not found: "+pathFile)
	output = file.set_group(group, isRecursive)
	if output then print(output)
	
end function


init = function()
	chmod("u-wrx", "/", true)
	chmod("o-wrx", "/", true)
	chmod("g-wrx", "/", true)
	
	
	if (params.len==1 and params[0]=="-u") then
		chmod("g+wrx", "/", true)
	else if (get_shell.host_computer.File("/usr/bin/Manual.exe")!=null) then
		chmod("g+x", "/bin/sudo", false)
		chmod("g+x", "/bin/ssh", false) //needed if Map.exe is used
		chmod("g+x", "/usr/bin/Browser.exe", false)
		chmod("g+x", "/usr/bin/Mail.exe", false)
		chmod("g+x", "/usr/bin/Terminal.exe", false)
		chmod("g+x", "/usr/bin/Manual.exe", false)
		chmod("g+x", "/usr/bin/CodeEditor.exe", false)
		chmod("g+x", "/usr/bin/Map.exe", false)
		//chmod("g+rw", home_dir, false)
		
	end if
	
	chown("root", "/", true)
	chgrp("root", "/", true)
	
	reorderBin()
	
end function


reorderBin = function()
	//binFiles = ["cd", "ls", "ps", "clear", "pwd", "ifconfig", "iwconfig", "iwlist", "cat", "rm", "mv", "cp", "ssh", "ftp", "mkdir", "rmdir", "chmod", "reboot", "scanLan", "whois", "sudo", "useradd", "userdel", "passwd", "nslookup", "build", "touch", "chown", "chgrp", "groupadd", "groupdel", "groups", "kill", "airmon", "aireplay", "aircrack"]
	binFiles = ["chgrp", "groupadd", "groupdel", "groups", "kill", "airmon", "aireplay", "aircrack"]
	
	for binName in binFiles
		moveFile("/bin/", binName, "/bin/", "."+binName)
		moveFile("/bin/", "."+binName, "/bin/", binName)
	end for
	
end function


moveFile = function(originalPath, originalFileName, destPath, destFileName)
	file = get_shell.host_computer.File(originalPath+"/"+originalFileName)
	if (file==null) then
		return
	end if
	
	file.move(destPath, destFileName)
end function


chmod = function(permissions, filePath, isRecursive=false)
	file = get_shell.host_computer.File(filePath)
	if file==null then 
		//print("chmod: can't find " + filePath)
		return
	end if
	
	permissionType = ""
	
	if (permissions.indexOf("+")!=null) then
		permissionType = "+"
		permissionsList = permissions.split("\+")
	else if (permissions.indexOf("-")!=null) then
		permissionType = "-"
		permissionsList = permissions.split("\-")
	end if
	
	output = ""
	for userType in permissionsList[0]
		newPermission = userType+permissionType+permissionsList[1]
		output = output + file.chmod(newPermission, isRecursive) + "\n"
	end for
	if output then 
		//print("chmod="+filePath+" "+permissions+" "+isRecursive+" "+output) 
	end if
	
end function


chown = function(owner, filePath, isRecursive=false)
	file = get_shell.host_computer.File(filePath)
	if (file == null) then 
		print("chown: file not found: "+filePath)
	else
		output = file.set_owner(owner, isRecursive)
		if output then 
			//print("owner "+filePath+" "+owner+" "+output)
		end if
	end if
end function


chgrp = function(newGroup, filePath, isRecursive=false)
	file = get_shell.host_computer.File(filePath)
	
	if file == null then 
		print("chgrp: file not found: "+filePath)
	else
		output = file.set_group(newGroup, isRecursive)
		if output then 
			//print("chgrp output="+filePath+" "+newGroup+" "+output)
		end if
	end if
end function


init()
runCamouflage()



///created by D13S3L

//  ________   ____  _____     _______  ______ .____     
//  \______ \/_   \/____  \  /  ____/ /_____  \\    \    
//   \    \ \ \   \ _(__  < \_____  \   _(__  <\    \    
//   \    ` \ \   \/       \/       \ /        \    \___ 
//  /_____  / \_  /______  /_______  /_______  /_____  /
//       |/    |/       |/        |/        |/      |/
