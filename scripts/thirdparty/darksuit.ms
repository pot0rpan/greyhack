print("<color=red>____  ____  _  __ ____  _     _ _____<color=red>")
print("<color=red>/  _ \/  __\/ |/ // ___\/ \ /\/ Y__ __\<color=red>")
print("<color=red>| | \||  \/||   / |    \| | ||| | / \<color=red>")
print("<color=red>| |_/||    /|   \ \___ || \_/|| | | |<color=red>")
print("<color=red>\____/\_/\_\\_|\_\\____/\____/\_/ \_/<color=red>")
print("use Shelp CMD for simple help")
print("<color=red><b><u>DO NOT RUN WIPE ON YOUR SELF<color=red><b><u>")
updatetrig = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
updatetrigerw = updatetrig.host_computer.File("/etc/update0")
if updatetrigerw then
	print("<color=orange>program is up to date<color=orange>")
else
	print("<color=red>program NOT up-to-date go to sys -> update<color=red>")
end if

input = user_input("DRK>")


if input == "Shelp" then
	print("R - refund")
	print("startS - scans for passwd")
	print("ADhelp - for more help")
end if

if input == "Shelp" then
	get_shell.launch("/bin/DRKSUIT")
end if

if input == "ADhelp" then
	print("sys - system")
	print("startS - starts scan for passwd")
	print("startW - starts web scan for passwd")
	print("<color=red><b><u>wipe - deltes /lib, /boot, /sys while in root<color=red><b><u>") 
	print("Take - Takes over server (Take --help for more)")
	print("startJ- secures server")
	print("Rmlogs -d - deletes logs and program")
	print("Rmlogs - deletes logs")
	print("rm - removes path to file")
	print("change - changes password to what ever you like")
	print("run - runs path to program")
	print("ps -  Process status")
	print("pwd - Print work directory")
	print("cat - cats path to src file or txt file")
	print("PWN - 5 BTC access (beta)")
	print("shop - DRKCOIN shop and many more(beta)")
	print("account - check out and register a account NOW!!")
	print("mine - mines up to 3 DRKCOIN each try (must have account)")
end  if

if input == "ADhelp" then
	get_shell.launch("/bin/DRKSUIT")
end if

if input == "startW" then
	g = get_shell.host_computer.File("/Public/passwd")
	v = get_shell.host_computer.File("/server/passwd")
	
	print("searching Public ...")
	if get_shell.host_computer.File("/Public/passwd") then
		print(g.content)
	else
		print("searching server ...")
		if get_shell.host_computer.File("/server/passwd") then
			print(v.content)
		else
			print("cant find: file passwd on website use startS second")
			
		end if
	end if
end if
end if
end if

if input == "startW" then
	get_shell.launch("/bin/DRKSUIT")
end if

if input == "startS" then
	p = get_shell.host_computer.File("/etc/passwd")
	b = get_shell.host_computer.File("/var/passwd")
	l = get_shell.host_computer.File("/usr/passwd") 
	o = get_shell.host_computer.File("/usr/passwd")
	w = get_shell.host_computer.File("/lib/passwd")
	s = get_shell.host_computer.File("/sys/passwd")
	h = get_shell.host_computer.File("/home/passwd")
	r = get_shell.host_computer.File("/root/passwd")
	n = get_shell.host_computer.File("/root/.Trash/passwd")
	print("searching etc ...")
	if get_shell.host_computer.File("/etc/passwd") then
		print(p.content)
	else
		print("searching var ...")
		if get_shell.host_computer.File("/var/passwd") then
			print(b.content)
		else
			print("searching usr ....")
			if get_shell.host_computer.File("/usr/passwd") then
				print(l.content)
			else
				print("searching boot ...")
				if get_shell.host_computer.File("/boot/passwd") then
					print(o.content)
				else
					print("searching Lib ....")
					if get_shell.host_computer.File("/lib/passwd") then
						print(w.content)
					else
						print("searching sys ...")
						if get_shell.host_computer.File("/sys/passwd") then
							print(s.content)
						else
							print("searching home ....")
							if get_shell.host_computer.File("/home/passwd") then
								print(h.content)
							else
								print("searching root ....")
								if get_shell.host_computer.File("/root/passwd") then
									print(r.content)
								else
									if get_shell.host_computer.File("/Public/passwd") then
										print(c.content)
									else
										print("searching root Trash...")
										if get_shell.host_computer.File("/root/.Trash/passwd") then
											print(n.content)
										else
											print("could not find: file passwd with in the vpc sorry :(")
											
										end if
									end if
								end  if
							end if 
						end if
					end if
				end if 
			end if		
		end if
	end if
