if params.len != 1 or params[0] == "-h" or params[0] == "--help" or params[0] == "help" then exit(command_info("decipher_usage"))
cryptools = include_lib("/lib/crypto.so")
if not cryptools then exit("<color=#ff0000>Error: Missing crypto library</color>")

getPassword = function(userPass)
	print("\nDeciphering " + userPass[0] + "...")
	password = cryptools.decipher(userPass[0], userPass[1])
	return password
end function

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
	if elapsedGMin < 1 then elapsedGMin = elapsedGMin + 1440
	elapsedRSec = elapsedGMin * 4
	
	Timer.elapsedSec = elapsedRSec
	return elapsedRSec
end function

timer = new Timer
timer.start()

colors = {}
colors.DANGER = "#ff0000"
colors.SUCCESS = "#00ff66"
colors.INFO = "#ffcc00"
// <color> does not like newlines, only works for a single line
color = function(hex, text)
	if not hex[0] == "#" then hex = "#" + hex
	if not hex.len == 7 then return text
	
	return "<color=" + hex + ">" + text + "</color>"
end function

filename = params[0]
file = get_shell.host_computer.File(filename)
if not file then exit(color(colors.DANGER, "Can't find " + filename))
if not file.has_permission("r") then exit(color(colors.DANGER, "Can't read file, Permission denied"))
if file.content.len == 0 then exit(color(colors.DANGER, "File is empty"))

lines = file.content.split("\n")
userPassArr = []

// Iterate through each line of file
i = 0
for line in lines
	if line.len > 0 then			
		userPass = line.split(":")
		user = userPass[0]
		
		if userPass.len == 2 and userPass[1].len == 32 then
			password = getPassword(userPass)
			
			if not password then
				print(color(colors.INFO, "Couldn't find password for " + user))
			else
				print(color(colors.SUCCESS, "Password found! => " + user + ":" + password))
				obj = {}
				obj.lineIndex = i
				obj.user = user
				obj.pass = password
				userPassArr.push(obj)
			end if
		end if
	end if
	i = i + 1
end for

print("\nDone, finished in " + timer.stop() + " seconds")
printStr = ""

if userPassArr.len < 1 then exit(color(colors.INFO, "No passwords found :("))

// Construct output string and replace deciphered lines for updating file
for up in userPassArr
	decipheredLine = up.user + ":" + up.pass
	printStr = printStr + color(colors.SUCCESS, decipheredLine) + "\n"
	
	// Replace line with deciphered credentials
	lines[up.lineIndex] = decipheredLine
end for
printStr = printStr[:-2] // remove trailing "\n"

hr = "\n" + color(colors.SUCCESS, ">>>") + "\n"

print(userPassArr.len + " passwords deciphered!")
print(hr + color(colors.SUCCESS, printStr) + hr)

// Update file with decrypted passwords
if not file.has_permission("w") then exit(color(colors.DANGER, "Can't write to file, Permission denied"))
print("Updating " + file.name + " with deciphered passwords")
file.set_content(lines.join("\n"))
print("Done.")
