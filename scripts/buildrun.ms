if params.len < 1 then exit("Usage: buildrun [.src path] [run args]")

getRunArgs = function()
	args = ""
	i = 1
	while i < params.len
		args = args + params[i] + " "
		i = i + 1
	end while
	return args.trim
end function

build = function(srcFilePath)
	print("Building " + srcPath + "...")
	error = get_shell.build(srcFilePath, "/bin")

	if error.len > 0 then
		print("<color=#ff0044>Build error: " + error + "</color>")
		return false
	end if

	print("Build successful at " + current_date.split(" ")[-1])
	return true
end function

run = function(binFileName, args)
	print("Running >> <b>" + binFileName + " " + args + "</b>")
	get_shell.launch("/bin/" + binFileName, args)
end function

buildRun = function(srcPath)
	srcFile = get_shell.host_computer.File(srcPath)
	if not srcFile then exit("<color=#ff4488>File not found</color>")

	runArgs = getRunArgs
	binFileName = srcPath.split("/")[-1:][0].remove(".src")

	while true
		if build(srcFile.path) then run(binFileName, runArgs)
		user_input("\n<color=#4488ff><b>Press Enter to rebuild and run, Ctrl+C to exit</b></color>")
	end while
end function


buildRun(params[0])