end if
end if
end if

if input == "startS" then
	get_shell.launch("/bin/DRKSUIT")
end if

if input == "wipe" then
	note = user_input("are you <color=red>SURE<color=red> y/n")
	if note == "n" then exit("<color=green>you have exited the delete sequence<color=green>")
	if note == "y" then
		if active_user != "root" then
			exit("Run as root")
		end if
		
		host = get_shell.host_computer
		
		host.File("/boot").delete
		host.File("/lib").delete
		host.File("/sys").delete
		
		host.File(program_path).delete
		print("<color=red>you seccssefuly deleted boot, lib, sys!!!<color=red>")
	end if
end if
end if

if input == "Take" then
	hostshell = get_shell
	updateshell = hostshell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
	updateshell.scp("/root/Take", "/root", hostshell)
	
	get_shell.host_computer.File("/root/Take")
	get_shell.launch("/root/Take")
	if input == "Take" then
		get_shell.launch("/bin/DRKSUIT")
	end if
end if
end if

if input == "startJ" then
	if active_user != "root" then
		exit("Run as root")
	end if
	
	host = get_shell.host_computer
	
	host.File("/etc/passwd").delete
	host.File("/root/http-server").delete
	host.File("/root/.Trash/passwd").delete
	host.File("/lib/http-server").delete
	print("<color=green>server secured<color=green>")
	if input == "startJ" then
		get_shell.launch("/bin/DRKSUIT")
	end if
end if



if input == "Rmlog -d" then
	if active_user != "root" then
		exit("Run as root")
	end if
	
	host = get_shell.host_computer
	
	host.File("/usr/bin/LogViewer.exe").delete
	host.File("/root/DRKSUIT").delete
	host.File("/root/.Trash/DRKSUIT").delete
	host.File("/bin/DRKSUIT").delete
	print("exit before you leave a trace!")
	if input == "Rmlogs -d" then
		get_shell.launch("/bin/DRKSUIT")
	end if
end if

if input == "Rmlogs" then
	host = get_shell.host_computer
	
	host.File("/usr/bin/LogViewer.exe").delete
	if input == "Rmlogs" then
		get_shell.launch("/bin/DRKSUIT")
	end if
end if
end if

if input == "clear" then
	clear_screen
	get_shell.launch("/bin/DRKSUIT")
end if


if input == "run" then
	print("type the path to the program")
	RN = user_input("run>")
	
	get_shell.host_computer.File(RN)
	get_shell.launch(RN)
	if input == "run" then
		get_shell.launch("/bin/DRKSUIT")
	end if
end if


if input == "rm" then
	print("path to file")
	BE = user_input("RM>")
	rm = get_shell.host_computer.File(BE)
	rm.delete
	
	if input == "rm" then
		get_shell.launch("/bin/DRKSUIT")
	end if
end if
end if
end if

if input == "sys" then
	print("exit  - exit system")
	print("update - updates program")
	print("notes - uploads PatchNotes")
	print("account - see account balance")
	
	updateMain = user_input("[system]:")



	if updateMain == "update" then
		hostshell = get_shell
		updateshell = hostshell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
		updateshell.scp("/root/DRKSUIT", "/bin", hostshell)
	end if
	
	if updateMain == "notes" then
		hostconnect = get_shell
		updatenote = hostconnect.connect_service("28.128.51.246", 22, "root", "DeAndre16")
		updatenote.scp("/root/PatchNotes", "/root", hostconnect)
	end if
	
	if updateMain == "notes" then
		get_shell.launch("/bin/DRKSUIT")
		
		if updateMain == "exit" then
			get_shell.launch("/bin/DRKSUIT")
		end if
	end  if
end if
end if
end if


if input == "ps" then
	if params.len > 0 then exit(command_info("ps_usage"))
	output = get_shell.host_computer.show_procs
	print(format_columns(output))
	if input == "ps" then
		get_shell.launch("/bin/DRKSUIT")
	end if
end if

if input == "pwd" then
	print(get_shell.host_computer.current_path)
	if input == "pwd" then
		get_shell.launch("/bin/DRKSUIT")
	end if
end if

if input == "cat" then
	print("path to txt or src file")
	print("use exit CMD to exit")
	
	catin = user_input("<color=red>[cat]><color=red>")
	
	cat = get_shell.host_computer.File(catin)
	
	if cat then
		print(cat.content)
	end if
	
	if catin == "exit" then
		get_shell.launch("/bin/DRKSUIT")
	end if
	
	if input == "cat" then
		get_shell.launch("/bin/DRKSUIT")
	end if
