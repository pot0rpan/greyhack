if params.len < 1 or params[0] == "-h" or params[0] == "--help" or params[0] == "help" or not is_valid_ip(params[0]) then
	print("<b>Usage: getem [ip_address] [opt: space separated options]</b>")
	print("<b>No options are necessary, will instead ask during runtime</b>")
	print("<b>Available options, lower case to run, capital to skip:</b>")
	print("<b>-d,        -D  =>  Decipher root password if found</b>")
	print("<b>-s,        -S  =>  Save all found info to file</b>")
	print("<b>-q,        -Q  =>  Search for specific files with found shells</b>")
	print("<b>-c <pass>, -C  =>  Attempt to change passwords if possible</b>")
	print("<b>-b <path>, -B  =>  Attempt to brute force root ssh with dictionary file</b>")
	exit
end if

metaPath = "/lib/metaxploit.so"
meta = include_lib(metaPath)
if not meta then
	metaPath = get_shell.host_computer.current_path + "/metaxploit.so"
	meta = include_lib(metaPath)
end if
if not meta then exit("Error: Can't find metaxploit library in the /lib path or the current folder")
crypto = include_lib("/lib/crypto.so")
if not crypto then
	currentPath = get_shell.host_computer.current_path
	crypto = include_lib(currentPath + "/crypto.so")
end if

colors = {}
colors.DANGER = "#ff0000"
colors.SUCCESS = "#00ff66"
colors.INFO = "#ffcc00"
colors.PRIMARY = "#0044ff"
// <color> does not like newlines, only works for a single line
color = function(hex, text)
	if not hex[0] == "#" then hex = "#" + hex
	if not hex.len == 7 then return text
	
	return "<color=" + hex + ">" + text + "</color>"
end function

filterDuplicates = function(newData, existingData)
	if newData.len < 0 then return null
	filtered = []

	for n in newData
		exists = false
		if n == "" then exists = true
		for e in existingData
			if n == e then exists = true
		end for
		if not exists then filtered.push(n)
	end for

	return filtered
end function

getConfigCredentials = function(cfgFolder)
	credentials = {}
	credentials.banks = null
	credentials.mails = null

	for file in cfgFolder.get_files
		if file.has_permission("r") then
			if file.name == "Bank.txt" then credentials.banks = file.content.split("\n")
			if file.name == "Mail.txt" then credentials.mails = file.content.split("\n")
		end if
	end for

	return credentials
end function

// Get all useful credentials from target starting with any file
// Returns passwd, bank, and mail in credentials object
getCredentials = function(file)
	etc = null
	root = null
	home = null
	lib = null

	credentials = {}
	credentials.passwds = []
	credentials.banks = []
	credentials.mails = []
	credentials.libs = []

	// Walk file up to topmost level
	while not file.path == "/"
		file = file.parent
	end while

	// Get folders of interest
	for folder in file.get_folders
		if folder.path == "/etc" then
			etc = folder
		else if folder.path == "/root" then
			root = folder
		else if folder.path == "/home" then
			home = folder
		else if folder.path == "/lib" then
			lib = folder
		end if
	end for

	// /etc/passwd
	if etc then
		for file in etc.get_files
			if file.name == "passwd" and file.has_permission("r") then credentials.passwds = credentials.passwds + filterDuplicates(file.content.split("\n"), credentials.passwds)
		end for
	end if
	
	// /root/Config
	if root then
		for folder in root.get_folders
			if folder.name == "Config" then
				creds = getConfigCredentials(folder)
				if creds.banks then credentials.banks = credentials.banks + filterDuplicates(creds.banks, credentials.banks)
				if creds.mails then credentials.mails = credentials.mails + filterDuplicates(creds.mails, credentials.mails)
			end if
		end for
	end if
	
	// /home/USER/Config
	if home then
		for user in home.get_folders
			for folder in user.get_folders
				if folder.name == "Config" then
					creds = getConfigCredentials(folder)
					if creds.banks then credentials.banks = credentials.banks + filterDuplicates(creds.banks, credentials.banks)
					if creds.mails then credentials.mails = credentials.mails + filterDuplicates(creds.mails, credentials.mails)
				end if
			end for			
		end for
	end if

	// /lib
	if lib then
		foundLibs = []
		for file in lib.get_files
			metaLib = meta.load(file.path)
			if metaLib then
				fileInfo = metaLib.lib_name + " " + metaLib.version
				foundLibs.push(fileInfo)
			end if
		end for
		credentials.libs = credentials.libs + foundLibs
	end if

	return credentials
