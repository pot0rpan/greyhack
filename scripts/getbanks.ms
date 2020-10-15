comp = get_shell.host_computer
saveOption = false
overwriteOption = false

if params.len > 0 and (params[0] == "-h" or params[0] == "--help" or params[0] == "help") then
	exit("<b>Usage: getbanks [opt:-s, -so]</b>")
end if
if params.len > 0 then
	if not params[0] == "-s" and not params[0] == "-so" then exit("<b>Usage: getbanks [opt:-s, -so]</b>")
	for opt in params[0][1:]
		if opt == "s" then saveOption = true
		if opt == "o" then overwriteOption = true
	end for
end if

crypto = include_lib("/lib/crypto.so")
if not crypto then
	crypto = include_lib(comp.current_path + "/crypto.so")
end if
if not crypto then print("<color=#ffff00>Missing crypto library, will instead print encrypted credentials</color>")

decipherPass = function(user, pass)
	print("\nDeciphering " + user)
	decipheredPass = crypto.decipher(user, pass)
	if not decipheredPass then
		print("<color=#ff0000>No password found</color>")
		return null
	end if
	print("Password found! => " + decipheredPass)
	return decipheredPass
end function

getUserConfigs = function()
	print("Finding user Bank config files...")
	homeFolders = comp.File("/home")
	
	if not homeFolders then
		print("<color=#ff0000>Can't access /home/</color>")
		return []
	end if
	
	configFiles = []
	for folder in homeFolders.get_folders
		bank = comp.File(folder.path + "/Config/Bank.txt")
		if bank then
			print("Found bank config for " + folder.name)
			configFiles.push(bank)
		end if
	end for
	return configFiles
end function

getBankFiles = function()
	banks = []
	rootBank = [comp.File("/root/Config/Bank.txt")]
	userBanks = getUserConfigs
	
	if rootBank then
		print("Found root bank config")
		banks = rootBank
	end if
	banks = banks + userBanks
	
	print(banks.len + " bank files found!")
	return banks
end function

getDecipheredString = function(bankFiles)
	str = ""
	for bank in bankFiles
		user = bank.content.split(":")[0]
		pass = bank.content.split(":")[1]
		pass = decipherPass(user, pass)
		if pass then
			str = str + user + ":" + pass + "\n"
		end if
	end for
	
	return str[:-2]
end function

createFile = function(overwrite = false)
	comp = get_shell.host_computer
	error = comp.touch(comp.current_path, "getbanks.txt")
	
	if not error == 1 then
		if error == "The file already exists" then
			if not overwrite == true then
				globals.append = not user_input(error + "!\nHit enter to append, or `o` to overwrite: ") == "o"
			end if
		else	
			exit("Error creating file: " + error)
		end if
	end if
end function

writeFile = function(text, append = true)
	file = comp.File(comp.current_path + "/getbanks.txt")
	if not file.has_permission("w") then exit("Error: Missing write permission")
	
	if append then
		print("Appending to getbanks.txt")
		file.set_content(file.content + "\n" + banksString)
	else
		print("Writing to getbanks.txt")
		file.set_content(banksString)
	end if
end function


banksString = ""
append = false

banksString = getDecipheredString(getBankFiles)

print("\n" + banksString.split("\n").len + " bank accounts deciphered!")
print(banksString)

if not saveOption then
	print("\nSave deciphered accounts to file?")
	user_input("Hit enter to save in current directory,\nOr Ctrl+C to exit:")
end if

createFile(overwriteOption)

writeFile(banksString, append)
print("Credentials successfully written to " + comp.current_path + "/getbanks.txt")
