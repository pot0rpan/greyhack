colorize = function(text, hex)
	if not hex[0] == "#" then hex = "#" + hex
	if not hex.len == 7 then return text
	
	return "<color=" + hex + ">" + text + "</color>"
end function

ip = null
user = null
pass = null
binQuery = null
libQuery = null
skipLibs = false

if params.len > 0 and (params.len < 3 or params[0] == "-h" or params[0] == "--help" or params[0] == "help") then
	print("Recommended /bin/ naming convention: `HTTP100pnuke` (PORT+VERSION+NAME)")
	exit("Usage: <b>suitcase [ip] [user] [pass] [binSearchQuery] [lib filename list]</b>")
end if

if params.len > 3 then
	if is_valid_ip(params[0]) then
		ip = params[0]
	else
		exit("Invalid IP address")
	end if
	
	user = params[1]
	pass = params[2]

	binQuery = params[3]
	skipLibs = true

	if params.len > 4 then
		libQuery = ""
		i = 4
		while i < params.len
			libQuery = libQuery + params[i] + " "
			i = i + 1
		end while
		libQuery = libQuery.trim
		if not libQuery == "" then skipLibs = false
	end if
end if

print(colorize(".              __________              ", "#0066ff"))
print(colorize("_______________|________|______________", "#0066ff"))
print(colorize("| ____ _  _ _ ___ ____ ____ ____ ____ |", "#0066ff"))
print(colorize("| [__  |  | |  |  |    |__| [__  |___ |", "#0066ff"))
print(colorize("| ___] |__| |  |  |___ |  | ___] |___ |", "#0066ff"))
print(colorize("|_____________________________________|\n", "#0066ff"))

computer = get_shell.host_computer
bins = computer.File("/bin/").get_files
programs = []
selectedPrograms = []

// Get search string
if not binQuery then binQuery = user_input("Enter search string: ")

while not binQuery == ""
	
	// Get array of /bin/ programs pertaining to the port
	for bin in bins
		if not bin.name.indexOf(binQuery) == null then
			programs.push(bin)
		end if
	end for
	
	// Have user select which ones to copy
	if programs.len then
		print(programs.len + " programs found!")
		i = 1
		for program in programs
			print("[" + i + "] " + program.name)
			i = i + 1
		end for
		print("Enter space separated list of program numbers to copy\nOr Enter to select all, or 0 to skip")
		inputString = user_input(">> ")
		if inputString == "0" then
			print("No programs selected")
		else if inputString == "" then
			print("Selected all programs")
			selectedPrograms = selectedPrograms + programs
		else
			inputIndices = inputString.split(" ")
			print(inputIndices.len + " programs selected")
			for index in inputIndices
				if index.to_int <= programs.len and index.to_int > 0 then selectedPrograms.push(programs[index.to_int - 1])
				print(programs[index.to_int - 1].name)
			end for
		end if
	else
		print("No programs found")
	end if
	programs = []
	
	if selectedPrograms.len then
		print("\nCurrently selected programs:")
		for program in selectedPrograms
			print(program.name)
		end for
	end if
	
	if inputString == "" then
		binQuery = ""
	else
		binQuery = user_input("\nEnter search string, or hit Enter when done: ")
	end if
end while

// Copy /bin/ files
if not ip then ip = user_input("\nEnter target IP address to copy files to: ").trim
if not user then user = user_input("Enter target user: ")
if not pass then pass = user_input("Enter target password: ")

print("Attempting to connect to " + ip)
host = get_shell
remote = host.connect_service(ip, 22, user, pass)
if not remote then exit(colorize("Could not get shell access", "#ff0000"))
if not remote.host_computer.File("/bin/").has_permission("w") then exit(colorize("Permission denied. No write permissions for /bin/", "#ff0000"))

count = 0
for program in selectedPrograms
	print("Copying: " + program.name + "...")
	success = host.scp_upload("/bin/" + program.name, "/bin/", remote)
	if success then count = count + 1
end for

print("Done.")
if count == 0 then
	print("No programs copied")
else
	print(count + " programs successfully copied")
end if

// Copy /lib/ dependencies
if not skipLibs and not libQuery then
	print("\nNeed any dependencies from your /lib/?")
	print("Enter space separated list of library filenames")
	libQuery = user_input("Example: <b>crypto.so</b>,\nOr hit Enter to skip:\n>> ").trim
	if not libQuery == "" then skipLibs = false
end if

if not skipLibs and not libQuery == "" then
	print("\nCopying /lib/ dependencies...")
	count = 0
	libs = libQuery.split(" ")
	if libs.len > 0 then
		if not remote.host_computer.File("/lib/").has_permission("w") then exit(colorize("Permission denied. No write permissions for /lib/", "#ff0000"))
		for lib in libs
			if not lib[-3:] == ".so" then lib = lib + ".so"
			print("Copying: " + lib + "...")
			success = host.scp_upload("/lib/" + lib, "/lib/", remote)
			if success == 1 then count = count + 1
		end for
	end if
	print("Done.")
	if count == 0 then
		print("No libraries copied")
	else
		print(count + " libraries successfully copied")
	end if
end if

print(colorize("SUITCASE DEPLOYED\n", "#0066ff"))