end function

getFile = function(dir, keyword)
  files = dir.get_files
	res = []
  
  for file in files
    if keyword == "all" or file.path.indexOf(keyword) then
			res.push(file.permissions + " " + file.path + " " + file.owner + " " + file.size)
    end if
  end for

	return res
end function

getFolder = function(dir, keyword)
  folders = dir.get_folders
	res = []
  
  for folder in folders
    if keyword == "all" or folder.path.indexOf(keyword) then
			res.push(folder.permissions + " " + folder.path + " " + folder.owner + " " + folder.size)
    end if

    res = res + getFile(folder, keyword)
    res = res + getFolder(folder, keyword)
  end for

	return res
end function

dirSearch = function(shell, dir, keyword)
	print("\nSearching...")
	dir1 = shell.host_computer.File(dir)
	results = getFolder(dir1, keyword)

	return results
end function

tryBruteForce = function(portNum, dictPath)
	if portNum then
		dictPath = options.dictPath

		if dictPath == null then
			print("Try to brute force root ssh using dictionary file?")
			dictPath = user_input("File path/Enter to skip: ")
		end if

		if dictPath and not dictPath == "" then
			shell = get_shell
			dict = shell.host_computer.File(dictPath)
			passwords = []
			if not dict then
				print(color(colors.INFO, "File not found"))
			else
				success = false
				passwords = dict.content.split("\n")
				print("Trying " + passwords.len + " passwords...")

				for pass in passwords
					_shell = shell.connect_service(ip, portNum, "root", pass)
					if typeof(_shell) == "shell" then
						print(color(colors.SUCCESS, "Root shell obtained!"))
						print(color(colors.SUCCESS, "ssh root@" + pass + " " + ip + " " + portNum))

						__shell = {}
						__shell.shell = _shell
						__shell.isRoot = true
						__shell.type = "ssh"

						data = {}
						data.shell = __shell
						data.rootPass = pass
						data.creds = null

						print("\nHit enter to start terminal,")
						startTerminal = user_input("or any other input to collect info with shell:") == ""

						if startTerminal then
							print("Launching...")
							_shell.start_terminal
						else
							print("Gathering credentials...")
							creds = getCredentials(_shell.host_computer.File("/"))
						
							if creds.passwds then
								creds.passwds[0] = "root:" + data.rootPass
							end if

							data.creds = creds
							return data
						end if
					end if
				end for
				if not data.rootPass then print(color(colors.INFO, "Brute force failed") + "\n")
			end if
		end if
	end if
	return null
end function

