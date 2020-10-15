comp = get_shell.host_computer
crypto = include_lib("/lib/crypto.so")
if not crypto then
	crypto = include_lib(comp.current_path + "/crypto.so")
end if
if not crypto then print("<color=#ffff00>Missing crypto library, will instead print encrypted credentials</color>")

readPasswd = function()
	passwd = globals.comp.File("/etc/passwd")
	if not passwd.has_permission("r") then exit("<color=#ff0000>Permission denied: Must have read permissions for <b>/etc/passwd</b></color>")
	globals.user = passwd.content.split("\n")[0].split(":")[0]
	globals.pass = passwd.content.split("\n")[0].split(":")[1]
	if not user == "root" then exit("<color=#ff0000>No root user found</color>")
	print("Found root user!")
end function

decipherPass = function(user, pass)
	print("Deciphering...")
	decipheredPass = crypto.decipher(user, pass)
	if not decipheredPass then exit("<color=#ff0000>No password found</color>")
	print("\nPassword found!")
	return decipheredPass
end function

openShell = function(user, pass)
	shell = get_shell(user, pass)
	if not shell then exit("<color=#ff0000>Could not gain root access</color>")
	print("Root shell obtained!\n")
	shell.start_terminal
end function


user = ""
pass = ""

// Get root user from /etc/passwd
readPasswd

if crypto then
	// Decipher root pass
	pass = decipherPass(user, pass)
	print("Root password: <b>" + pass + "</b>")
	// Try to open root shell
	openShell(user, pass)
else
	print("Decipher below credentials, then enter password to open root shell")
	print(user + ":" + pass)
	// Try to open root shell
	pass = user_input("\nEnter deciphered root password: ")
	openShell(user, pass)
end if
