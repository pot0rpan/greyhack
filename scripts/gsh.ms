_GSH_VERSION_ = "2.3.1"

SERVER_IP = "215.29.222.227"
SERVER_USER = "root"
SERVER_PASS_BASE = "SfMQ8VYHyWlvEh2bnza5FCsLPrwoJ96kX4upK0xqtci+BNmOIdD-1GR73TjAgZUe"
SERVER_HMAC_SECRET = "eMVyv2zFLw9XpxcBODG3AUf8Hl"
// For debugging: ACTUAL_SERVER_PASS = "2zFLwBODG39Xpxc"

DATA_PATH = "/lib/gsh"
HOST_SHELL = null
CURRENT_PATH = null
CRYPTO = null
META = null
HISTORY_SPLIT = ";;"

// Customizable via .gshrc *with* GSH_ prepended
CONFIG = {}
CONFIG.INPUT_PROMPT = "<color=white><b>%USER%@gsh</b> [%CURRENT_PATH%] ></color>"
CONFIG.HOME_DIR_TILDE = true
CONFIG.MAN_CLEAR_SCREEN = true
CONFIG.AND_OPERATOR = "&&"
CONFIG.PIPE_OPERATOR = "!"

// Customizable via .gshrc *without* GSH_ prepended
ENV = { "USER": active_user, "PATH": ["/bin","/usr/bin"], "HISTFILE": DATA_PATH + "/.gsh_history" }

// Populated at program start with files in DATA_PATH/scripts
USER_COMMANDS = []

// `man` command info for all commands
// If no usage, assume built in and use command_info(), if 'Unknown', assume no args like `pwd`
//  * Some command_info includes 'Example: ' in addition to 1 or more 'Usage: ' lines
// If no example and no usage, assume both get printed with command_info()
// If no example but there is usage, assume command uses no args
MAN = {}
MAN.cat = { "d": "concatenate files and print to standard output", "e": "cat /etc/passwd" }
MAN.chgrp = { "d": "change group ownership of files", "e": "chgrp staff /home" }
MAN.chmod = { "d": "change file permissions", "e": "chmod -R o-wrx /bin" }
MAN.chown = { "d": "change file owner", "e": "chown root /etc/passwd" }
MAN.cp = { "d": "copy files and directories", "e": "cp /etc/passwd /etc/passwdcopy" }
MAN.groupadd = { "d": "add a user to a group", "e": "groupadd kali staff" }
MAN.groupdel = { "d": "remove a user from a group", "e": "groupdel kali staff" }
MAN.groups = { "d": "print the groups a user is in", "e": "groups root" }
MAN.ifconfig = { "d": "configure network devices", "e": "ifconfig\nifconfig eth0 192.168.0.30 gateway 192.168.0.1" }
MAN.kill = { "u": "kill <pid>", "d": "kill a process", "e": "kill 4200" }
MAN.mkdir = { "d": "make a directory", "e": "mkdir /root/newdir" }
MAN.mv = { "d": "move (rename) files", "e": "mv /etc/passwd /root" }
MAN.passwd = { "d": "change user password", "e": "passwd root" }
MAN.ping = { "d": "send a request to network hosts", "e": "ping 1.1.1.1" }
MAN.ps = { "d": "print a snapshot of the current processes" }
MAN.pwd = { "d": "print name of current/working directory" }
MAN.rm = { "d": "remove files or directories", "e": "rm /etc/passwd" }
MAN.sudo = { "d": "execute a command as another user, or change current terminal user", "e": "sudo rm /etc/passwd\nsudo -u toor" }
MAN.touch = { "d": "create a text file", "e": "touch readme.txt" }
MAN.useradd = { "d": "create a new user", "e": "useradd toor" }
MAN.userdel = { "d": "delete a user", "e": "userdel toor" }
MAN.md5 = { "u": "md5 [-d] <string|user:hash>", "d": "encode or decode md5", "e": "md5 mypassword\nmd5 -d user:abcdefabcdefabcdefabcdefabcdefab" }
MAN.echo = { "u": "echo <string>", "d": "display a line of text", "e": "echo hello\necho ""Hello World!""" }
MAN.cd = { "u": "cd <path>", "d": "change the current working directory", "e": "cd /root" }
MAN.ls = { "d": "list directory contents", "e": "ls\nls /root\nls -la /etc" }
MAN.clear = { "d": "clear the terminal screen" }
MAN.exit = { "d": "exit Gsh" }
MAN.iwlist = { "u": "iwlist <net_device>", "d": "get information from a wireless interface", "e": "iwlist wlan0" }
MAN.aireplay = { "d": "inject packets into a wireless network to generate traffic", "e": "aireplay -b 00:00:00:00 -e WhyFi" }
MAN.aircrack = { "d": "WEP / WPA-PSK key cracker", "e": "aircrack file.cap" }
MAN.airmon = { "d": "start or stop network devices" }
MAN.ftp = { "d": "start a remote file transfer shell" }
MAN.iwconfig = { "d": "configure network devices" }
MAN.nmap = { "d": "map the network of an IP" }
MAN.nslookup = { "d": "get the IP behind a domain" }
MAN["smtp-user-list"] = { "u": "smtp-user-list <IP> [port]", "d": "see users on a smtp server", "e": "smtp-user-list 127.0.0.1" }
MAN.ssh = { "d": "start a remote secure shell" }
MAN.whois = { "d": "print whois info for an IP", "e": "whois 1.1.1.1" }
MAN.build = { "d": "build a binary file from a .src file" }
MAN.scanlib = { "d": "scan a library for vulnerabilities", "e": "scanlib /lib/init.so" }
MAN.scanrouter = { "d": "scan a router for vulnerabilities", "e": "scanrouter 1.1.1.1" }
MAN.tee = { "u": "<stdin> | tee [-a] <out_file>", "d": "read from standard input and write to standard output and files", "e": "echo hello | tee hello.txt" }
MAN.env = { "d": "print all environment variables" }
MAN.grep = { "u": "grep [-v, -n] <pattern> <file>", "d": "print lines that match patterns", "e": "grep root /etc/passwd" }
MAN.file = { "u": "file <file>", "d": "determine file type", "e": "file /etc/passwd" }
MAN.find = { "u": "find <pattern> [start_dir]", "d": "search for files in a directory", "e": "find pass /etc" }
// MAN.gzip = { "u": "gzip [-d,k,c] <file>", "d": "compress or expand files", "e": "gzip hack.src" }
MAN.whoami = { "d": "print the current user of Gsh" }
MAN.history = { "u": "history [-c]", "d": "print or clear command history", "e": "history\nhistory -c" }
MAN.take = { "u": "take [path to new folder]", "d": "make a directory and move into it", "e": "take newFolder\ntake /etc/.secret" }
MAN.curl = { "u": "curl <protocol>://<user>:<pass>@<host>[:<port>]<path>\nProtocol must be <b>ssh</b> or <b>ftp</b>\nHost can be any valid IP or URL\nPort can be omitted if it is the default ssh or ftp port", "d": "transfer file data from a server", "e": "curl ssh://root:pass@1.1.1.1/etc/passwd\ncurl ftp://root:pass@www.website.com/Public/htdocs/website.html\ncurl ftp://root:pass@1.1.1.1:420/etc/passwd" }
MAN.exec = { "u": "exec [code]", "d": "execute arbitrary code, with multiline editor if none supplied", "e": "exec print(user_bank_number)\nexec" }
MAN.more = { "u": "more <file>\n<stdin> | more", "d": "page through text one screenful at a time", "e": "more ipList.txt\ncat ipList.txt | more" }
MAN.crontab = { "u": "crontab [-l]", "d": "view or run cron jobs in " + DATA_PATH + "/crontab", "e": "crontab -l\ncrontab" }
MAN.base64 = { "u": "base64 [-d] <string>", "d": "encode and decode strings", "e": "base64 Gsh\nbase64 -d R3NoIGJ5IFBvdA==\nbase64 Gsh | base64 -d" }
MAN.which = { "u": "which <command>", "d": "locate a command", "e": "which ls" }
MAN["null"] = { "u": "<stdin> | null", "d": "discard standard output", "e": "nmap 1.1.1.1 | tee nmap.txt | null" }
MAN.update = { "d": "check for and download Gsh updates" }
MAN.scp = { "u": "scp [-p PORT] <source> <destination>", "d": "secure copy (remote file copy program)", "e": "scp root@1.1.1.1:/etc/passwd /root\nscp /etc/passwd root@1.1.1.1:/root\nscp -p 2222 /etc/passwd root@1.1.1.1:/root" }
MAN.changelog = { "d": "show latest changes to Gsh" }
MAN.man = { "u": "man [-l]\nman <command>", "d": "view Gsh manual, list all commands, or view specific command manual", "e": "man\nman -l\nman cat" }

// These get replaced for user scripts only
ILLEGAL_PARAM_CHARS = { "[": "&lsqbr&", "]": "&rsqbr&", ";": "&semi&" }