tryMetaxploit = function(meta, ip, ports, newPass)
	data = {}
	data.passwds = []
	data.banks = []
	data.mails = []
	data.libs = []
	data.shells = []
	data.rootPass = null
	data.exploits = []

	print("\nTrying to gain access with metaxploit")
	print("Found " + ports.len + " ports, scanning for vulnerabilities...")

	// Loop through all vulnerable memory addresses of all
	// open port libraries to get info and shell access
	for port in ports
		portExploits = {}
		portExploits.port = port.port_number
		portExploits.exploits = []

		print("\n" + color(colors.PRIMARY, "Trying port " + port.port_number))
		netSession = meta.net_use(ip, port.port_number)
		if not netSession then
			print(color(colors.INFO, "Metaxploit error: Can't connect to net session"))
		else
			metaLib = netSession.dump_lib
			libInfo = metaLib.lib_name + " " + metaLib.version
			data.libs.push(libInfo)
			print("Scanning for vulnerabilities for " + libInfo)
			mems = meta.scan(metaLib)
			
			// Iterate through each mem addr, scanning for and testing vulns
			for mem in mems
				print("\n<b>" + mem + "</b>")
				scanRes = meta.scan_address(metaLib, mem)
				
				// Get unsecure values
				_vals = scanRes.split("Unsafe check: ")[1:]
				for _val in _vals
					val = _val.split("<b>")[1].split("</b>")[0]
					
					print("Trying exploit: " + mem + ":" + val)
					res = metaLib.overflow(mem, val)
					exploitInfo = mem + " " + val
					if res then
						if typeof(res) == "computer" then
							print(color(colors.SUCCESS, "Found computer object!"))
							exploitInfo = exploitInfo + " computer"
							creds = getCredentials(res.File("/"))
							if creds.passwds then data.passwds = data.passwds + filterDuplicates(creds.passwds, data.passwds)
							if creds.banks then data.banks = data.banks + filterDuplicates(creds.banks, data.banks)
							if creds.mails then data.mails = data.mails + filterDuplicates(creds.mails, data.mails)
							if creds.libs then data.libs = data.libs + filterDuplicates(creds.libs, data.libs)

						else if typeof(res) == "file" then
							print(color(colors.SUCCESS, "Found file: " + res.path + "!"))
							exploitInfo = exploitInfo + " file"
							creds = getCredentials(res)
							if creds.passwds then data.passwds = data.passwds + filterDuplicates(creds.passwds, data.passwds)
							if creds.banks then data.banks = data.banks + filterDuplicates(creds.banks, data.banks)
							if creds.mails then data.mails = data.mails + filterDuplicates(creds.mails, data.mails)
							if creds.libs then data.libs = data.libs + filterDuplicates(creds.libs, data.libs)

						else if typeof(res) == "shell" then
							print(color(colors.SUCCESS, "Found shell access [" + (shells.len + 1) + "]!"))
							exploitInfo = exploitInfo + " shell"
							_shell = {}
							_shell.shell = res
							_shell.isRoot = false
							_shell.type = null

							libName = metaLib.lib_name
							if libName[:3] == "lib" and libName[-3:] == ".so" then _shell.type = libName[3:-3]

							creds = getCredentials(res.host_computer.File("/"))
							if creds.passwds then data.passwds = data.passwds + filterDuplicates(creds.passwds, data.passwds)
							if creds.banks then data.banks = data.banks + filterDuplicates(creds.banks, data.banks)
							if creds.mails then data.mails = data.mails + filterDuplicates(creds.mails, data.mails)
							if creds.libs then data.libs = data.libs + filterDuplicates(creds.libs, data.libs)

							// Guess if shell has root privelages
							// Terminal prints actual privelages obtained, but not accessible from here
							wPassword = res.host_computer.File("/etc/passwd").has_permission("w")
							wRootConfig = res.host_computer.File("/root/Config").has_permission("w")
							if creds.passwds and wPassword and wRootConfig then _shell.isRoot = true

							data.shells.push(_shell)
						end if // typeof res
					else if newPass then
						res = metaLib.overflow(mem, val, newPass)
						if res then
							print(color(colors.SUCCESS, "Password changed to '" + newPass + "'"))
							exploitInfo = exploitInfo + " password"
							data.rootPass = newPass
						end if
					end if // res
					portExploits.exploits.push(exploitInfo)
				end for // _val in _vals
			end for // mem in mems
		end if // port worked
		data.exploits.push(portExploits)
	end for // port
	
	if data.rootPass and data.passwds then
		data.passwds[0] = "root:" + data.rootPass
	end if

	if data.passwds or data.banks or data.mails or data.libs or data.shells then return data
	return null
end function

decipherPass = function(crypto, user, pass)
	print("\nDeciphering root password...")
	decipheredPass = crypto.decipher(user, pass)

	if decipheredPass then
		print(color(colors.SUCCESS, "Success! root:" + decipheredPass))
		return decipheredPass
	end if

	return null
end function