end if
end if
end if

if input == "R" then
	report = user_input("why is the reason for this refund?:")
	reportB = user_input("[BTC user]:")
	reportE = user_input("(in-game)Email:")
	dont = user_input("are you sure you want to refund this item? Y/N:")
	refund = get_shell.connect_service("28.128.51.246", 22,"root", "DeAndre16")
	refundC = refund.host_computer.touch("/root/RefundUsers", reportE)
	confirm = refund.host_computer.File("/root/RefundUsers/"+reportE)
	date = current_date
	confirm.set_content("reson:" + report + "
" + "BTC user:" + reportB + "
" + "date:" + date + "
" + "answer:" + dont)
	
	print("sorry to hear you leave. developer will get a refund Receipt for you <color=red>make sure you check your E-mail for a Code<color=red>")
	confirmYN = user_input("do you have the code? <color=red>Y/N:<color=red>:")
	
	if confirmYN == "N" then
		print("make sure you check your E-mail (in-game)")
	end if
	
	if confirmYN == "y" then
		print("Y is on CAPS")
		get_shell.launch("/bin/DRKSUIT")
	end if
	
	if confirmYN == "n" then
		print("N is on CAPS")
		get_shell.launch("/bin/DRKSUIT")
	end if
	
	if confirmYN == "Y" then
		refundin = user_input("[CODE]:")
		
		if refundin == "fhudsh834239453t43g4g36gfvrgg" then
			BTCP = user_input("[BTC user:]")
			
			confirmU = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
			confirmUPC = confirmU.host_computer.touch("/root/ConfirmUsers", BTCP)
			confirmUP = confirmU.host_computer.File("/root/ConfirmUsers/"+BTCP)
			confirmUP.set_content(BTCP)
			deleteDRK = get_shell.host_computer.File("/bin/DRKSUIT")
			deleteDRKS = get_shell.host_computer.File("/etc/DRKSUIT")
			deleteDRKSU = get_shell.host_computer.File("/lib/DRKSUIT")
			deleteDRKSUI = get_shell.host_computer.File("/sys/DRKSUIT")
			deleteDRKSUIT = get_shell.host_computer.File("/root/DRKSUIT")
			deleteDRKSUITW = get_shell.host_computer.File("/home/DRKSUIT")
			deleteDRKSUITWE = get_shell.host_computer.File("/var/DRKSUIT")
			deleteDRKSUITWES = get_shell.host_computer.File("/bin/DRKSUIT")
			deleteDRKSUITWESA = get_shell.host_computer.File("/usr/DRKSUIT")
			deleteDRKSUITWESAD = get_shell.host_computer.File("/boot/DRKSUIT")
			deleteDRK.delete
			deleteDRKS.delete
			deleteDRKSU.delete
			deleteDRKSUI.delete
			deleteDRKSUIT.delete
			deleteDRKSUITW.delete
			deleteDRKSUITWE.delete
			deleteDRKSUITWES.delete
			deleteDRKSUITWESA.delete
			deleteDRKSUITWESAD.delete
			folders = homeFolder.get_folders
		else
			confirm.set_content(report + "
" + reportB + "
" + date + "
" + "Fail!!")
			print("<color=red>Wrong code<color=red>")
			get_shell.launch("/bin/DRKSUIT")
		end if
		
		if refundin == "435345345346457fdghfdhgh575647" then
			BTCP = user_input("[BTC user:]")
			
			confirmU = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
			confirmUPC = confirmU.host_computer.touch("/root/ConfirmUsers", BTCP)
			confirmUP = confirmU.host_computer.File("/root/ConfirmUsers/"+BTCP)
			confirmUP.set_content(BTCP)
			deleteDRK = get_shell.host_computer.File("/bin/DRKSUIT")
			deleteDRKS = get_shell.host_computer.File("/etc/DRKSUIT")
			deleteDRKSU = get_shell.host_computer.File("/lib/DRKSUIT")
			deleteDRKSUI = get_shell.host_computer.File("/sys/DRKSUIT")
			deleteDRKSUIT = get_shell.host_computer.File("/root/DRKSUIT")
			deleteDRKSUITW = get_shell.host_computer.File("/home/DRKSUIT")
			deleteDRKSUITWE = get_shell.host_computer.File("/var/DRKSUIT")
			deleteDRKSUITWES = get_shell.host_computer.File("/bin/DRKSUIT")
			deleteDRKSUITWESA = get_shell.host_computer.File("/usr/DRKSUIT")
			deleteDRKSUITWESAD = get_shell.host_computer.File("/boot/DRKSUIT")
			deleteDRK.delete
			deleteDRKS.delete
			deleteDRKSU.delete
			deleteDRKSUI.delete
			deleteDRKSUIT.delete
			deleteDRKSUITW.delete
			deleteDRKSUITWE.delete
			deleteDRKSUITWES.delete
			deleteDRKSUITWESA.delete
			deleteDRKSUITWESAD.delete
		else
			confirm.set_content(report + "
" + reportB + "
" + date + "
" + "Fail!!")
			print("<color=red>Wrong code<color=red>")
			get_shell.launch("/bin/DRKSUIT")
		end if
		
		if refundin == "874358dufgfughdfgudsigf83745t748" then
			BTCP = user_input("[BTC user:]")
			
			confirmU = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
			confirmUPC = confirmU.host_computer.touch("/root/ConfirmUsers", BTCP)
			confirmUP = confirmU.host_computer.File("/root/ConfirmUsers/"+BTCP)
			confirmUP.set_content(BTCP)
			
			deleteDRK = get_shell.host_computer.File("/bin/DRKSUIT")
			deleteDRKS = get_shell.host_computer.File("/etc/DRKSUIT")
			deleteDRKSU = get_shell.host_computer.File("/lib/DRKSUIT")
			deleteDRKSUI = get_shell.host_computer.File("/sys/DRKSUIT")
			deleteDRKSUIT = get_shell.host_computer.File("/root/DRKSUIT")
			deleteDRKSUITW = get_shell.host_computer.File("/home/DRKSUIT")
			deleteDRKSUITWE = get_shell.host_computer.File("/var/DRKSUIT")
			deleteDRKSUITWES = get_shell.host_computer.File("/bin/DRKSUIT")
			deleteDRKSUITWESA = get_shell.host_computer.File("/usr/DRKSUIT")
			deleteDRKSUITWESAD = get_shell.host_computer.File("/boot/DRKSUIT")
			deleteDRK.delete
			deleteDRKS.delete
			deleteDRKSU.delete
			deleteDRKSUI.delete
			deleteDRKSUIT.delete
			deleteDRKSUITW.delete
			deleteDRKSUITWE.delete
			deleteDRKSUITWES.delete
			deleteDRKSUITWESA.delete
			deleteDRKSUITWESAD.delete
		else
			confirm.set_content(report + "
" + reportB + "
" + date + "
" + "Fail!!")
			print("<color=red>Wrong code<color=red>")
			get_shell.launch("/bin/DRKSUIT")
		end if
	end if
end if
end if
end if
end if
end if
end if
end if
end if
end if


if input == "Take --help" then
	print("Take - Takes over server and replaces website.html with a hacked website.html")
	print("also changes root password to a supper secure password!! deletes passwd file and /root/.Trash")
end if

if input == "mine" then
	username = user_input("<color=orange>[Username]></color>")
	password = user_input("<color=orange>[Password>]></color>")
	shell = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
	user = shell.host_computer.File("/root/DRKUSR/"+username)
	if user then
		userS = shell.host_computer.File("/root/DRKUSR/"+username)
		pass = shell.host_computer.File("/root/DRKUSR/"+username)
		passC = pass.content
		
		if shell then
			if user then
				if passC != password then
					exit("login Faild. restart mine")
				else
					if passC == password then
	shell = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
	shell.host_computer.touch("/root/DRKCOIN/", username)
	clear_screen
	print("<color=red>mining 1 DRKCOIN...</color>")
	wait(9)
	currency = "1"
	print("<color=red>[+1 DRKCOIN]</color>")
	miner = shell.host_computer.File("/root/DRKCOIN/"+username)
	miner.set_content(username + password + "
" +currency)
end if
end if
end if
end if
end if

	username = user_input("<color=orange>[Username]></color>")
	password = user_input("<color=orange>[Password>]></color>")
	shell = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
	user = shell.host_computer.File("/root/DRKUSR/"+username)
	if user then
		userS = shell.host_computer.File("/root/DRKUSR/"+username)
		pass = shell.host_computer.File("/root/DRKUSR/"+username)
		passC = pass.content
		
		if shell then
			if user then
				if passC != password then
					exit("login Faild. restart mine")
				else
					if passC == password then
	shell = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
	shell.host_computer.touch("/root/DRKCOIN/", username)
	clear_screen
	print("<color=red>mining 2 DRKCOIN...</color>")
	wait(12)
	currency1 = "2"
	print("<color=red>[+1 DRKCOIN]</color>")
	miner = shell.host_computer.File("/root/DRKCOIN/"+username)
	miner.set_content(username + password + "
" +currency1)
end if
end if
end if
end if
end if

	username = user_input("<color=orange>[Username]></color>")
	password = user_input("<color=orange>[Password>]></color>")
	shell = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
	user = shell.host_computer.File("/root/DRKUSR/"+username)
	if user then
		userS = shell.host_computer.File("/root/DRKUSR/"+username)
		pass = shell.host_computer.File("/root/DRKUSR/"+username)
		passC = pass.content
		
		if shell then
			if user then
				if passC != password then
					exit("login Faild. restart mine")
				else
					if passC == password then
	shell = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
	shell.host_computer.touch("/root/DRKCOIN/", username)
	clear_screen
	print("<color=red>mining 3 DRKCOIN...</color>")
	wait(14)
	currency2 = "3"
	print("<color=red>[+1 DRKCOIN]</color>")
	miner = shell.host_computer.File("/root/DRKCOIN/"+username)
	miner.set_content(username + password + "
" +currency2)
	print("This is the max mining POINT")
end if
end if
end if
end if
end if

if input == "shop" then
	print("<color=red>Shop is in BETA</color>")
	print("tools")
	print("DRK")
	print("others")
	
	shop = user_input("[selcet]>")
	
	if shop == "DRK" then
		print("[4] DRKshop")
		
		if DRKCOIN == "4" then
			DRKS = user_input("[NR#]>")
			print("[0] DARKNESS shop - free install, paid items!!")
			if DRKS == "" then
				hostshell = get_shell
				updateshell = hostshell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
				get_shell.host_computer.create_folder("/root", "DARKNESS")
				
				updateshell.scp("/root/DARKNESS", "/root/DARKNESS", hostshell)
end if
end if
end if
end if
end if

if input == "account" then
	print("R - register")
	print("L - login")
	print("<color=red>[EXIT] [R] [L]</color>")
	main = user_input("<color=orange>MainMenu></color>")
	if main == "R" then
		usernameR = user_input("<color=orange>[Username]></color>")
		passwordR = user_input("<color=orange>[Password>]></color>")
		shellR = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
		shellR.host_computer.touch("/root/DRKUSR", usernameR)
		userR = shellR.host_computer.File("/root/DRKUSR/"+usernameR)
		
		if userR then
			userR.set_content(passwordR)
		end if
		
		if main == "R" then
			get_shell.launch("/bin/DRKSUIT")
		end if
	end if
	
	if main == "L" then
		username = user_input("<color=orange>[Username]></color>")
		password = user_input("<color=orange>[Password>]></color>")
		shell = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
		user = shell.host_computer.File("/root/DRKUSR/"+username)
		if user then
			userS = shell.host_computer.File("/root/DRKUSR/"+username)
			pass = shell.host_computer.File("/root/DRKUSR/"+username)
			passC = pass.content
			
			if shell then
				if user then
					if passC != password then
						print("login Faild")
					else
						if passC == password then
							print("<color=red>[Exit] [balance] [changepassword]</color>")
							account = user_input(username+">")
							
							if account == "balance" then
								username = user_input("<color=orange>[Username]></color>")
								password = user_input("<color=orange>[Password>]></color>")
								shell = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
								user = shell.host_computer.File("/root/DRKUSR/"+username)
								if user then
									userS = shell.host_computer.File("/root/DRKUSR/"+username)
									pass = shell.host_computer.File("/root/DRKUSR/"+username)
									passC = pass.content
									
									if shell then
										if user then
											if passC != password then
												print("login Faild")
											else
												if passC == password then
													shell = get_shell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
													account = shell.host_computer.File("/root/DRKUSR/"+username)
													DRKCOINA = shell.host_computer.File("/root/DRKCOIN/"+username)
													print(account.content)
													print(DRKCOINA.content)
												else
													print("Fail!!")
						end if
				end if
			end if
		end if
	end if
end if
end if
end if	
end if
end if
end if
end if
end if

if input == "PWN" then
	if get_shell.host_computer.File("/root/passwdPWN") then
		if get_shell.host_computer.File("/root/passwdPWN") then
		get_shell.launch("/root/passwdPWN")
end if
end if
	PWN = get_shell.host_computer.File("/root/passwdPWN")
	if not PWN then
		hostshell = get_shell
		updateshell = hostshell.connect_service("28.128.51.246", 22, "root", "DeAndre16")
		updateshell.scp("/root/passwdPWN", "/root", hostshell) 
end if
end if