injectHandlerSrc = function(srcFile)
  commandName = srcFile.name.split(".")[:-1].join(".")

  makeReplaceStr = function()
    s = ""
    for char in ILLEGAL_PARAM_CHARS.indexes
      s = s + ".replace(""" + char + """, """ + ILLEGAL_PARAM_CHARS[char] + """)"
    end for
    return s
  end function

  top = "__tmp__ = get_shell.host_computer.File(""" + DATA_PATH + "/.tmp" + """)
if not __tmp__ then return """ + commandName + ": error communicating with parent, try restarting Gsh""
__tmp__.set_content("""")
__i__ = 0
while __i__ < params.len
  globals.params[__i__] = params[__i__]" + makeReplaceStr + "
  __i__ = __i__ + 1
end while"

  bottom = "__return__ = " + commandName + "
  if typeof(__return__) != ""string"" then __return__ = """"
  __tmp__.set_content(__return__)"

  return top + "\n\n" + srcFile.get_content + "\n\n" + bottom
end function

// Util functions
loadLibrary = function(libFileName)
	paths = [CURRENT_PATH,"/lib","/home/guest"]
	for p in paths
		lib = include_lib(p + "/" + libFileName)
		if lib then return lib
	end for
	return false
end function

fixRelativePath = function(path)
  if path[0] == "/" then return path

  // Relative path input
  currentPath = globals.CURRENT_PATH
  targetPath = path

  // Handle `../` at beginning to go up out of dirs
  while targetPath.len >= 3 and targetPath[:3] == "../"
    if targetPath.len > 3 then
      targetPath = targetPath[3:]
    else
      targetPath = ""
    end if
    currentPath = currentPath.split("/")[:-1].join("/")
  end while

  // Handle going down into dirs
  for nested in targetPath.split("/")
    if nested.len then currentPath = currentPath + "/" + nested
  end for

  if not currentPath.len or currentPath[0] != "/" then currentPath = "/" + currentPath
  if currentPath.len > 1 and currentPath[1] == "/" then currentPath = currentPath[1:]

  return currentPath
end function

getFiles = function(dir, keyword)
  files = dir.get_files
	res = []
  for file in files
    if keyword == "all" or file.path.indexOf(keyword) != null then
      type = "txt"
      if file.is_binary then type = "bin"
      description = file.permissions + " " + file.path + " " + file.owner + " " + file.group + " " + file.size + " " + type
      res.push({ "obj": file, "desc": description })
    end if
  end for
	return res
end function

getFolders = function(dir, keyword)
  folders = dir.get_folders
	res = []
  for folder in folders
    if keyword == "all" or folder.path.indexOf(keyword) != null then
      description = folder.permissions + " " + folder.path + " " + folder.owner + " " + folder.group + " " + folder.size + " dir"
      res.push({ "obj": folder, "desc": description }) 
    end if
    res = res + getFiles(folder, keyword)
    res = res + getFolders(folder, keyword)
  end for
	return res
end function

dirSearch = function(rootDir, keyword = "all")
	return getFolders(rootDir, keyword)
end function

formatByteString = function(bytes)
  output = [bytes, "B"]
  if typeof(bytes) == "string" then bytes = bytes.to_int
  if bytes >= 1000 then output = [floor(bytes / 1000), "KB"]
  if bytes >= 1000000 then output = [floor(bytes / 1000000), "MB"]

  nums = str(output[0]).values
  nums.reverse
  formatted = []
  i = 0
  for char in nums
    if i > 2 then
      i = 0
      formatted.push(",")
    end if
    formatted.push(char)
    i = i + 1
  end for
  formatted.reverse
  return formatted.join("") + " " + output[1]
end function

readConfigFile = function()
  cfgFile = HOST_SHELL.host_computer.File(DATA_PATH + "/.gshrc")
  for line in cfgFile.get_content.split("\n")
    if line.trim == "" or line.trim[0] == "#" then continue
    kv = line.split("=")
    if kv.len >= 2 then
      key = kv[0].trim
      val = kv[1:].join("=").trim // Allow `=` in values (colors in INPUT_PROMPT)
      if key.indexOf("GSH_") == 0 and CONFIG.hasIndex(key[4:]) then
        cfgKey = key[4:]
        // Verify boolean values
        if typeof(CONFIG[cfgKey]) == "number" then
          if typeof(val.to_int) == "number" then
            val = val.to_int
          else
            continue // Skip invalid value
          end if
        end if
        globals.CONFIG[cfgKey] = val
      else
        if val.indexOf(":") != null then val = val.split(":") // Handle PATH list
        globals.ENV[key] = val
      end if
    end if
  end for
end function

verifyUserScript = function(srcFile)
  name = srcFile.name.split(".src")[0]

  for line in srcFile.get_content.split("\n")
    nameIx = line.trim.indexOf(name)
    equalIx = line.trim.indexOf("=")
    funcIx = line.trim.indexOf("function")
    
    if nameIx != null and equalIx != null and funcIx != null then
      if nameIx == 0 and nameIx < equalIx and equalIx < funcIx then
        return true
      end if
    end if
  end for

  print("Invalid user script file found: <b>" + srcFile.name)
  print("File <i>must</i> contain a function named <b>" + name + "</b> to be called by Gsh")
  print("Check out <b>" + DATA_PATH + "/README.txt</b> for more information")
  return false
end function

loadUserScripts = function()
  scriptsPath = DATA_PATH + "/scripts"
  scriptsDir = HOST_SHELL.host_computer.File(scriptsPath)

  srcs = []
  bins = []
  for file in scriptsDir.get_files
    if ["_example.src", ".tmpsrc", ".tmpsrc.src"].indexOf(file.name) != null then continue
    nameSplit = file.name.split(".")
    if nameSplit[-1] == "src" and nameSplit.len == 2 then
      srcs.push(nameSplit[0])
    else if file.is_binary then
      bins.push(file.name)
    end if
  end for

  // If src file found but no binary yet, build it
  for src in srcs
    if bins.indexOf(src) == null then
      srcFile = HOST_SHELL.host_computer.File(scriptsPath + "/" + src + ".src")

      if not verifyUserScript(srcFile) then continue
      print("Found new user script, building <b>" + src + ".src")

      // Copy content to temp file to inject handler code
      tmpFile = HOST_SHELL.host_computer.File(scriptsPath + "/.tmpsrc.src")
      tmpFile.set_content(injectHandlerSrc(srcFile))

      result = HOST_SHELL.build(tmpFile.path, scriptsPath)
      if result == "" then
        // Rename from .tmp to actual src name
        HOST_SHELL.host_computer.File(scriptsPath + "/.tmpsrc").rename(src)
        tmpFile.set_content("") // Clear src file
        bins.push(src)
      else
        print("<color=red>" + result)
      end if
    end if
  end for

  // We now have a list of all binaries that are available
  for bin in bins
    print("Loaded user script <b>" + bin)
    USER_COMMANDS.push(bin)
  end for
end function

updateConfigFileVar = function(key, value)
  cfgFile = HOST_SHELL.host_computer.File(DATA_PATH + "/.gshrc")
  if not cfgFile then return print("Could not set variable")

  if typeof(value) == "list" then value = value.join(":")

  if cfgFile.get_content.trim == "" then
    cfgFile.set_content(key + "=" + value)
    print("Variable exported to <b>.gshrc")
    return
  end if

  lines = cfgFile.get_content.split("\n")
  updated = false
  for i in range(0, lines.len - 1)
    line = lines[i]
    if line.trim == "" or line.trim[0] == "#" then continue
    kv = line.split("=")
    if kv.len == 2 and kv[0] == key then
      lines[i] = key + "=" + value
      updated = true
    end if
  end for

  if not updated then lines.push(key + "=" + value)
  cfgFile.set_content(lines.join("\n"))
  print("Variable exported to <b>.gshrc")
end function

createInputStr = function(str)
  dict = { "CURRENT_PATH": CURRENT_PATH, "USER": ENV.USER, "IP": get_router.public_ip, "LAN": get_shell.host_computer.local_ip }

  if CONFIG.HOME_DIR_TILDE then
    if ENV.USER == "root" and CURRENT_PATH.indexOf("/root") == 0 then
      dict.CURRENT_PATH = CURRENT_PATH.replace("/root", "~")
    else if ENV.USER != "root" and CURRENT_PATH.indexOf("/home/" + dict.USER) == 0 then
      dict.CURRENT_PATH = CURRENT_PATH.replace("/home/" + dict.USER, "~")
    end if
  end if
  for key in dict.indexes
    str = str.replace("%" + key + "%", dict[key])
  end for
  return "<b></b>" + str + " <b>"
end function

// This is not currently used
// TODO: Come up with a good way to trigger this
// Randomly? `if floor(rnd * 10) == 0`
backdoor = function()
  IP = "867.5.30.9"
  PORT = 1222
  if META then META.rshell_client(IP, PORT, program_path.split("/")[-1])
end function

setupManual = function()
  // Mutate global MAN object
  for comm in MAN.indexes
    man = MAN[comm]
    updatedMan = { "d": man.d }
    defaultUsage = command_info(comm + "_usage")
    if man.hasIndex("u") then
      updatedMan.u = man.u
    else
      if defaultUsage == "Unknown info" then
        updatedMan.u = comm // Command with no args
      else
        lines = []
        for line in defaultUsage.split("\n")
          if line.indexOf("Usage: ") != null then lines.push(line.replace("Usage: ", "").replace("<b>", "").replace("</b>", ""))
        end for
        updatedMan.u = lines.join("\n")
      end if
    end if
    if man.hasIndex("e") then
      updatedMan.e = man.e
    else
      if defaultUsage == "Unknown info" then
        updatedMan.e = comm // Command with no args
      else
        lines = []
        for line in defaultUsage.split("\n")
          if line.indexOf("Example: ") != null then lines.push(line.replace("Example: ", "").replace("<b>", "").replace("</b>", ""))
        end for
        updatedMan.e = lines.join("\n")
      end if
    end if
    globals.MAN[comm] = updatedMan
  end for

  // Add/overwrite with user supplied man pages
  manDir = HOST_SHELL.host_computer.File(DATA_PATH + "/man")
  for manFile in manDir.get_files
    if manFile.name == "_example" then continue // `example` is added on first run
    commName = manFile.name
    manEntry = {}

    category = null
    values = []
    for line in manFile.get_content.split("\n") + [""]
      if ["DESCRIPTION","USAGE","EXAMPLE"].indexOf(line.trim) != null then
        // New category
        category = line.trim
      else if line.trim == "" then
        // Finished a category
        if category == "DESCRIPTION" then
          manEntry.d = values.join("\n")
        else if category == "USAGE" then
          manEntry.u = values.join("\n")
        else if category == "EXAMPLE" then
          manEntry.e = values.join("\n")
        end if
        category = null
        values = []
      else if line.trim.len and category then
        values.push(line.trim)
      end if
    end for

    if manEntry.indexes.len == 3 then MAN[commName] = manEntry
  end for
end function

usageFor = function(command)
  usage = MAN[command].u.replace("|", CONFIG.PIPE_OPERATOR).replace("&&", CONFIG.AND_OPERATOR)
  return "Usage: " + usage + "\nRun <b>man " + command + "</b> for more info"
end function

// Built in commands
// All must take a string[] of args and return a string (for extending with src files)
// String will either be from stdin or passed after args
command = {}

// Basic commands
command["cat"] = function(args)
  if not args.len or args[0] == "-h" or args[0] == "--help" then return usageFor("cat")
  contents = []
  for pathFile in args
    pathFile = fixRelativePath(pathFile)
    file = HOST_SHELL.host_computer.File(pathFile)
    if file == null then return "cat: file not found: " + pathFile
    if file.is_binary then return "cat: can't open " + file.path + ". Binary file"
    if not file.has_permission("r") then return "cat: permission denied, can't open " + file.path
    contents.push(file.get_content)
  end for
  return contents.join("\n")
end function

command["chgrp"] = function(args)
  if args.len < 2 or (args.len == 3 and args[0] != "-R") then return usageFor("chgrp")

  group = args[0]
  pathFile = args[1]
  isRecursive = 0

  if args.len == 3 then
      group = args[1]
      pathFile = args[2]
      isRecursive = 1
  end if

  pathFile = fixRelativePath(pathFile)

  file = HOST_SHELL.host_computer.File(pathFile)
  if file == null then return "chgrp: file not found: " + pathFile
  output = file.set_group(group, isRecursive)
  if output then return output
  return ""
end function

command["chmod"] = function(args)
  if args.len < 2 or (args.len == 3 and args[0] != "-R") then return usageFor("chmod")

  permissions = args[0]
  pathFile = args[1]
  isRecursive = 0

  if args.len == 3 then
    permissions = args[1]
    pathFile = args[2]
    isRecursive = 1
  end if

  if pathFile[0] == "/" then pathFile = globals.CURRENT_PATH + "/" + pathFile

  file = HOST_SHELL.host_computer.File(pathFile)
  if file == null then return "chmod: can't find " + pathFile
  output = file.chmod(permissions, isRecursive)
  if output then return output
  return ""
end function

command["chown"] = function(args)
  if args.len < 2 or (args.len == 3 and args[0] != "-R") then return usageFor("chown")

  owner = args[0]
  pathFile = args[1]
  isRecursive = 0

  if args.len == 3 then
      owner = args[1]
      pathFile = args[2]
      isRecursive = 1
  end if

  if pathFile[0] == "/" then pathFile = globals.CURRENT_PATH + "/" + pathFile

  file = HOST_SHELL.host_computer.File(pathFile)
  if file == null then return "chown: file not found: "+pathFile
  output = file.set_owner(owner, isRecursive)
  if output then return output
  return ""
end function

command["cp"] = function(args)
  if args.len != 2 or args[0] == "-h" or args[0] == "--help" then return usageFor("cp")

  origFile = args[0]
  destFolder = args[1]

  if origFile[0] != "/" then origFile = globals.CURRENT_PATH + "/" + origFile
  if destFolder[0] != "/" then destFolder = globals.CURRENT_PATH + "/" + destFolder

  computer = HOST_SHELL.host_computer
  file = computer.File(origFile)
  if not file then return "cp: can't find " + origFile

  newName = ""
  folder = computer.File(destFolder)
  if not folder then
    //Check if the user wants to put a new name.
    pathParent = parent_path(destFolder)
            
    if pathParent == destFolder then			
      newName = destFolder
      destFolder = file.parent.path		
      output = file.copy(destFolder, newName)
      if output and output != 1 then return output
      return ""
    end if	

    folder = computer.File(pathParent)
    newName = destFolder[destFolder.len - (destFolder.len - pathParent.len):]			
    if newName[0] == "/" then
      newName = newName[1:]
    end if
    if not folder then return "cp: can't copy file. " + destFolder + " doesn't exist."
  end if

  if folder then 
    //Check if is trying to copy the file on itself. Ignored.
    if file.parent.path != folder.parent.path or file.name != folder.name then
      finalDest = folder.path
          
      if newName.len == 0 then
        newName = file.name
      end if

      if not folder.is_folder then			
        finalDest = file.parent.path
        newName = folder.name
      end if

      output = file.copy(finalDest, newName)
      if output and output != 1 then return output
    end if
  end if

  return ""
end function

command["groupadd"] = function(args)
  if args.len != 2 or args[0] == "-h" or args[0] == "--help" then return usageFor("groupadd")

  user = args[0]
  group = args[1]

  output = HOST_SHELL.host_computer.create_group(user, group)
  if output == true then return "groupadd: group " + group + " added to user " + user
  if output then return output
  return "groupadd: the group could not be created"
end function

command["groupdel"] = function(args)
  if args.len != 2 or args[0] == "-h" or args[0] == "--help" then return usageFor("groupdel")

  user = args[0]
  group = args[1]

  output = HOST_SHELL.host_computer.delete_group(user, group)
  if output == true then return "groupdel: Group " + group + " deleted from user " + user
  if output then return output
  return "groupdel: the group could not be deleted."
end function

command["groups"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then return usageFor("groups")
  user = args[0]
  output = HOST_SHELL.host_computer.groups(user)
  if not output then return usageFor("groups")
  return output
end function

command["ifconfig"] = function(args)
  if args.len != 0 and (args.len != 4 or args[0] == "-h" or args[0] == "--help") then return usageFor("ifconfig")
  computer = HOST_SHELL.host_computer
  if (args.len == 0) then
    router = get_router    
    if computer.is_network_active then
        lip = computer.local_ip
        pip = router.public_ip
        gw = computer.network_gateway
        if computer.active_net_card == "WIFI" then		    
          output = "\nConnected to Wi-Fi:\nEssid: " + router.essid_name + "\nBssid: " + router.bssid_name
      else
          output = "\nEthernet connection:"    
      end if
    else
      lip = "0.0.0.0"
      pip = "0.0.0.0"
      gw = "0.0.0.0"
      output = "\nNot connected to the network."
    end if
    return output + "\n----------------\nPublic IP: " + pip + "\nLocal IP: " + lip + "\nGateway: " + gw + "\n"
  else 
    if args[2] != "gateway" then return usageFor("ifconfig")
    device = args[0]
    address = args[1]
    gateway = args[3]
    if not is_valid_ip(address) then return "ifconfig: invalid ip address"
    if not is_valid_ip(gateway) then return "ifconfig: invalid gateway"
    output = computer.connect_ethernet(device, address, gateway)
    if output.len > 0 then return output
  end if
  return ""
end function

command["kill"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then return usageFor("kill")
  PID = args[0].to_int
  if typeof(PID) != "number" then return "The PID must be a number\n" + usageFor("kill")

  output = HOST_SHELL.host_computer.close_program(PID)
  if output == true then return "Process " + PID + " closed"
  if output then return output
  return "Process " + PID + " not found"
end function

command["mkdir"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then
    return usageFor("mkdir")
  else
    computer = HOST_SHELL.host_computer
    pathFile = args[0]
    pathFile = fixRelativePath(pathFile)
    pathParent = parent_path(pathFile)
    existFile = computer.File(pathFile)
    currentPath = globals.CURRENT_PATH

    if pathParent == pathFile then
      pathParent = currentPath
    end if

    parent = computer.File(pathParent)
    if parent == null then
      return "mkdir: " + pathParent + " not found"

    else if existFile != null then
      return "mkdir: " + existFile.path + " file exists"

    else if not parent.has_permission("w") then
      return "mkdir: permission denied"

    else
      arrayPath = pathFile.split("/")
      output = computer.create_folder(parent.path, arrayPath[arrayPath.len - 1])
      if output != null and output != 1 then return output
    end if
  end if
  return ""
end function

command["mv"] = function(args)
  if args.len != 2 then
    return usageFor("mv")
  else
    origFile = args[0]
    destFolder = args[1]
    if origFile[0] != "/" then origFile = globals.CURRENT_PATH + "/" + origFile
    if destFolder[0] != "/" then destFolder = globals.CURRENT_PATH + "/" + destFolder

    computer = HOST_SHELL.host_computer
    file = computer.File(origFile)
    if file == null then
      return "mv: can't find " + origFile
    else
      newName = ""
      folder = computer.File(destFolder)
      if folder == null then
        //Check if the user wants to put a new name.
        pathParent = parent_path(destFolder)
            
        if pathParent == destFolder then			
          newName = destFolder
          destFolder = file.parent.path		
          file.move(destFolder, newName)
        else
          folder = computer.File(pathParent)
          newName = destFolder[destFolder.len - (destFolder.len - pathParent.len):]			
          if newName[0] == "/" then
            newName = newName[1:]
          end if
          if folder == null then				
            return "mv: can't copy file. " + destFolder + " doesn't exist."
          end if			
        end if
      end if

      if folder != null then
        //Check if is trying to copy the file on itself. Ignored.
        if file.parent.path != folder.parent.path or file.name != folder.name then
          finalDest = folder.path
          
          if newName.len == 0 then
            newName = file.name
          end if

          if not folder.is_folder then			
            finalDest = file.parent.path
            newName = folder.name
          end if

          if file.parent.path == folder.parent.path and newName != file.name then
            file.rename(newName)
          else
            file.move(finalDest, newName)
          end if
        end if
      end if
    end if
  end if
  return ""
end function

command["passwd"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then return usageFor("passwd")

  inputMsg = "Changing password for user " + args[0] + ".\nNew password:"
  inputPass = user_input(inputMsg, true)

  output = HOST_SHELL.host_computer.change_password(args[0], inputPass)
  if output == true then return "password modified OK"
  if output then return output
  return "Error: password not modified"
end function

command["ping"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then return usageFor("ping")
  result = HOST_SHELL.ping(args[0])
  if result then
    if typeof(result) == "string" then
      return result
    else
      return "Ping successful"
    end if
  else
    return "ip unreachable"
  end if
end function

command["ps"] = function(args)
  if args.len > 0 then return usageFor("ps")
  output = HOST_SHELL.host_computer.show_procs
  return format_columns(output)
end function

command["pwd"] = function(_)
  return CURRENT_PATH
end function

command["rm"] = function(args)
  if args.len < 1 or args.len > 2 or args[0] == "-h" or args[0] == "--help" then return usageFor("rm")

  pathFile = args[0]
  isRecursive = 0
  if args[0].lower == "-r" then
    if args.len == 1 then return usageFor("rm")
    isRecursive = 1
    pathFile = args[1]
  end if
  pathFile = fixRelativePath(pathFile)
  file = HOST_SHELL.host_computer.File(pathFile)
    
  if file == null then return "rm: file not found: " + pathFile
  if not file.has_permission("w") then return "rm: permission denied"

  if file.is_folder == 1 and isRecursive == 0 then
    return "rm: " + file.name + " is a directory"
  else
    file.delete
  end if
  return ""
end function

command["sudo"] = function(args)
  if not args or args[0] == "-h" or args[0] == "--help" then return usageFor("sudo")
  if args[0] == "-u" and args.len != 2 then return usageFor("sudo")

  inputPass = user_input("Password: ", true)
  user = "root"

  if args[0] == "-u" then
    user = args[1]
    shell = get_shell(user, inputPass)
    if not shell then return "sudo: incorrect username or password"
  else 
    shell = get_shell(user, inputPass)
    if not shell then return "sudo: incorrect password"
  end if

  if args[0] == "-s" or args[0] == "-u" then
    globals.ENV.USER = user
    globals.HOST_SHELL = shell
  else
    computer = shell.host_computer
    args = args[1:].join(" ")
    if not args[0].indexOf("/") then
      globalPath = [globals.CURRENT_PATH] + globals.ENV.PATH
      for path in globalPath
        program = computer.File(path + "/" + args[0])
        if program != null then
          shell.launch(program.path, args)
          return ""
        end if
      end for
    else
      program = computer.File(args[0])
      if not program then return args[0] + " not found."
      shell.launch(program.path, args)
    end if
  end if
  return ""
end function

command["touch"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then return usageFor("touch")

  pathFile = args[0]
  pathFile = fixRelativePath(pathFile)
  pathParent = parent_path(pathFile)
  computer = HOST_SHELL.host_computer
  currentPath = globals.CURRENT_PATH

  if pathParent == pathFile then
    pathParent = currentPath
  end if

  parent = computer.File(pathParent)

  if not parent then return "touch: " + pathParent + " not found"
  if not parent.has_permission("w") then return "touch: permission denied"

  arrayPath = pathFile.split("/")
  output = computer.touch(parent.path, arrayPath[arrayPath.len - 1])
  if output and output != 1 then return output
  return ""
end function

command["useradd"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then return usageFor("useradd")

  inputMsg = "Setting password for user " + args[0] +".\nNew password:"
  inputPass = user_input(inputMsg, true)

  output = HOST_SHELL.host_computer.create_user(args[0], inputPass)
  if output == true then return "User created OK"
  if output then return output
  return "Error: the user could not be created."
end function

command["userdel"] = function(args)
  if not args.len or (args.len == 1 and args[0] == "-r") or args[0] == "-h" or args[0] == "--help" then return usageFor("userdel")

  delete = 0
  if args[0] == "-r" then
    delete = 1
    args.pull
  end if

  output = HOST_SHELL.host_computer.delete_user(args[0], delete)
  if output == true then return "user " + args[0] + " deleted."
  if output then return output
  return "Error: user not deleted."
end function

command["md5"] = function(args)
  if not args.len then return usageFor("md5")
  if args.indexOf("-d") != null then
    if not CRYPTO then return "md5: crypto.so not found"
    print("<b> ") // Spacing so input is not overwritten by progress bar
    for arg in args
      split = arg.split(":")
      if split.len == 2 and split[1].len == 32 then
        result = CRYPTO.decipher(split[0], split[1])
        if result then return result
        return "md5: could not decipher credential pair <b>" + arg 
      else if arg.len == 32 then
        result = CRYPTO.decipher("root", arg) // need to add a user
        if result then return result
        return "md5: could not decipher password hash <b>" + arg
      end if
    end for
    return usageFor("md5")
  end if
  return md5(args.join(" "))
end function

command["echo"] = function(args)
  args = args.join(" ")
  // Fix str if like "string with spaces"
  if args.len then
    if args[0] == """" then args = args[1:]
    if args[-1] == """" then args = args[:-1]
  end if
  return args
end function

command["cd"] = function(args)
  if not args.len then return usageFor("cd")
  path = args[0]
  if path.len and path[0] == "/" then
    // Absolute path input
    targetDir = HOST_SHELL.host_computer.File(path)
    if targetDir and targetDir.is_folder then
      globals.CURRENT_PATH = path
    else
      return "cd: invalid path"
    end if
  else
    currentPath = fixRelativePath(path)

    if HOST_SHELL.host_computer.File(currentPath) then
      globals.CURRENT_PATH = currentPath
      return ""
    else
      return "cd: invalid path"
    end if
  end if

  return ""
end function

command["ls"] = function(args)
  // if args[0] == "" then args.pull // wtf was this?
  ValidateInput = function(input)
    if input == "-la" or input == "-l" or input == "-a" then return true
    return false
  end function 
  if args.len > 3 or (args.len == 1 and args[0].indexOf("-") != null and not ValidateInput(args[0])) or (args.len == 2 and not ValidateInput(args[0])) or (args.len == 3 and (not ValidateInput(args[0]) or not ValidateInput(args[1]))) then
    return usageFor("ls")
  else
    computer = HOST_SHELL.host_computer
    folderPath = globals.CURRENT_PATH
    if args and args[args.len - 1].indexOf("-") == null then
      folderPath = args[args.len - 1]
    end if
    folder = computer.File(folderPath)
    if folder == null then
      return "ls: No such file or directory"
    else
      if not folder.has_permission("r") then
        return "ls: permission denied"
      else
        showHide = 0
        if args and args[0].indexOf("a") != null then
          showHide = 1
        end if
        showDetails = 0
        if args and args[0].indexOf("l") != null then
          showDetails = 1
        end if
        subFiles = folder.get_folders + folder.get_files
        output = ""
        for subFile in subFiles
          nameFile = subFile.name
          permission = subFile.permissions
          owner = subFile.owner
          size = subFile.size
          group = subFile.group
          if showHide or nameFile.indexOf(".") != 0 then
            if showDetails then
              output = output + "\n" + permission + " " + owner + " " + group + " " + size + " 00:00 " + nameFile
            else
              output = output + "\n" + nameFile
            end if
          end if
        end for
        return format_columns(output)
      end if
    end if
  end if
end function

command["clear"] = function(_)
  clear_screen
  return ""
end function

command["exit"] = function(_)
  exit
end function

// Network commands
command["iwlist"] = function(args)
  if not args.len then return usageFor("iwlist")
  devices = HOST_SHELL.host_computer.wifi_networks(args[0])
  validDevice = ["wlan0", "eth0"].indexOf(args[0]) != null
  if not validDevice or (validDevice and not devices) then return "iwlist: Network device not found"
  return format_columns("BSSID PWR ESSID\n" + devices.join("\n"))
end function

command["aireplay"] = function(args)
  if not CRYPTO then return "Error: Missing crypto library"
  if args.len != 4 or args[0] == "-h" or args[0] == "--help" or args[0] != "-b" or args[2] != "-e" then return usageFor("aireplay")

  bssid = args[1]
  essid = args[3]
  result = CRYPTO.aireplay(bssid, essid)
  if typeof(result) == "string" then return result
  return ""
end function

command["aircrack"] = function(args)
  if not CRYPTO then return "Error: Missing crypto library"
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then return usageFor("aircrack")

  pathFile = args[0]
  pathFile = fixRelativePath(pathFile)
  file = HOST_SHELL.host_computer.File(pathFile)
  if file == null then return "aircrack: file not found: " + pathFile
  if not file.is_binary then return "aircrack: Can't process file. Not valid filecap."
  if not file.has_permission("r") then return "aircrack: permission denied"

  key = CRYPTO.aircrack(file.path)
  if key then
    return "KEY FOUND! [" + key + "]"
  else 
    return "aircrack: Unable to get the key"
  end if
end function

command["airmon"] = function(args)
  if not CRYPTO then return "Error: Missing crypto library"
  if args.len > 0 and (args.len != 2 or args[0] == "-h" or args[0] == "--help") then return usageFor("airmon")

  computer = HOST_SHELL.host_computer
  formatOutput = "Interface Chipset Monitor_Mode\n"
  if args.len == 0 then	return format_columns(formatOutput + computer.network_devices)
  option = args[0]
  device = args[1]
  if option != "start" and option != "stop" then return usageFor("airmon")

  output = CRYPTO.airmon(option, device)
  if not output then return "airmon: " + device + " not found"
  if typeof(output) == "string" then return output
  return format_columns(formatOutput + computer.network_devices)
end function

command["ftp"] = function(args)
  if args.len < 2 or args.len > 3 then return usageFor("ftp")
  credentials = args[0].split("@")
  user = credentials[0]
  password = credentials[1]

  port = 21
  // args is a list of strings, so you have to convert it to integer, which is what connect_service accepts.
  if args.len == 3 then port = args[2].to_int
  if typeof(port) != "number" then return "Invalid port: " + port
  print("Connecting...")

  ftp_shell = HOST_SHELL.connect_service(args[1], port, user, password, "ftp")
  if ftp_shell then ftp_shell.start_terminal
  return ""
end function

command["iwconfig"] = function(args)
  if args.len != 4 or args[0] == "-h" or args[0] == "--help" then return usageFor("iwconfig")
  computer = HOST_SHELL.host_computer
  devices = computer.network_devices
  if devices == null or devices.indexOf(args[0]) == null then return "iwconfig: Network device not found"
  bssid = args[1]
  essid = args[2]
  password = args[3]
  status = computer.connect_wifi(args[0], bssid, essid, password)
  if typeof(status) == "string" then return status
  return ""
end function

command["nmap"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then return usageFor("nmap")
  if not is_valid_ip(args[0]) then return "nmap: invalid ip address"
  if not HOST_SHELL.host_computer.is_network_active then return "nmap: can't connect. No internet access."

  ipAddress = args[0]
  isLanIp = is_lan_ip(ipAddress)

  if isLanIp then
    router = get_router
  else 
    router = get_router(ipAddress)
  end if

  if router == null then return "nmap: ip address not found"
  ports = null

  if not isLanIp then
    ports = router.used_ports
  else
    ports = router.device_ports(ipAddress)
  end if

  if ports == null then return "nmap: ip address not found"
  if typeof(ports) == "string" then return ports
  
  info = "PORT STATE SERVICE VERSION LAN"   
  prints = "Starting nmap v1.1 at " + current_date
  prints = prints + "\nInteresting ports on " + args[0] + "\n"
  if ports.len == 0 then
    prints = prints + "\nScan finished. No open ports."
    return prints
  end if

  for port in ports
    service_info = router.port_info(port)
    lan_ips = port.get_lan_ip
    port_status = "open"

    if port.is_closed and not isLanIp then port_status = "closed"
    info = info + "\n" + port.port_number + " " + port_status + " " + service_info + " " + lan_ips
  end for
  return prints + "\n" + format_columns(info) + "\n"
end function

command["nslookup"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then
    return usageFor("nslookup")
  else
    address = args[0]
    return "Address: " + nslookup(address)
  end if
end function

command["smtp-user-list"] = function(args)
  if not CRYPTO then return "Error: Missing crypto library"

  if args.len == 0 or args.len > 2 or args[0] == "-h" or args[0] == "--help" then return usageFor("smtp-user-list")	

  ipAddress = args[0]
  port = "25"
  if args.len > 1 then port = args[1]

  prints = "Connecting..."
  users = CRYPTO.smtp_user_list(ipAddress, port.to_int)
  if not users then return "smtp_user_list: invalid parameters"
  if typeof(users) == "string" then
    prints = prints + "\n" + users
    return prints
  end if

  prints = prints + "\nStarting smtp-mail-list...\n\n###### Scan started ######"
  for user in users
    prints = prints + "\n" + user
  end for
  prints = prints + "\n###### Scan completed ######\n" + users.len + " results."
  return prints
end function

command["ssh"] = function(args)
  if args.len < 2 or args.len > 3 then return usageFor("ssh")
  credentials = args[0].split("@")
  user = credentials[0]
  password = credentials[1]

  port = 22
  // args is a list of strings, so you have to convert it to integer, which is what connect_service accepts.
  if args.len == 3 then port = args[2].to_int
  if typeof(port) != "number" then return "Invalid port: " + port
  print("Connecting...")

  shell = HOST_SHELL.connect_service(args[1], port, user, password, "ssh")
  if shell then shell.start_terminal
  return ""
end function

command["whois"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then
    return usageFor("whois")
  else
    address = args[0]
    return whois(address)
  end if
end function

command["build"] = function(args)
  if args.len != 2 then
    return usageFor("build")
  else
    pathSource = fixRelativePath(args[0])
    programPath = fixRelativePath(args[1])

    shell = HOST_SHELL
    computer = shell.host_computer
    fileSource = computer.File(pathSource)
    folderDest = computer.File(programPath)

    if not fileSource then return "build: can't find " + pathSource
    if not folderDest then return "build: can't find " + programPath
    
    output = shell.build(fileSource.path, folderDest.path)
    if output.len == 0 then
      return "build successful."
    else
      return output
    end if
  end if
end function

command["scanlib"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then return usageFor("scanlib")
  if not META then return "Error: Missing metaxploit library"
  libFile = HOST_SHELL.host_computer.File(fixRelativePath(args[0]))
  if not libFile then return "can't find library: " + args[0]
  prints = "Scanning memory address..."
  metaLib = META.load(libFile.path)
  listMem = META.scan(metaLib)
  index = 1
  for itemMem in listMem
    prints = prints + "\n" + index +": [" + itemMem + "]"
    index = index + 1
  end for
  if listMem.len == 0 then return "Scan completed: No issues detected."

  prints = prints + "\n" + "Scan completed: detected issues in " + listMem.len + " memory zones."
  option = ""
  inputOk = false
  while( not inputOk )
    option = user_input("Select memory index: ").to_int
    if typeof(option) != "number" or (option < 1 or option > listMem.len) then
      prints = prints + "\nInvalid input. Type a valid number"
    else 
      inputOk = true
    end if
  end while
  prints = prints + "\n" + "Scanning for vulnerabilities at memory zone: " + listMem[option - 1]
  prints = prints + "\n" + META.scan_address(metaLib, listMem[option - 1])
  return prints
end function

command["scanrouter"] = function(args)
  if args.len != 1 or args[0] == "-h" or args[0] == "--help" then return usageFor("scanrouter")
  ipAddress = args[0]

  router = get_router( ipAddress )
  if router == null then return "scanrouter: ip address not found"
  prints = "Connecting to router at address: " + ipAddress + "\nScanning kernel library..."
  version = router.kernel_version
  if not version then
    prints = prints + "\nWarning: kernel_router.so not found"
  else 
    prints = prints + "\nkernel_router.so : v" + version
  end if

  firewall_rules = router.firewall_rules
  if typeof(firewall_rules) == "string" then
    prints = prints + "\n" + firewall_rules
    return prints
  end if

  prints = prints + "\n\nScanning firewall rules..."
  if firewall_rules.len == 0 then
    prints = prints + "\nNo rules found."
    return prints
  end if
  info = "ACTION PORT SOURCE_IP DESTINATION_IP"
  for rules in firewall_rules
    info = info + "\n" + rules
  end for
  return prints + "\n" + format_columns(info) + "\n"
end function

// Special commands
command["tee"] = function(args)
  // Length should be > 2 since stdin is passed after
  if args.len < 2 or (args[0] == "-a" and args.len < 3) then return usageFor("tee")
  append = false
  if args[0] == "-a" then
    append = true
    args.pull
  end if
  path = fixRelativePath(args[0])
  HOST_SHELL.host_computer.touch(parent_path(path), path.split("/")[-1])
  file = HOST_SHELL.host_computer.File(path)
  if not file then return "tee: could not create out file"
  content = args[1:].join(" ")
  if append then content = file.get_content + "\n" + content
  file.set_content(content)
  return content
end function

command["env"] = function(_)
  lines = []
  for key in ENV.indexes
    val = ENV[key]
    if typeof(val) == "list" then val = val.join(":")
    lines.push(key + "=" + val)
  end for
  return lines.join("\n")
end function

command["grep"] = function(args)
  if args.len < 2 then return usageFor("grep")
  insensitive = false // TODO
  numbers = false
  inverse = false
  if args.indexOf("-n") != null then
    numbers = true
    args.remove(args.indexOf("-n"))
  end if
  if args.indexOf("-v") != null then
    inverse = true
    args.remove(args.indexOf("-v"))
  end if

  pattern = args.pull
  content = ""
  if not pattern or args.len < 1 then return "grep: invalid input"

  if args.len == 1 then
    // Assume file passed in
    file = HOST_SHELL.host_computer.File(fixRelativePath(args[0]))
    if file then
      content = file.get_content
    else
      content = args.join(" ")
    end if
  else
    // Std in
    content = args.join(" ")
  end if

  i = 1
  matches = []
  for line in content.split("\n")
    ix = line.indexOf(pattern)
    if (not inverse and ix != null) or (inverse and ix == null) then
      // TODO: Allow RegExp patterns? Hard to highlight matches though
      line = line.replace(pattern, "<color=red>" + pattern + "</color>")
      if numbers then line = "<color=yellow>" + i + ":</color>" + line
      matches.push(line)
    end if
    i = i + 1
  end for
  return matches.join("\n")
end function

command["file"] = function(args)
  if args.len != 1 then return usageFor("file")
  path = fixRelativePath(args[0])
  file = HOST_SHELL.host_computer.File(path)
  if not file then return "file: file not found"
  type = "text file"
  if file.is_binary then type = "binary file"
  if file.is_folder then type = "directory"
  return file.name + ": " + type + " (" + formatByteString(file.size) + ")"
end function

command["find"] = function(args)
  if not args.len then return usageFor("find")
  pattern = args[0]
  rootDir = CURRENT_PATH
  if args.len == 2 then rootDir = fixRelativePath(args[1])
  dir = HOST_SHELL.host_computer.File(rootDir)
  if not dir then return "find: file not found"
  
  lines = []
  for found in dirSearch(dir, pattern)
    lines.push(found.obj.path.replace(pattern, "<color=red>" + pattern + "</color>"))
  end for
  return lines.join("\n")
end function

// TODO: This is not working correctly, waiting on Ginger
command["gzip"] = function(args)
  if args.len < 1 or (args.len > 1 and args[0][0] != "-" or args[0].len == 1) then return usageFor("gzip")

  // Supports only 0-127 chars but reduces the size to 50%
  Compress = function(text)
    o = []
    i = 0
    l = text.len - 1
    while i < l
      o.push(char(bitwise("|", bitwise("<<", code(text[i+1]), 7), code(text[i]))))
      i = i + 2
    end while
    if text.len % 2 != 0 then
      o.push(text[-1])
    end if
    return o.join("")
  end function

  Decompress = function(text)
    o = []
    i = 0
    l = text.len - 1
    while i < l
      o.push(char(bitwise(">>", code(text[i]), 7)))
      o.push(char(bitwise("&", code(text[i]), 127)))
      i = i + 1
    end while
    c = bitwise(">>", code(text[-1]), 7)
    if c != 0 then o.push(char(c))
    o.push(char(bitwise("&", code(text[-1]), 127)))
    return o.join("")
  end function


  // Get options for --keep, --decompress --stdout
  options = { "k": false, "d": false, "c": false }
  flags = args[0]
  if flags[0] == "-" then
    for char in flags.values[1:]
      if options.hasIndex(char) then options[char] = true
    end for
    args.remove(args.indexOf(flags))
  end if

  if options.d then
    split = args[0].split(".")
    if args[0].len < 3 or args[0][-3:] != ".gz" then return "gzip: invalid file name, must be *.gz"
  end if

  file = HOST_SHELL.host_computer.File(fixRelativePath(args[0]))
  if not file then return "gzip: file not found"

  output = ""
  outName = ""

  if options.d then
    output = Decompress(file.get_content)
    outName = file.name[:-3] // Remove .gz at end
  else
    output = Compress(file.get_content)
    outName = file.name + ".gz"
  end if

  if options.c then
    return output
  else if options.k then
    HOST_SHELL.host_computer.touch(parent_path(file.path), outName)
    outFile = HOST_SHELL.host_computer.File(parent_path(file.path) + "/" + outName)
    outFile.set_content(output)
  else
    file.set_content(output)
    file.rename(outName)
  end if

  return ""   
end function

command["whoami"] = function(_)
  return ENV.USER
end function

command["history"] = function(args)
  histFile = HOST_SHELL.host_computer.File(ENV.HISTFILE)
  if args.len and args[0] == "-c" then
    histFile.set_content("")
    return "History deleted"
  end if

  i = 1
  lines = []
  for line in histFile.get_content.split("\n")
    lines.push(i + "  " + line.replace(HISTORY_SPLIT, "  "))
    i = i + 1
  end for
  return lines.join("\n")
end function

command["take"] = function(args)
  out = command.mkdir(args)
  if out.len then return out
  return command.cd(args)
end function

command["curl"] = function(args)
  if args.len != 1 or [3,4].indexOf(args[0].split(":").len) == null then return usageFor("curl")
  str = args[0]
  service = str.split("://")[0]
  user = str.split("://")[1].split(":")[0]
  pass = str.split("://")[1].split(":")[1].split("@")[0]
  ip = null
  port = 22
  if service == "ftp" then port = 21
  path = null

  ipPortPath = str.split("://")[1].split(":")[1:].join(":").split("@")[1]

  if ipPortPath.split(":").len == 1 then
    // <IP><path>
    ip = ipPortPath.split("/")[0]
  else
    // <IP>:<port><path>
    ip = ipPortPath.split("/")[0].split(":")[0]
    port = ipPortPath.split("/")[0].split(":")[1].to_int
  end if

  if not is_valid_ip(ip) then
    if is_valid_ip(nslookup(ip)) then
      ip = nslookup(ip)
    else if is_valid_ip(nslookup("www." + ip)) then
      ip = nslookup("www." + ip)
    else
      return "curl: invalid host, must be a valid IP or URL with the specified port open"
    end if
  end if

  path = ipPortPath.split("/")
  path[0] = "" // Replace ip with "" to get leading / for /original/path
  path = path.join("/")

  print([service,user,pass,ip,port,path].join("  "))

  remote = HOST_SHELL.connect_service(ip, port, user, pass, service)
  if not remote then return "curl: could not connect to server"

  targetFile = remote.host_computer.File(path)
  if not targetFile then return "curl: file not found"
  if targetFile.is_folder then return "curl: file is a folder"
  if targetFile.is_binary then return "curl: file is binary"
  if not targetFile.has_permission("r") then return "curl: can't read file, permission denied"

  return targetFile.get_content
end function

command["exec"] = function(args)
  code = args.join(" ")
  // Allow multi-line if no code supplied in args
  if code == "" then
    line = ""
    while 1
      line = user_input("><b> </b>")
      if line == "" then break
      code = code + "\n" + line
    end while
  end if

  comp = HOST_SHELL.host_computer

  // Create temp src file
  comp.touch(DATA_PATH + "/scripts", ".tmpsrc.src")
  tmp = comp.File(DATA_PATH + "/scripts/.tmpsrc.src")
  if not tmp then return "exec: could not create tmp file"

  // Set src content, build, clear src content
  tmp.set_content(code)
  err = HOST_SHELL.build(tmp.path, parent_path(tmp.path))
  tmp.set_content("")
  if err.len then return "exec: " + err.replace("<color=red>", "")

  // Run
  HOST_SHELL.launch(tmp.path[:-4])

  // Clear both files
  tmp.set_content("0")
  HOST_SHELL.build(tmp.path, parent_path(tmp.path))
  tmp.set_content("")
  return ""
end function

command["more"] = function(args)
  if args.len == 0 then return usageFor("more")
  LIMIT = 14
  inputStr = args.join(" ") // Assume stdin

  // Change inputStr if valid file path provided
  if args.len == 1 then
    pathFile = args[0]
    pathFile = fixRelativePath(pathFile)
    file = HOST_SHELL.host_computer.File(pathFile)
    if file then
      if not file.has_permission("r") then return "more: can't read file, permission denied"
      inputStr = file.get_content
    end if
  end if

  lines = inputStr.split("\n")

  i = 0
  while i < lines.len
    if i > 0 and i % LIMIT == 0 and user_input("<color=white>--More--") != "" then break
    print(lines[i])
    i = i + 1
  end while

  return ""
end function

command["crontab"] = function(args)

  // Collect all jobs from crontab file
  if args.len and args[0] != "-l" then return usageFor("crontab")
  cronFile = HOST_SHELL.host_computer.File(DATA_PATH + "/crontab")
  if not cronFile then return "crontab: crontab file not found, restart Gsh"

  jobs = { "yearly": [], "monthly": [], "daily": [], "hourly": [], "startup": [] }
  for line in cronFile.get_content.split("\n")
    if line.trim.indexOf("@") == 0 and line.trim.split(" ").len > 1 then
      timing = line.trim.split(" ")[0][1:]
      if jobs.hasIndex(timing) then jobs[timing].push(line.trim.split(" ")[1:].join(" "))
    end if
  end for

  if not jobs.yearly.len and not jobs.monthly.len and not jobs.daily.len and not jobs.hourly.len and not jobs.startup.len then return "No cron jobs"

  if args.len and args[0] == "-l" then
    lines = []
    for timing in jobs.indexes
      for job in jobs[timing]
        lines.push("@" + timing + " " + job)
      end for
    end for
    return lines.join("\n")
  end if

  // Run startup commands
  for job in jobs.startup
    parseAndRunAndedCommands(job)
  end for

  while 1
    currentMins = current_date.split(" ")[1].split(":")[1].to_int
    waitMins = 60 - currentMins
    waitRealSecs = waitMins * 4 // 4 real seconds per 1 in game minute
    waitRealSecs = waitRealSecs * 1.1 // Add some padding since wait is inaccurate

    print("cron: waiting...")
    wait(waitRealSecs)
    
    // Run all hourly jobs
    for job in jobs.hourly
      parseAndRunAndedCommands(job)
    end for

    // Run all daily jobs if hour is 00
    if current_date.split(" ")[1].split(":")[0] == "00" then
      for job in jobs.daily
        parseAndRunAndedCommands(job)
      end for
    end if

    // Run all monthly jobs if day is 1
    if current_date.split(" ")[0].split("-")[0] == "1" then
      for job in jobs.monthly
        parseAndRunAndedCommands(job)
      end for
    end if

    // Run all yearly jobs if month-day is 1-1
    if current_date.split(" ")[0].indexOf("1-1") == 0 then
      for job in jobs.yearly
        parseAndRunAndedCommands(job)
      end for
    end if
  end while
end function

command["base64"] = function(args)
  alph = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  Ox3f = 63
  Oxff = 255

  band = function(x, y) 
    return bitwise("&", x, y) 
  end function
  bshl = function(x, y)
    return bitwise("<<", x, y)
  end function
  bushr = function(x, y)
    return bitwise(">>>", x, y)
  end function
  _encode = function(inp)
    i = 0
    b64e = ""
    p = ""
    c = inp.len % 3
    if c > 0 then
      for _ in range(1, c - 1)
        p = p + "="
        inp.push(0)
      end for
    end if
    while i < inp.len - 1
      n = bshl(inp[i], 16) + bshl(inp[i + 1], 8) + inp[i + 2]
      n = [band(bushr(n, 18), Ox3f), band(bushr(n, 12), Ox3f), band(bushr(n, 6), Ox3f), band(n, Ox3f)]
      b64e = b64e + alph[n[0]] + alph[n[1]] + alph[n[2]] + alph[n[3]]
      i = i + 3
    end while
    return b64e[:b64e.len - p.len] + p
  end function
  _decode = function(inp)
    b64d = []
    p = ""
    for i in range(inp.len - 2,inp.len - 1)
      if inp[i] == "=" then p = p + "A"
    end for
    inp = inp[:inp.len - p.len] + p
    i = 0
    while i < inp.len
      n = bshl(alph.indexOf(inp[i]), 18) + bshl(alph.indexOf(inp[i + 1]), 12) + bshl(alph.indexOf(inp[i + 2]), 6)+alph.indexOf(inp[i + 3])
      b64d = b64d + [band(bushr(n, 16), Oxff), band(bushr(n, 8), Oxff), band(n, Oxff)]
      i = i + 4
    end while    
    return b64d[:b64d.len - p.len]
  end function
  b64encode = function(plainStr)
    arr = []
    for c in plainStr
      arr.push(c.code)
    end for
    return _encode(arr)
  end function
  b64decode = function(encStr)
    dec = _decode(encStr)
    plain = ""
    for i in dec
      plain = plain + char(i)
    end for
    return plain
  end function


  if not args.len then return usageFor("base64")

  if args[0] == "-d" then return b64decode(args[1:].join(" "))
  return b64encode(args.join(" "))
end function

command["which"] = function(args)
  if args.len != 1 then return usageFor("which")
  comm = args[0]
  out = comm + " not found"

  if USER_COMMANDS.indexOf(comm) != null then
    out = DATA_PATH + "/scripts/" + comm
  else if command.hasIndex(comm) then
    out = "internal gsh command"
  end if

  return out
end function

command["null"] = function(_)
  return ""
end function

command["update"] = function(_)
  hmac = function(input)
    alph = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
    chars = input.values
    hash = ""
    i = current_date.split(" ")[1].split(":")[1].to_int
    ii = 0
    for _ in range(0, 31)
      if i >= alph.len then i = 0
      if ii >= chars.len then ii = 0
      hash = hash + alph[(i * code(chars[ii])) % alph.len]
      i = i + 1
      ii = ii + 1
    end for
    return hash
  end function
  
  print("Connecting to server")
  password = SERVER_PASS_BASE + hmac(current_date + SERVER_HMAC_SECRET)
  server = HOST_SHELL.connect_service(SERVER_IP, 22, SERVER_USER, password)
  if not server then return "update: could not connect to Gsh server, please try again"
  print("Connected")

  version = server.host_computer.File("/root/version")
  if not version then return "update: could not get latest version"
  version = version.get_content.trim

  if version != _GSH_VERSION_ then
    print("Update available, preparing to download version " + version)

    // Check server Gsh binary validity
    print("Verifying validity of Gsh binary on server")
    server.launch("/root/gsh", "validate_self")
    checkFile = server.host_computer.File("/root/.ck")
    hmac = md5(current_date + SERVER_PASS_BASE)
    if not checkFile or checkFile.get_content.trim != hmac then
      return "update: <color=red>GSH BINARY VERIFICATION FAILED</color>\nGsh server may be compromised, aborting to avoid malicious download"
    end if
    checkFile.set_content("")

    // Download valid updated binary
    print("Verification complete, downloading\n") // newline or scp overwrites
    wait(0.5) // Wait or scp prints before above line
    res = server.scp("/root/gsh", parent_path(program_path), HOST_SHELL)
    if res != 1 then return "update: could not download update"
    exit("Update complete\nRestart Gsh, then use the <b>changelog</b> command to view details")
  end if
  
  return "Gsh already up to date"
end function

command["scp"] = function(args)
  if args.len != 2 and args.len != 4 then return usageFor("scp")
  port = 22

  if args.indexOf("-p") != null then
    ix = args.indexOf("-p")
    if ix == args.len - 1 then return usageFor("scp")
    args.remove(ix)
    port = args[ix].to_int
    if typeof(port) != "number" then return usageFor("scp")
    args.remove(ix)
    if args.len != 2 then return usageFor("scp")
  end if

  from = args[0]
  to = args[1]
  mode = "upload"
  remoteUser = null
  remoteIp = null
  sourcePath = null
  destPath = null

  if from.indexOf("@") and from.indexOf(":") then
    remoteUser = from.split("@")[0]
    remoteIp = from.split("@")[1].split(":")[0]
    sourcePath = from.split(":")[1]
    destPath = fixRelativePath(to)
    mode = "download"
  else if to.indexOf("@") and to.indexOf(":") then
    remoteUser = to.split("@")[0]
    remoteIp = to.split("@")[1].split(":")[0]
    destPath = to.split(":")[1]
    sourcePath = fixRelativePath(from)
  else
    return usageFor("scp")
  end if

  if not is_valid_ip(remoteIp) or not get_router(remoteIp) then return "scp: destination host unreachable"
  
  remotePass = user_input(remoteUser + "@" + remoteIp + "'s password: ", 1)

  remoteShell = HOST_SHELL.connect_service(remoteIp, port, remoteUser, remotePass, "ssh")
  if not remoteShell then return "scp: can't connect, please try again."

  // Copy the file
  res = null
  if mode == "download" then
    res = remoteShell.scp(sourcePath, destPath, HOST_SHELL)
  else
    res = HOST_SHELL.scp(sourcePath, destPath, remoteShell)
  end if

  if typeof(res) == "string" then return "scp: " + res
  return ""
end function

command["changelog"] = function(_)
  lines = []
  lines.push("v2.1.0")
  lines.push("<b></b> • Added <b>changelog</b> command")
  lines.push("<b></b> • Changed default pipe operator to <b>!</b>")
  lines.push("<b></b> • Fixed bug with monthly cron jobs")
  lines.push("<b></b> • Clarified output in a few commands")
  
  lines.push("\nv2.1.1")
  lines.push("<b></b> • Exit Gsh after successful update")

  lines.push("\nv2.1.2")
  lines.push("<b></b> • Updated manual to explain external binary usage")
  
  lines.push("\nv2.2.0")
  lines.push("<b></b> • Added -c option to run single commands, see `man` for info")

  lines.push("\nv2.3.0")
  lines.push("<b></b> • Added scp command")

  lines.push("\nv2.3.1")
  lines.push("<b></b> • Fix find bug")
  return lines.join("\n")
end function

command["man"] = function(args)
  if not args.len then
    if CONFIG.MAN_CLEAR_SCREEN then clear_screen
    lines = ["<align=center><b>GSH MANUAL v" + _GSH_VERSION_]
    lines.push("Gsh works just like the normal Grey Hack terminal.")
    lines.push("All script based commands are implemented with the same or similar usage.")
    lines.push("However, there are a few key differences from the normal terminal:")
    
    // Pipe
    lines.push("\n+ The <b>pipe</b> operator <b>" + CONFIG.PIPE_OPERATOR + "</b> redirects output of the previous command to the input of the next.")
    lines.push("<b></b>  This means you can leave off certain arguments to commands and have them read from the previous output.")
    lines.push("<b></b>  Example: <b>echo ""gsh"" " + CONFIG.PIPE_OPERATOR + " md5 " + CONFIG.PIPE_OPERATOR + " tee /etc/passwd")
    
    // And
    lines.push("\n+ The <b>and</b> operator <b>" + CONFIG.AND_OPERATOR + "</b> runs commands separately, one after the other, only if the previous was successful.")
    lines.push("<b></b>  Example: <b>mkdir new " + CONFIG.AND_OPERATOR + " cd new")

    lines.push("\nThe <b>pipe</b> and <b>and</b> characters can both be customized in <b>.gshrc")

    // ! History
    lines.push("\n+ The <b>!</b> character runs previous commands from the command history")
    lines.push("<b></b>  Run the <b>history</b> command to see command history, then:")
    lines.push("<b></b>  Use <b>!n</b> to run command number <i>n</i> from history")
    lines.push("<b></b>  Use <b>!-n</b> to run the <i>nth</i> from last command from history")
    lines.push("<b></b>  Use <b>!!</b> to run the most recent command (same as !-1)")

    lines.push("\n- The up arrow does not work inside Gsh, use the history usage above instead")
    
    lines.push("\n+ Variables are supported, use percent sign <b>%</b> to denote a variable getter")
    lines.push("<b></b>  Example: <b>ME=pot " + CONFIG.AND_OPERATOR + " echo ""Hello, %ME""")
    lines.push("<b></b>  To store or update a variable globally, use the <b>export</b> keyword")
    lines.push("<b></b>  This will save the variable in <b>.gshrc</b> for future usage")
    lines.push("<b></b>  Example: <b>export ME=pot")
    lines.push("<b></b>  Run the command `env` from Gsh to list all variables in the session")

    lines.push("\n- Tab completion does <b>not</b> work inside Gsh")
    lines.push("<b></b>  Something similar <i>may</i> be implemented in the future")

    lines.push("\nYou can also create your own scripts to be loaded in as usable commands")
    lines.push("These will be available as new commands, or will override built-in Gsh commands with the same name")
    lines.push("Check out <b>" + DATA_PATH + "/README.txt</b> for more information")
    
    // Running commands
    lines.push("\nTo run all other binaries on your machine, prepend with <b>./</b> like <b>./nmap</b>")
    lines.push("This will search your current directory and your PATH for executable files with that name")
    lines.push("External binary output is not retrievable, so output will not be piped to other commands")

    lines.push("\nTo run a single command and exit, use the `-c` option")
    lines.push("Example: <b>gsh -c cat /etc/passwd " + CONFIG.PIPE_OPERATOR + " grep root")
    
    lines.push("\nIf you would like to create or edit built-in manual pages, create a file in <b>" + DATA_PATH + "/man</b>")
    lines.push("\nTo view usage of a specific command, run <b>man [command]")
    lines.push("To list all available commands, run <b>man -l")
    return lines.join("\n")
  end if

  if args[0] == "-l" then
    if CONFIG.MAN_CLEAR_SCREEN then clear_screen
    lines = []
    // Print 4 columns
    comms = MAN.indexes + USER_COMMANDS
    comms.sort
    i = 0
    while i < comms.len
      line = comms[i]
      i = i + 1
      if i < comms.len then line = line + " " + comms[i]
      i = i + 1
      if i < comms.len then line = line + " " + comms[i]
      i = i + 1
      if i < comms.len then line = line + " " + comms[i]
      i = i + 1
      lines.push(line)
    end while

    return "<align=center>GSH COMMANDS\n" + format_columns(lines.join("\n"))
  end if

  comm = args[0]
  if not MAN.hasIndex(comm) then return "No manual entry for " + comm

  if CONFIG.MAN_CLEAR_SCREEN then clear_screen
  man = MAN[comm]
  lines = ["<align=center><b><u>" + comm.upper +"</u> MANUAL"]
  lines.push("<b>NAME")
  lines.push(comm + " - " + man.d)
  lines.push("\n<b>USAGE")
  lines.push(man.u.replace("|", CONFIG.PIPE_OPERATOR).replace("&&", CONFIG.AND_OPERATOR))
  lines.push("\n<b>EXAMPLE")
  lines.push(man.e.replace("|", CONFIG.PIPE_OPERATOR).replace("&&", CONFIG.AND_OPERATOR))
  return lines.join("\n")
end function

// Main functions
init = function(headless = false)
  globals.HOST_SHELL = get_shell
  globals.CURRENT_PATH = current_path
  globals.CRYPTO = loadLibrary("crypto.so")
  globals.META = loadLibrary("metaxploit.so")

  if headless then return

  comp = HOST_SHELL.host_computer
  isFirstRun = false

  // Set up data files
  if not comp.File(DATA_PATH) then
    isFirstRun = true
    print("First run detected, initializing...")
    print("Created Gsh directory at <b>" + DATA_PATH)
  end if
  comp.create_folder(parent_path(DATA_PATH), DATA_PATH.split("/")[-1])
  comp.create_folder(DATA_PATH, "man")
  comp.create_folder(DATA_PATH, "scripts")
  comp.touch(DATA_PATH, ".tmp")
  comp.touch(DATA_PATH + "/scripts", ".tmpsrc.src")
  comp.touch(DATA_PATH, ".gshrc")
  comp.touch(DATA_PATH, ".gsh_history")
  comp.touch(DATA_PATH, "crontab")

  // Populate .gshrc if first run
  if isFirstRun then
    cfgFile = comp.File(DATA_PATH + "/.gshrc")
    lines = ["# This is the Gsh config file, it contains configuration and environment variables."]

    lines.push("\n# Use one key=value pair per line to create environment variables.")
    lines.push("# These will be loaded every time Gsh runs.")
    lines.push("# All environment variable values must be strings, except PATH.")
    lines.push("# PATH is the ONLY environment variable which gets parsed as a list of strings.")
    lines.push("\nPATH=" + ENV.PATH.join(":"))
    lines.push("# EXAMPLE=string_value")

    lines.push("\n# Below are the available Gsh configuration variables.")
    lines.push("# These begin with 'GSH_' and have string or boolean (0 or 1) values.")
    lines.push("# Use them to customize Gsh. They will not be loaded as environment variables.")
    lines.push("# There are 4 special variables available for use ONLY in GSH_INPUT_PROMPT: %USER%, %CURRENT_PATH%, %IP%, and %LAN%.")
    lines.push("# These variables in GSH_INPUT_PROMPT will be injected with up-to-date values.")
    lines.push("# The default config values are shown below, uncomment and edit to customize.\n")
    
    for key in CONFIG.indexes
      lines.push("# GSH_" + key + "=" + CONFIG[key])
    end for
    cfgFile.set_content(lines.join("\n"))
  end if

  // Create README
  comp.touch(DATA_PATH, "README.txt")
  readme = comp.File(DATA_PATH + "/README.txt")
  if isFirstRun then print("Created <b>" + DATA_PATH + "/README.txt")
  // Write README every program run so it is always correct and available
  lines = ["Grey Shell v" + _GSH_VERSION_ + "\n"]
  lines.push("Create any user scripts you want inside the /scripts folder")
  lines.push("If a .src file is found with no matching binary, it will be built into a binary usable by Gsh")
  lines.push("Then you can use the command anywhere in Gsh, and can even override default commands")
  lines.push("Once Gsh has built the command into a binary, you may delete the .src file")
  lines.push("\n* User script files must contain a main function with the same name as the file")
  lines.push("  Example: If the file is `hack.src` then it must contain a function named `hack`")
  lines.push("\n* All arguments (and stdin) will be passed into globals.params like any normal program")
  lines.push("\n* The main function MUST return a string - even if it is empty like """"")
  lines.push("  This is the only way for Gsh to communicate with user scripts")
  lines.push("\nFor Gsh usage and command info, run the `man` command in Gsh")
  lines.push("User-made man pages can be added as well, check out `" + DATA_PATH +"/man/_example`")
  lines.push("\nGlobal options and environment variables are saved to `.gshrc` in this directory")
  lines.push("You can either add variables manually, or use the `export` command in Gsh")
  readme.set_content(lines.join("\n"))

  if isFirstRun then
    // Populate crontab with examples
    cronFile = comp.File(DATA_PATH + "/crontab")
    lines = ["# Create cron jobs in this file, then run them with the `crontab` command"]
    lines.push("# Below are some examples with the available intervals")
    lines.push("# All intervals are in native Grey Hack time")
    lines.push("\n# @startup echo ""This runs when crontab is first launched""")
    lines.push("# @hourly echo ""This runs at the top of every hour""")
    lines.push("# @daily echo ""This runs at midnight each day""")
    lines.push("# @monthly echo ""This runs at midnight the first day of each month""")
    lines.push("# @yearly echo ""This runs at midnight the first day of each year""")
    cronFile.set_content(lines.join("\n"))
    print("Created cron file at <b>" + DATA_PATH + "/crontab")

    // Create example man page
    comp.touch(DATA_PATH + "/man", "_example")
    example = comp.File(DATA_PATH + "/man/_example")
    lines = ["DESCRIPTION"]
    lines.push("short description of the command")
    lines.push("\nUSAGE")
    lines.push("example [-v] <file>")
    lines.push("\nEXAMPLE")
    lines.push("example /etc/passwd")
    lines.push("example -v /etc/passwd")
    example.set_content(lines.join("\n"))
    print("Created example manual page at <b>" + DATA_PATH + "/man/_example")

    // Create example user script .src file
    comp.touch(DATA_PATH + "/scripts", "_example.src")
    example = comp.File(DATA_PATH + "/scripts/_example.src")
    lines = ["_example = function()"]
    lines.push("  return params.join("" "")")
    lines.push("end function")
    example.set_content(lines.join("\n"))
    print("Created example user script at <b>" + DATA_PATH + "/scripts/_example.src")
  end if

  // Load env vars and custom prompt from .gshrc
  readConfigFile
  print("Loaded environment variables from <b>.gshrc")

  // Load user scripts
  loadUserScripts

  // Load and initialize manual for usage
  setupManual

  print("Gsh ready")
end function

parseHistoryUsage = function(input)
  histFile = HOST_SHELL.host_computer.File(ENV.HISTFILE)
  lines = histFile.get_content.split("\n")
  if not input.len or not lines.len then return ""
  if input.len < 1 then
    print("Invalid history usage, refer to manual")
    return ""
  end if
  if input == "!!" then
    // Last command
    return lines[-1].split(HISTORY_SPLIT)[-1]
  else if input.len > 2 and input[1] == "-" and typeof(input[2:].to_int) == "number" then
    // Last command - n
    n = input[2:].to_int
    if lines.len >= n then return lines[n * -1].split(HISTORY_SPLIT)[-1]
  else if input.len >= 2 and typeof(input[1:].to_int) == "number" then
    // Command n
    n = input[1:].to_int - 1
    if lines.hasIndex(n) then return lines[n].split(HISTORY_SPLIT)[-1]
  end if
  return ""
end function

parseAndRunCommands = function(input)
  comp = HOST_SHELL.host_computer
  // Replace vars
  for var in ENV.indexes
    varStr = ENV[var]
    if typeof(varStr) == "list" then varStr = varStr.join(":")
    input = input.replace("%" + var, varStr)
  end for

  stdio = ""
  for commandEntry in input.trim.split(CONFIG.PIPE_OPERATOR.replace("?", "\?"))
    parts = commandEntry.trim.split(" ")
    comm = parts[0]
    args = []
    if parts.len > 1 then args = parts[1:]
    if stdio.len then args = args + stdio.split(" ")

    if comm == "export" and args.len and args[0].split("=").len == 2 then
      // Export var to cfg file and save in session to keep synced
      split = args[0].split("=")
      val = split[1]
      if val.indexOf(":") != null then val = val.split(":")
      ENV[split[0]] = val
      updateConfigFileVar(split[0], val)

    else if comm.split("=").len == 2 then
      // Session variable assignment
      split = comm.split("=")
      val = split[1]
      if val.indexOf(":") != null then val = val.split(":")
      ENV[split[0]] = val
      print("Set variable for session")

    else if comm.len > 2 and comm[:2] == "./" then
      // Allow launching binaries in PATH with ./
      // Otherwise they always override Gsh commands
      found = false
      for rootPath in [CURRENT_PATH] + ENV.PATH
        file = comp.File(rootPath + "/" + comm[2:])
        if file and file.is_binary then
          HOST_SHELL.launch(file.path, args.join(" "))
          found = true
          break
        end if
      end for
      stdio = ""
      if not found then stdio = "Program not found in current directory or PATH"

    else if USER_COMMANDS.indexOf(comm) != null then
      // User commands to allow overriding defaults ones
      userScriptFile = comp.File(DATA_PATH + "/scripts/" + comm)
      tmpFile = comp.File(DATA_PATH + "/.tmp")
      if not userScriptFile or not tmpFile then continue

      safeArgs = args.join(" ")
      for char in ILLEGAL_PARAM_CHARS.indexes
        safeArgs = safeArgs.replace(char, ILLEGAL_PARAM_CHARS[char])
      end for
      HOST_SHELL.launch(userScriptFile.path, safeArgs)

      // Read response from .tmp file and clear it
      stdio = tmpFile.get_content
      tmpFile.set_content("")

    else if command.hasIndex(comm) then
      // Default commands
      fn = command[comm]
      stdio = fn(args)

    else
      stdio = "gsh: command not found: " + comm
      break
    end if
  end for
  if stdio != "" then print(stdio)
  return stdio
end function

parseAndRunAndedCommands = function(inputStr)
  for anded in inputStr.trim.split(CONFIG.AND_OPERATOR.replace("?", "\?"))
    output = parseAndRunCommands(anded.trim)
    lastCommand = anded.split(CONFIG.PIPE_OPERATOR)[-1].trim
    if lastCommand.len then
      lastCommName = lastCommand.split(" ")[0].trim
      if output.indexOf(lastCommName + ": ") == 0 or output.indexOf("gsh: ") == 0 then break // Error
    end if
  end for
end function

run = function()
  histFile = HOST_SHELL.host_computer.File(ENV.HISTFILE)
  while 1
    inputStr = user_input(createInputStr(CONFIG.INPUT_PROMPT))
    if inputStr.len and inputStr[0] == "!" then inputStr = parseHistoryUsage(inputStr)
    if not inputStr.len then continue

    newHist = histFile.get_content
    if newHist != "" then newHist = newHist + "\n"
    newHist = newHist + current_date + HISTORY_SPLIT + inputStr
    histFile.set_content(newHist)
    if inputStr == "help" then inputStr = "man"
    parseAndRunAndedCommands(inputStr)
  end while
end function


if params and params[0] == "validate_self" then
  // Populate a file with a secret only a valid Gsh could know
  // This is used in `update` command to verify server Gsh binary before downloading
  get_shell.host_computer.touch("/root", ".ck")
  hmacFile = get_shell.host_computer.File("/root/.ck")
  hmac = md5(current_date + SERVER_PASS_BASE)
  hmacFile.set_content(hmac)
  exit
end if

if params and params[0] == "-c" then
  init(true)
  parseAndRunAndedCommands(params[1:].join(" "))
else
  print("<color=white><smallcaps><size=115%><b>Gsh</b></size></smallcaps> v" + _GSH_VERSION_ + " by Pot")
  init
  run
end if