saveToFile = function(ip, passwds, banks, mails, libs, exploits)
	comp = get_shell.host_computer
	savePath = get_shell.host_computer.current_path
	if not comp.File(savePath + "/getem") then comp.create_folder(savePath, "getem")
	savePath = savePath + "/getem"
	file = comp.File(savePath + "/getem.txt")

	if not file then
		comp.touch(savePath, "getem.txt")
		file = comp.File(savePath + "/getem.txt")
	end if
	if file then
		exploitsString = "MEMORY VALUE SUCCESS_TYPE\n"
		for portExp in exploits
			exploitsString = exploitsString + "\nPort:" + portExp.port + "\n"
			for exp in portExp.exploits
				exploitsString = exploitsString + exp + "\n"
			end for
		end for
		file.set_content("getem " + ip + "\n\nLIBS:\n" + format_columns(libs.join("\n")) + "\n\nPASSWD:\n" + passwds.join("\n") + "\n\nBANK:\n" + banks.join("\n") + "\n\nMAIL:\n" + mails.join("\n") + "\n\nEXPLOITS:\n" + format_columns(exploitsString))
		print("getem.txt saved in current directory")
	end if
end function

searchDisplayDownload = function(shells)
	print("\nCheck shell for access to specific files?")
	print(color(colors.INFO, "(!) Look for <b>""Found shell access!""</b> output above for ACTUAL shell privelages"))
	print(color(colors.INFO, "(!) Privelage obtained is not accessible to program, so this is just an educated guess"))

	i = 1
	for shell in shells
		priv = "guest"
		type = shell.type
		if not type then type = "???"
		if shell.isRoot then priv = "root"
		print("[" + i + "] " + type + " " + priv)
		i = i + 1
	end for
	print("Enter shell index followed by a search query, or hit Enter to skip")
	print("If query is omitted, all accessible files are listed")
	indexQuery = user_input("Example: <b>2 system.log</b>: ")
	if indexQuery == "" then return true
	indexQuery = indexQuery.split(" ")

	shellIndex = indexQuery[0].to_int - 1
	if shellIndex < 0 or shellIndex >= shells.len then
		print(color(colors.INFO, "(!) Invalid shell index"))
		return
	end if
	remoteShell = shells[shellIndex].shell.host_computer

	// Search for all files that match query
	query = "all"
	output = "[i] PERMISSIONS FILE OWNER SIZE\n"
	if indexQuery.len < 2 then
		print("Displaying all files accessible from shell [" + (shellIndex + 1) + "]")
	else
		query = indexQuery[1]
	end if
	results = dirSearch(shells[shellIndex].shell, "/", query)
	if not results.len then
		print(color(colors.INFO, "No files found"))
	else
		print(color(colors.SUCCESS, results.len + " files found!"))
		i = 1
		for res in results
			output = output + "[" + i + "] " + res + "\n"
			i = i + 1
		end for
		print(format_columns(output))
	end if

	// Display file contents
	printIndex = user_input("\nDisplay file contents? Index/Enter to skip: ").to_int - 1
	while printIndex > -1 and printIndex < results.len
		path = results[printIndex].split(" ")[1]
		file = remoteShell.File(path)
		if not file then
			print(color(colors.INFO, "Couldn't load file"))
		else if not file.has_permission("r") then
			print(color(colors.INFO, "File doesn't have read permission"))
		else if file.is_binary then
			print(color(colors.INFO, "Can't read binary file"))
		else
			print("\nPrinting " + path + "\n>>>")
			print(file.content + "\n>>>")
		end if
		printIndex = user_input("\nDisplay file contents? Index/Enter to skip: ").to_int - 1
	end while

	// Download file to current directory
	print(format_columns(output))
	print("\nDownload file to <b>current_directory/getem/</b>?")
	print("Enter index of a specific file,")
	print("or 'all' to download all " + results.len + " files,")
	dlIndex = user_input("or hit Enter to skip:")

	while dlIndex == "all" or (dlIndex.to_int > 0 and dlIndex.to_int <= results.len)
		uploadShell = get_shell
		uploadComp = uploadShell.host_computer
		uploadPath = uploadComp.current_path
		if not uploadComp.File(uploadPath + "/getem") then uploadComp.create_folder(uploadPath, "getem")
		uploadPath = uploadPath + "/getem"

		if dlIndex == "all" then
			// download all
			doDl = user_input(color(colors.INFO, results.len + " files selected for download, Enter to confirm/anything else to skip"))
			if doDl == "" then
				print("Downloading all files to " + uploadPath)
				for res in results
					filePath = res.split(" ")[1]
					file = remoteShell.File(filePath)
					if not file then
						print(color(colors.INFO, "Couldn't load file"))
					else if not file.has_permission("r") then
						print(color(colors.INFO, "File doesn't have read permission"))
					else
						print("\nDownloading " + filePath)
						if remoteShell.type == "ssh" then
							remoteShell.scp_upload(filePath, uploadPath, uploadShell)
						else if remoteShell.type == "ftp" then
							remoteShell.put(filePath, uploadPath, uploadShell)
						end if
					end if
				end for
				print("Done.")
			end if
		else if dlIndex.to_int > 0 and dlIndex.to_int <= results.len then
			// download single file
			dlIndex = dlIndex.to_int
			filePath = results[dlIndex - 1].split(" ")[1]
			file = remoteShell.File(filePath)
			if not file then
				print(color(colors.INFO, "Couldn't load file"))
			else if not file.has_permission("r") then
				print(color(colors.INFO, "File doesn't have read permission"))
			else
				print("\nDownloading " + filePath)
				if remoteShell.type == "ssh" then
					remoteShell.scp_upload(filePath, uploadPath, uploadShell)
				else if remoteShell.type == "ftp" then
					remoteShell.put(filePath, uploadPath, uploadShell)
				end if
			end if
		end if
		print("\nEnter index of a specific file,")
		print("or 'all' to download all " + results.len + " files,")
		dlIndex = user_input("Or hit Enter to skip:")
	end while
