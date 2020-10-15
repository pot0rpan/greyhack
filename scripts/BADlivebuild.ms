if params.len < 1 then exit("Usage: livebuild [path]")

computer = get_shell.host_computer
file = computer.File(params[0])

if not file then exit("File not found")

lastSize = file.size
lastTime = current_date.split(" ")[1].replace(":", "").to_int

while true
	thisTime = current_date.split(" ")[1].replace(":", "").to_int
	// If 5 seconds have elapsed
	if thisTime > lastTime then
		print("5 seconds elapsed")
		newFile = computer.File(params[0])
		// If file has changed
		if not newFile.size == file.size then
			print("File changed at " + thisTime)
			file = newFile
			get_shell.build(params[0], "/bin")
		end if
		lastTime = thisTime
	end if
end while
