printShellOptions = function(credsArr)
  i = 1
  str = "[i] IP USER@PASS\n"
  for cred in credsArr
    str = str + "[" + i + "] " + cred.ip + " " + cred.user + "@" + cred.pass + "\n"
    i = i + 1
  end for
  print("\n" + format_columns(str[:-2]))
end function

printBounceMap = function(shellsArr)
  print("\nCurrent Connections:")

  tree = "|_ "
  for shell in shellsArr
    print("<b>" + tree + shell.ip + "</b>")
    tree = "  " + tree
  end for
end function

print("\n<color=#0099ff>.    |         |    |                   </color>")
print("<color=#0099ff>,---.|---.,---.|    |    ,-.-.,---.,---.</color>")
print("<color=#0099ff>`---.|   ||---'|    |    | | |,---||   |</color>")
print("<color=#0099ff>`---'`   '`---'`---'`---'` ' '`---^|---'</color>")
print("<color=#0099ff>.                                  |    </color>\n")

user = active_user

cfgFolder = "/Config/"
if user == "root" then
	cfgFolder = "/root" + cfgFolder
else
	cfgFolder = "/home/" + user + cfgFolder
end if

credsStr = get_shell.host_computer.File(cfgFolder + "Map.conf")
if not credsStr then exit("Could not find " + cfgFolder + "Map.conf")
print("Credentials optained from " + cfgFolder + "Map.conf")

// Parse Map.conf JSON - Very ugly and probably fragile
credsArr = credsStr.content.replace("""", "").replace("{", "").replace("}", "").replace("[", "").replace("]", "").replace("accounts:", "").split(",")[:-1]
print(credsArr.len / 3 + " shell configurations found!")

// Put credentials into nice array of objects
creds = []
i = 0
while i < credsArr.len
	obj = {}
	obj.user = credsArr[i].split(":")[-1]
	obj.ip = credsArr[i + 1].split(":")[-1]
	obj.pass = credsArr[i + 2].split(":")[-1]
	creds.push(obj)
	i = i + 3
end while

hostShell = {}
hostShell.shell = get_shell
hostShell.ip = get_router.public_ip
shells = [hostShell]

while creds.len
  printBounceMap(shells)
  printShellOptions(creds)
  index = null
  if shells.len < 2 then
    index = user_input("Select bounce index: ")
  else
    index = user_input("Select bounce index, or hit Enter to launch terminal: ")
    if index == "" then break
  end if
  index = index.to_int - 1

  if index > -1 and index < creds.len then
    cred = creds[index]
    remote = shells[-1].shell.connect_service(cred.ip, 22, cred.user, cred.pass)
    if not remote then
      print("Could not get shell access")
    else
      newShell = {}
      newShell.shell = remote
      newShell.ip = cred.ip
      shells.push(newShell)
    end if
    creds = creds[:index] + creds[index + 1:]
  end if
end while

print("\n")
if creds.len < 1 then print("No more available connections,")
print("Launching terminal")
shells[-1].shell.start_terminal
