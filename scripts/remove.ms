if params.len < 1 then
  print("<b>Usage: remove [query] [opt: path]</b>")
  exit("<b>If no path is supplied, current directory is used</b>")
end if

Timer = {}
Timer.start = function()
	hrMin = current_date.split(" ")[-1].split(":")
	min = hrMin[1].to_int + (hrMin[0].to_int * 60)
	
	Timer.startTime = min
end function
Timer.stop = function()
	hrMin = current_date.split(" ")[-1].split(":")
	gameMin = hrMin[1].to_int + (hrMin[0].to_int * 60)
	
	elapsedGMin = gameMin - Timer.startTime
	if elapsedGMin < 0 then elapsedGMin = elapsedGMin + 1440
	elapsedRSec = elapsedGMin * 4
	
	Timer.elapsedSec = elapsedRSec
	return elapsedRSec
end function

deleteFiles = function(filesArr)
	for file in filesArr
		file.delete
	end for
	return filesArr.len
end function

currentPath = get_shell.host_computer.current_path
query = params[0]
rmPath = currentPath
if params.len > 1 then
	rmPath = params[1]
	if not rmPath[0] == "/" then rmPath = currentPath + "/" + rmPath
end if

files = []
matchedFiles = []
dir = get_shell.host_computer.File(rmPath)

if dir then files = dir.get_files
i = 1
for file in files
	if file.name.indexOf(query) > -1 and file.has_permission("w") then
		print("[" + i + "] " + file.name)
		matchedFiles.push(file)
		i = i + 1
	end if
end for

if matchedFiles.len < 1 then exit("No files found")

userInput = user_input("Hit Enter to delete all")

timer = new Timer
timer.start
numDeleted = 0

if userInput == "" then
	numDeleted = deleteFiles(matchedFiles)
else if userInput.to_int -1 > -1 and userInput.to_int < matchedFiles.len then
	numDeleted = deleteFiles([ matchedFiles[userInput.to_int -1] ])
end if

print("Done, deleted " + numDeleted + " files in " + timer.stop + " seconds")