end function

startTerminal = function(shells)
	print("\nConnect to shell and launch terminal?")
	print("Look for <b>""Found shell access!""</b> output above for ACTUAL shell privelages")
	print("Privelage obtained is not accessible to program, so this is just an educated guess")
	i = 1
	for shell in shells
		priv = "guest"
		type = shell.type
		if not type then type = "???"
		if shell.isRoot then priv = "possible root"
		print("[" + i + "] " + type + " " + priv)
		i = i + 1
	end for

	if passwds.len then
		print(color(colors.INFO, "(!) Remember to <b>sudo -s</b> and clear logs once you get in!"))
		if not rootPass then 
			print(color(colors.INFO, "(!) You may want to decipher the root password before connecting"))
			print(color(colors.INFO, "(!) Root credentials are: <b>" + passwds[0] + "</b>"))
		else
			print(color(colors.INFO, "(!) Root password is: <b>" + rootPass + "</b>"))
		end if
	end if
	if shells.len then print(color(colors.INFO, "(!) Hurry, there are already multiple <b>Shell obtained</b> logs on target machine!"))
	shellIndex = user_input("Select shell to try, or hit Enter to exit: ").to_int - 1

	if shellIndex > -1 and shellIndex < shells.len then shells[shellIndex].shell.start_terminal
end function


print("\n" + color(colors.DANGER, ".                             *     "))
print(color(colors.DANGER, ".(             *   )        (  `    "))
print(color(colors.DANGER, ".)\ )    (   ` )  /(   (    )\))(   "))
print(color(colors.DANGER, "(()/(    )\   ( )(_))  )\  ((_)()\  "))
print(color(colors.DANGER, "./(_))_ ((_) (_(_())  ((_) (_()((_) "))
print(color(colors.DANGER, "(_)) __|| __||_   _|  | __||  \/  | "))
print(color(colors.DANGER, ". | (_ || _|   | |    | _| | |\/| | "))
print(color(colors.DANGER, ".  \___||___|  |_|    |___||_|  |_| "))

metaMetaLib = meta.load(metaPath)
print("<b>Using: " + metaMetaLib.lib_name + " " + metaMetaLib.version + "</b>\n")

ip = params[0]
router = get_router(ip)
if not router then exit(color(colors.DANGER, "Could not connect to IP"))
ports = router.used_ports
passwds = []
banks = []
mails = []
shells = []
libs = []
exploits = []
rootPass = null

options = {}
options.decipher = null
options.save = null
options.skipSearch = null
options.newPass = null
options.dictPath = null

// Populate options obj with parameter values if present
paramOpts = []
if params.len > 1 then paramOpts = params[1:]
i = 0
while i < paramOpts.len
	opt = paramOpts[i]
	if opt == "-d" then options.decipher = true
	if opt == "-D" then options.decipher = false
	if opt == "-s" then options.save = true
	if opt == "-S" then options.save = false
	if opt == "-q" then options.skipSearch = false
	if opt == "-Q" then options.skipSearch = true
	if opt == "-c" and paramOpts.len > i + 1 then
		i = i + 1
		options.newPass = paramOpts[i]
	end if
	if opt == "-C" then options.newPass = false
	if opt == "-b" and paramOpts.len > i + 1 then
		i = i + 1
		options.dictPath = paramOpts[i]
	end if
	if opt == "-B" then options.dictPath = false
	i = i + 1
end while

// Attempt root dictionary attack if ssh port exists
// If successfuly finds root credentials from this shell,
// the following metaxploit technique is skipped
if not options.dictPath == false and ports.len then
	data = null

	for port in ports
		if router.port_info(port).split(" ")[0] == "ssh" then data = tryBruteForce(port.port_number, options.dictPath)
	end for

	if data then
		if data.shell then shells.push(data.shell)
		if data.rootPass then rootPass = data.rootPass
		if data.creds then
			if data.creds.passwds then passwds = data.creds.passwds
			if data.creds.banks then banks = data.creds.banks
			if data.creds.mails then mails = data.creds.mails
			if data.creds.libs then libs = data.creds.libs
		end if
	end if
end if

// Attempt to change password 
if options.newPass == null then
	newPass = user_input("Attempt to change root/user password? newPass/Enter to skip:")
	if not newPass == "" then options.newPass = newPass
end if

// Try metaxploit if brute force failed or skipped
if not rootPass then
	data = tryMetaxploit(meta, ip, ports, options.newPass)
	if data then
		if data.passwds then passwds = passwds + data.passwds
		if data.banks then banks = banks + data.banks
		if data.mails then mails = mails + data.mails
		if data.libs then libs = libs + data.libs
		if data.shells then shells = shells + data.shells
		if data.rootPass then rootPass = data.rootPass
		if data.exploits then exploits = data.exploits
	end if
end if // not rootPass

print("\n\nDone, found the following:")
if passwds.len < 1 and banks.len < 1 and mails.len < 1 and shells.len < 1 and libs.len < 1 then exit(color(colors.INFO, "Nothing useful found :("))

if passwds.len then print("\nPASSWDS:\n" + passwds.join("\n"))
if banks.len then print("\nBANKS:\n" + banks.join("\n"))
if mails.len then print("\nMAILS:\n" + mails.join("\n"))
if shells.len then print("\nSHELLS:\n" + shells.len)
if libs.len then print("\nLIBS:\n" + format_columns(libs.join("\n")))

// Decipher root password for better shell
if not rootPass and crypto and passwds.len then
	decipher = "y"
	if options.decipher == null then
		print("\nDecipher root password?\nWill still need to manually <b>sudo -s</b> after opening shell")
		decipher = user_input("y/Enter to skip: ")
	end if
	if not options.decipher == null and not options.decipher then decipher = "n"
	if decipher == "y" or decipher == "Y" then
		userPass = passwds[0].split(":")
		decipheredPass = decipher(crypto, userPass[0], userPass[1])
		if decipheredPass then
			print(color(colors.SUCCESS, "Success! root:" + decipheredPass))
			passwds[0] = "root:" + decipheredPass
			rootPass = decipheredPass
		end if
	end if
end if

// Save file with info
save = "y"
if options.save == null then save = user_input("\nSave info to file? y/Enter to skip: ")
if not options.save == null and not options.save then save = "n"
if save == "y" or save == "Y" then
	saveToFile(ip, passwds, banks, mails, libs, exploits)
end if

if shells.len < 1 then exit("\n" + color(colors.INFO, "No shell access found"))
print("\n" + shells.len + " shells found!")

// Search for specific file before connecting
// Optionally display file contents or download
stop = false
while not options.skipSearch and not stop
	stop = searchDisplayDownload(shells)
end while

// Launch terminal with obtained shells
startTerminal(shells)
