TOTP = {}
TOTP.CODE_LENGTH = 6
TOTP.INTERVAL = 60 * 5 // 5 game minutes (20 IRL seconds)
TOTP.ALPHA = false // Default 0-9 only

TOTP._getTime = function()
  dateStr = current_date
  dateTime = dateStr.split(" ")
  dateParts = dateTime[0].split("-")
  timeParts = dateTime[1].split(":")

  years = dateParts[2].to_int - 1990
  months = dateParts[1].to_int - 1
  days = dateParts[0].to_int - 1
  hours = timeParts[0].to_int
  minutes = timeParts[1].to_int

  seconds = (minutes * 60) + (hours * 60 * 60) + (days * 24 * 60 * 60) + (months * 30 * 24 * 60 * 60) + (years * 12 * 30 * 24 * 60 * 60)
  return seconds
end function

TOTP._getSteps = function()
  return floor(self._getTime / self.INTERVAL)
end function

TOTP.generate = function(seed)
  steps = self._getSteps
  hmac = md5(seed + steps)
  i = code(hmac[0]) % hmac.len
  codes = []

  while codes.len < self.CODE_LENGTH
    if i >= hmac.len then i = 0
    c = hmac[i]
    if not self.ALPHA then c = code(c) % 10
    codes.push(c)
    i = i + 1
  end while

  return codes.join("")
end function

TOTP.format = function(otp, sep = " ")
  split = floor(otp.len / 2)
  return otp[:split] + sep + otp[split:]
end function

// Util functions
//-----------------------------------------
loadLibrary = function(libFileName)
	paths = [current_path,"/lib","/home/guest"]
	for p in paths
		lib = include_lib(p + "/" + libFileName)
		if lib then
      print(_grey("Loaded " + libFileName + " from " + p))
      return lib
    end if
	end for
	error("Could not load library: " + _bold(libFileName))
	return false
end function

getMetaVersion = function()
  if not globals.meta then globals.meta = loadLibrary("metaxploit.so")
  if not meta then return null
  paths = [current_path, "/lib"]
  path = null
	for p in paths
    _p = p + "/" + "metaxploit.so"
		lib = include_lib(_p)
		if lib then
      path = _p
      break
    end if
	end for
  if not path then return null
	
  metaMetaLib = meta.load(path)
  return metaMetaLib.version
end function

_colorStr = function(s, c)
  o = []
  if typeof(s) != "string" then s = "" + s
  for line in s.split("\n")
    o.push("<color=#" + c + ">" + line + "</color>")
  end for
  return o.join("\n")
end function

_blue = function(s)
  return _colorStr(s, "4a64ff")
end function

_white = function(s)
  return _colorStr(s, "ffffff")
end function

_grey = function(s)
  return _colorStr(s, "aaaaaa")
end function

_red = function(s)
  return _colorStr(s, "e2126b")
end function

_bold = function(s)
  return "<b>" + s + "</b>"
end function

printHeader = function()
  print(_bold(_blue(PROGRAM_NAME)))
  version = getMetaVersion
  if version then
    print(_grey("Using metaxploit v" + getMetaVersion))
  else
    error("Metaxploit not found, functionality will be limited")
  end if
end function

// (section) [perms]@[IP-LAN]
// > _
userInputStr = function(section, ip, lan = null, perms = null)
  sectionStr = _blue("(" + section.lower + ")")
  if not ip and not lan then
    lan = HOST_SHELL.host_computer.local_ip
  end if
  if ip then
    ip = _red(ip)
    sectionStr = _red("(" + section.lower + ")")
  else if get_router then
    ip = get_router.public_ip
  else
    ip = "?" // When no wifi at game start
  end if
  if perms then
    if perms == "root" then
      perms = _red(perms)
    else if perms == "guest" then
      perms = _grey(perms)
    else
      perms = _blue(perms)
    end if
  else
    perms = _grey("-")
  end if

  ipStr = _bold(ip)
  if lan then ipStr = ipStr + _grey("-" + lan)

  return "\n" + _white(_bold(sectionStr) + " [" + perms + "]" + _grey("@") + "[" + ipStr + "]" + "\n" + _white(_bold("> ")))
end function

isAParam = function(paramType)
	for param in params
		if param.lower == paramType.lower then return true
	end for
	return false
end function

error = function(str, _exit = false)
  print(_red(_bold(" ERROR: ")) + _grey(str))
  if _exit then exit
end function

padSpaces = function(str, len, char=" ")
	if typeof(str) == "number" then str = str + ""
	if str.len >= len then return str
	padString = ""
	i = len - str.len
	while i > 0
		padString = padString + char
		i = i - 1
	end while
	return (str + padString)
end function

printHelpCommands = function(commands = [])
  commands = commands + [{ "title": "General Commands:" }, { "title": "help", "desc": "Show this menu" }, { "title": "exit", "desc": "Go back" }]

  maxLen = 0
  for command in commands
    if command.title.len > maxLen then maxLen = command.title.len
  end for

  strs = []
  for command in commands
    if command.hasIndex("desc") then
      strs.push(" " + _white(padSpaces(command.title, maxLen)) + _blue(" -> ") + _grey(command.desc))
    else
      strs.push(_bold(_white(command.title)))
    end if
  end for
  strs = [""] + strs
  print(strs.join("\n"))
end function

getRandomIp = function()
  octets = []
  for i in range(0, 3)
    if i == 0 then
      octets.push(ceil(rnd * 223))
    else
      octets.push(floor(rnd * 256))
    end if
  end for
	return octets.join(".")
end function

getPermsStr = function(file)
  perms = ""
  for p in ["R", "W", "X"]
    if file.has_permission(p.lower) then perms = perms + p
  end for
  if not perms.len then perms = "-"
  return perms
end function

getFiles = function(dir, keyword)
  files = dir.get_files
	res = []
  
  for file in files
    if keyword == "all" or file.path.indexOf(keyword) != null then
      type = "txt"
      if file.is_binary then type = "bin"
      description = file.permissions + " " + getPermsStr(file) + " " + file.path + " " + file.owner + " " + file.group + " " + file.size + " " + type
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
      description = folder.permissions + " " + getPermsStr(folder) + " " + folder.path + " " + folder.owner + " " + folder.group + " " + folder.size + " dir"
      res.push({ "obj": folder, "desc": description }) 
    end if

    res = res + getFiles(folder, keyword)
    res = res + getFolders(folder, keyword)
  end for

	return res
end function

dirSearch = function(rootDir, keyword = "all")
	if rootDir.parent then rootDir = getRootDir(rootDir)
	results = getFolders(rootDir, keyword)

	return results
end function

getSpecificFile = function(file, path)
  foundFiles = dirSearch(file, path.split("/")[-1])
  foundFile = null
  for found in foundFiles
    if found.obj.path == path then foundFile = found.obj
  end for
  return foundFile
end function

getRootDir = function(file)
  _file = file
  while _file.parent
    _file = _file.parent
  end while
  return _file
end function

printObjects = function(objects, isLocal = false)
  objStrs = []

  i = 1
  for obj in objects
    str = "[" + i + "] " + obj.type + " " + obj.perms + " " + obj.mem + " " + obj.val
    if not isLocal then str = str + " " + obj.port + " " + obj.lan
    objStrs.push(str)
    i = i + 1
  end for

  heading = "ID TYPE PERMS MEMORY VALUE"
  if isLocal then
    heading = heading + "\n"
  else
    heading = heading + " PORT LAN\n"
  end if
  
  out = format_columns(heading + objStrs.join("\n"))
  hr = createHr(getLongestStr(out.split("\n")).len)
  print(hr + _white(out) + hr)
end function

createHr = function(len = 24, sep = "=", newLines = true)
  hr = ""
  for i in range(1, len)
    hr = hr + sep
  end for
  hr = _grey(hr)
  if newLines then hr = "\n" + hr + "\n"
  return hr
end function

max = function(a, b)
  if a > b then return a
  return b
end function

getLongestStr = function(list)
  maxIx = 0
  for e in list
    if e.len > list[maxIx].len then maxIx = list.indexOf(e)
  end for
  return list[maxIx]
end function

removeDuplicateObjs = function(objects)
  filtered = []
  keys = []
  for vuln in objects
    key = vuln.type + vuln.mem + vuln.val + vuln.lan + vuln.port
    if keys.indexOf(key) == null then
      keys.push(key)
      filtered.push(vuln)
    end if
  end for
  return filtered
end function

removeDuplicateStrs = function(strs)
  filtered = []
  for s in strs
    if filtered.indexOf(s) == null then
      filtered.push(s)
    end if
  end for
  return filtered
end function

selfDestruct = function()
  _self = HOST_SHELL.host_computer.File(program_path)
  if not _self or not _self.has_permission("w") then return
  _self.delete
  userTrashPath = "/" + active_user + "/.Trash/"
  if active_user != "root" then userTrashPath = "/home" + userTrashPath
  trashFile = HOST_SHELL.host_computer.File(userTrashPath + program_path.split("/")[-1])
  if trashFile then trashFile.delete
  exit
end function

guessPerms = function(res)
  rootDir = null
  homeDir = null
  comp = null

  if typeof(res) == "file" then
    rootDir = getRootDir(res)
  else if typeof(res) == "computer" then
    rootDir = res.File("/")
    comp = res
  else if typeof(res) == "shell" then
    rootDir = res.host_computer.File("/")
    comp = res.host_computer
  else
    return "unknown"
  end if

  // Easy root check
  if comp and comp.create_group("root", "test") == 1 then
    comp.delete_group("root", "test")
    return "root"
  end if

  // Easy user check
  if homeDir then
    // Loop through, see if a dir is writable
    for dir in homeDir.get_folders
      if dir.name == "guest" then continue
      if dir.has_permission("w") then return dir.name
    end for
  end if

  // Slow fallback check
  allFiles = dirSearch(rootDir)
  rootFile = null
  userFile = null
  guestFile = null

  for _file in allFiles
    file = _file.obj
    if not rootFile and file.owner == "root" and file.group == "root" and file.permissions[-3] != "r" and file.permissions[-6] != "r" then
      rootFile = file
    else if not userFile and file.owner != "guest" and file.group != "root" and file.permissions[-3] != "r" then
      userFile = file
    else if not guestFile and (file.owner == "guest" or file.permissions[-3] == "r") then
      guestFile = file
    end if
    if rootFile and userFile and guestFile then break
  end for

  if rootFile and rootFile.has_permission("r") then
    return "root"
  else if userFile and userFile.has_permission("r") then
    return "user"
  else if guestFile and guestFile.has_permission("r") then
    return "guest"
  end if
  
  return "guest"
end function

authorize = function()
  _pass = "fucktrump"
  if params.indexOf(_pass + current_date.split(" ")[1][:2]) != null then return
  print(_white(_bold(TOTP.format(TOTP.generate(OTP_SEED)))))
  input = user_input(_white(_bold("> ")))
  // Add hour to pass, if 23:04 then pass is "fucktrump23"
  pass = _pass + current_date.split(" ")[1][:2]
  if input != pass then selfDestruct
end function

summarizeRequirements = function(reqs)
  _reqs = []
  for req in reqs
    if req.indexOf("namespace") != null then
      // Lib at version x
      split = req.split("<b>")
      lib = split[1].split("</b>")[0]
      version = split[2].split("</b>")[0]
      _reqs.push(lib + " v" + version)
    else if req.indexOf("root") != null then
      // Active root user
      _reqs.push("Active root user")
    else if req.indexOf("an active") != null then
      _reqs.push("Active user")
    else if req.indexOf("registered") != null then
      num = req.split(" ")[-1].replace(".", "")
      _reqs.push(num + " registered users")
    else if req.indexOf("port forwarding") != null then
      num = req.split(" ")[0]
      _reqs.push(num + " ports forwarded")
    else if req.indexOf("existing connection") != null then
      _reqs.push("In local network")
    else
      _reqs.push(req)
    end if
  end for
  return _reqs
end function

scanLib = function(metaLib)
  mems = meta.scan(metaLib)
  results = []

  for mem in mems
    scanRes = meta.scan_address(metaLib, mem)
    _vals = scanRes.split("Unsafe check: ")[1:]
    for _val in _vals
      val = _val.split("<b>")[1].split("</b>")[0]
      reqs = _val.split("Buffer overflow.")[1].trim.replace("* ", "").split("\n")
      if reqs[0] == "" then reqs = []
      results.push({ "mem": mem, "val": val, "reqs": summarizeRequirements(reqs) })
    end for
  end for

  key = metaLib.lib_name + metaLib.version
  VULNS[key] = results

  // Save vulns to file if param supplied
  if meta and isAParam("-s") or isAParam("--save") then
    metaVersion = getMetaVersion
    HOST_SHELL.host_computer.create_folder(current_path, "stuxvulns")
    HOST_SHELL.host_computer.create_folder(current_path + "/stuxvulns", metaVersion)
    HOST_SHELL.host_computer.touch(current_path + "/stuxvulns/" + metaVersion, key)
    vulnsFile = HOST_SHELL.host_computer.File(current_path + "/stuxvulns/" + metaVersion + "/" + key)
    if not vulnsFile then return results

    out = []
    for vuln in results
      out.push(vuln.mem + "::" + vuln.val + "::" + vuln.reqs.join(",,"))
    end for

    vulnsFile.set_content(out.join("\n"))
    vulnsFile.chmod("u-wrx")
    vulnsFile.chmod("g-wrx")
    vulnsFile.chmod("o-wrx")
  end if

  return results
end function

loadVulns = function(metaLib)
  key = metaLib.lib_name + metaLib.version
  if VULNS.hasIndex(key) then return VULNS[key]

  if meta and isAParam("-s") or isAParam("--save") then
    metaVersion = getMetaVersion
    if not metaVersion then return null
    vulnsFile = HOST_SHELL.host_computer.File(current_path + "/stuxvulns/" + metaVersion + "/" + key)
    if not vulnsFile or not vulnsFile.get_content then return null
    vulns = []
    for line in vulnsFile.get_content.split("\n")
      split = line.split("::")
      if not split then continue // idk crashes sometimes
      if split.len < 2 then continue
      reqs = split[2].split(",,")
      if reqs[0] == "" then reqs = []
      vulns.push({ "mem": split[0], "val": split[1], "reqs": reqs })
    end for
    if vulns.len then
      VULNS[key] = vulns
      return vulns
    end if
  end if
  return null
end function

resolveIp = function(_ip)
  ip = _ip
  if not is_valid_ip(ip) then ip = nslookup(_ip)
  if not is_valid_ip(ip) then ip = nslookup("www." + _ip)
  if not is_valid_ip(ip) then return null
  return ip
end function

moveLogFile = function()
  if active_user != "root" then return
	comp = HOST_SHELL.host_computer
	log = comp.File("/var/system.log")
	if not log then
		// Create and delete a file so log file is created if it does not yet exist
		comp.touch("/home/guest/Desktop", ".setup")
		file = comp.File("/home/guest/Desktop/.setup")
		if file then file.delete
		log = comp.File("/var/system.log")
		if not log then return
	end if
	log.move("/var", "system.log.bak")
end function

returnLogFile = function()
  if active_user != "root" then return
	comp = HOST_SHELL.host_computer
	bak = comp.File("/var/system.log.bak")
	if bak then	bak.move("/var", "system.log")
end function

// General functions
//-----------------------------------------
decipher = function(str)
  crypto = loadLibrary("crypto.so")
  if not crypto then return

  split = str.split(":")
  user = null
  if split.len == 2 then user = split[0]
  res = crypto.decipher(split[-1])
  if res then
    out = res
    if user then out = user + ":" + out
    hr = createHr(out.len)
    print(hr + _white(out) + hr)
  else
    error("Could not decipher")
  end if
end function

nmap = function(ip, hubLans)
  buildPortStr = function(hub, port, lan)
    num = port.port_number
    status = "X"
    if port.is_closed then status = "-"
    lan = port.get_lan_ip
    print("") // Seems to crash less???
    info = hub.port_info(port).split(" ")
    print("") // idk man
    service = info[0]
    version = info[1]
    forwarded = "X"
    forwardedPort = hub.ping_port(port.port_number)
    if not forwardedPort or forwardedPort.is_closed then
      forwarded = "-"
    end if
    return num + " " + forwarded + " " + status + " " + service + " " + version + " " + lan
  end function

  hub = get_router(ip)
  type = "router"
  if not hub then
    hub = get_switch(ip)
    type = "switch"
  end if
  if not hub then return error("Could not connect to " + ip)

  portsStrs = ["0 X X " + type + " " + hub.kernel_version + " " + hub.local_ip]
  
  for port in hub.used_ports
    if not port then continue
    portsStrs.push(buildPortStr(hub, port, port.get_lan_ip))
  end for

  topScan = false
  if not hubLans then
    hubLans = [hub.local_ip]
    topScan = true
  end if

  for localIp in hub.devices_lan_ip
    ports = hub.device_ports(localIp)
    if localIp == hub.local_ip then continue
    if ports and typeof(ports) == "list" then
      for port in ports
        if topScan then portsStrs.push(buildPortStr(hub, port, localIp))
        if (ip == get_router.public_ip or ip == get_router.local_ip) and port.port_number == 8080 and hubLans.indexOf(localIp) == null then
          hubLans.push(localIp)
          nmap(localIp, hubLans)
        end if
      end for
    else
      portsStrs.push("- - - - - " + localIp)
    end if
  end for

  portsStrs = removeDuplicateStrs(portsStrs)

  print(_bold(" "))
  if ip != hub.local_ip then
    print(_blue(_bold("Public IP: " + ip + "  Private IP: " + hub.local_ip)))
    print(_grey(whois(ip)))
  else
    print(_blue(_bold("Router/Switch Private IP: " + hub.local_ip)))
  end if
  if hub.essid_name then
    print(_grey(_bold(hub.essid_name) + " (" + hub.bssid_name + ")"))
  end if
  if hub.firewall_rules.len then
    print(_red("Firewall Detected:"))
    heading = "ACTION PORT SOURCE DEST\n"
    print(_grey(format_columns(heading + hub.firewall_rules.join("\n"))))
  end if

  heading = "PORT FORWARDED OPEN SERVICE VERSION LAN\n"
  print(_white(format_columns(heading + portsStrs.join("\n"))))
end function

ifconfig = function()
  router = get_router
  print("\n" + _white(_bold(router.essid_name)) + _grey(" (" + router.bssid_name + ")"))
  print(_white("Public IP: " + _bold(router.public_ip)))
  print(_white("Private IP: " + _bold(router.local_ip)))
end function

fixObjLan = function(obj)
  router = get_router(obj.ip)
  if typeof(obj.res) == "computer" then
    obj.lan = obj.res.local_ip
  else if typeof(obj.res) == "shell" then
    obj.lan = obj.res.host_computer.local_ip
  else if is_lan_ip(obj.lan) then
    // Shell will always be the router, not the lan
    // Router should also have /lib/kernel_router.so
    rootDir = obj.res
    if typeof(rootDir) == "computer" then
      rootDir = rootDir.File("/")
    else if typeof(rootDir) == "shell" then
      rootDir = rootDir.host_computer.File("/")
    end if

    isRouter = getSpecificFile(rootDir, "/lib/kernel_router.so")
    if isRouter or obj.type == "shell" then
      obj.lan = router.local_ip
    end if
  else
    for portObj in router.used_ports
      if obj.port == portObj.port_number then obj.lan = portObj.get_lan_ip
    end for
  end if
  return obj
end function

manualOverflow = function(ipOrPath)
  if not meta then
    error("Metaxploit required")
    return []
  end if

  metaLib = null

  if is_valid_ip(ipOrPath) then
    port = user_input(_white("Port > ")).to_int
    netSession = meta.net_use(ip, port)
    if not netSession then
      error("Metaxploit could not connect to net session")
      return []
    end if
    metaLib = netSession.dump_lib
  else
    metaLib = meta.load(ipOrPath)
    if not metaLib then
      error("Metaxploit could not load local library")
      return []
    end if
  end if

  mem = user_input(_white("Memory > "))
  val = user_input(_white("Insecure Value > "))
  extra = user_input(_white("Extra argument? > "))

  if extra.len then
    res = metaLib.overflow(mem, val, extra)
  else
    res = metaLib.overflow(mem, val)
  end if

  if not res or res == 1 then return []

  obj = { "res": res, "type": typeof(res), "mem": mem, "val": val, "metaLib": metaLib, "port": port, "ip": ip, "lan": lan, "perms": guessPerms(res) }
  obj = fixObjLan(obj)

  print(_blue("Success"))
  return [obj]
end function

bruteOverflow = function(ip, port, mem, val, extra = null)
  netSession = meta.net_use(ip, port)
  if not netSession then
    error("Metaxploit could not connect to net session")
    return []
  end if
  metaLib = netSession.dump_lib
  print(_white("Overflowing..."))

  while true
    res = metaLib.overflow(mem, val, extra)
    if res then
      results = []
      print(_blue("Success at " + current_date))
      if res != 1 then
        obj = { "res": res, "type": typeof(res), "mem": mem, "val": val, "metaLib": metaLib, "port": port, "ip": ip, "lan": extra, "perms": guessPerms(res) }
        obj = fixObjLan(obj)
        results.push(obj)
      end if
      return results
    end if
  end while
end function

// All args are optional
hack = function(ip = null, port = null, extra = null)
  objects = []
  metaLib = null
  lan = "unknown"
  if port == 0 then lan = get_router(ip).local_ip
  if extra and is_lan_ip(extra) then lan = extra
  if not meta then
    error("Metaxploit required")
    return []
  end if

  if is_valid_ip(ip) then
    // Remote
    netSession = meta.net_use(ip, port)
    if not netSession then
      error("Metaxploit could not connect to net session")
      return []
    end if
    metaLib = netSession.dump_lib
  else
    // Local
    libPath = ip
    ip = get_router.public_ip
    extra = port
    if libPath.indexOf("/") == null then libPath = "/lib/" + libPath
    print(_white("Loading " + _bold(libPath)))
    metaLib = meta.load(libPath)
  end if

  if not metaLib then
    error("Lib not found")
    return []
  end if
  
  print(_white("Targeting " + metaLib.lib_name + " v" + metaLib.version) + "\n")
  vulns = loadVulns(metaLib)
  if vulns then
    print(_white("Using vulns stored in memory or disk"))
  else
    vulns = scanLib(metaLib)
  end if

  moveLogFile

  for vuln in vulns
    // Try all options until one works
    print("\n" + _white("> Overflow [" + vuln.mem + "] (" + vuln.val + ")"))
    print(_red("Requires: " + vuln.reqs.join(", ")))

    res = null
    if extra then
      res = metaLib.overflow(vuln.mem, vuln.val, extra)
    else
      res = metaLib.overflow(vuln.mem, vuln.val)
    end if

    if res then
      if res == 1 then
        print(_blue("^ Firewall disabled or password changed ^"))
        continue
      end if

      obj = { "res": res, "type": typeof(res), "mem": vuln.mem, "val": vuln.val, "metaLib": metaLib, "port": port, "ip": ip, "lan": lan, "perms": guessPerms(res) }        
      objects.push(fixObjLan(obj))
    end if
  end for

  returnLogFile

  return objects
end function

loot = function(ip, routerOnly = true)
  fileNames = ["Bank.txt","Mail.txt","passwd"]

  router = get_router(ip)
  if not meta then
    error("Metaxploit required")
    return []
  else if not router then
    error("Could not connect to router at " + ip)
    return []
  end if

  objects = []
  creds = []

  // Router -> LAN
  for lan in router.devices_lan_ip
    if lan == router.local_ip then continue
    print(_white("Scanning " + _bold(lan) + "\n"))
    objects = removeDuplicateObjs(objects + hack(ip, 0, lan))
  end for

  // Open ports
  if not routerOnly then
    for port in router.used_ports
      // Skip routers and switches, they need in-network
      if port.port_number == 8080 then continue
      // Only scan if did not access machine through router
      skip = false
      for obj in objects
        if obj.lan == port.get_lan_ip then
          skip = true
          break
        end if
      end for
      if skip then
        print(_white("Skipping scan for port " + port.port_number + ", already accessed lan through router"))
        continue
      end if

      print(_white("Scanning port " + _bold(port.port_number)))
      objects = removeDuplicateObjs(objects + hack(ip, port.port_number))
    end for
  end if

  for obj in objects
    rootDir = null
    if obj.type == "file" then
      rootDir = getRootDir(obj.res)
    else if obj.type == "computer" then
      rootDir = obj.res.File("/")
    else if obj.type == "shell" then
      rootDir = obj.res.host_computer.File("/")
    else
      continue
    end if

    allFiles = dirSearch(rootDir)

    for found in allFiles
      file = found.obj
      if fileNames.indexOf(file.name) != null and not file.is_binary and file.has_permission("r") then
        for line in file.get_content.split("\n")
          if line.len and line.indexOf(":") != null then creds.push(line)
        end for
      end if
    end for
  end for

  if creds.len then
    sorted = { "passwds": [], "banks": [], "mails": [] }
    creds = removeDuplicateStrs(creds)
    hr = createHr(getLongestStr(creds).len)
    out = []
    for cred in creds
      out.push(_white(cred))

      if cred.indexOf("@") != null then
        sorted.mails.push(cred)
      else if typeof(cred.split(":")[0].to_int) == "number" then
        sorted.banks.push(cred)
      else
        sorted.passwds.push(cred)
      end if
    end for
    print(hr + out.join("\n") + hr)

    for key in sorted.indexes
      _creds = sorted[key]
      if not _creds.len then continue
      saveDirName = PROGRAM_NAME + "loot"
      saveDir = "/" + active_user
      if active_user != "root" then saveDir = "/home" + saveDir
      filename = key + ".txt"
      savePath = saveDir + "/" + saveDirName + "/" + filename

      comp = HOST_SHELL.host_computer
      if not comp.File(saveDir + "/" + saveDirName) then comp.create_folder(saveDir, saveDirName)
      comp.touch(saveDir + "/" + saveDirName, filename)
      dumpFile = comp.File(savePath)
      if not dumpFile then
        error("Could not load file at " + savePath)
        continue
      end if

      res = dumpFile.set_content(dumpFile.get_content + "\n" + _creds.join("\n"))
      if res == 1 then
        print(_white("Appended " + _creds.len +" accounts to file at " + savePath))
      else
        error(res)
      end if
    end for
  else
    error("No credential files found")
  end if

  return objects
end function

heist = function(num)
  _sessions = {}
  i = 0
  while i < num
    ip = getRandomIp
    print(_white("[" + (i + 1) + "/" + num + "] Targeting " + _bold(ip)))
    objs = loot(ip, false)
    if objs.len then _sessions[ip] = objs
    i = i + 1
  end while
  return _sessions
end function

findMachines = function(numOrPath)
  _sessions = {}
  types = {}
  types["shop"] = { "path": "/Public/htdocs/downloads/nmap", "found": [] }
  types["hackshop"] = { "path": "/Public/htdocs/downloads/AdminMonitor.exe", "found": [] }
  types["bank"] = { "path": "/Public/htdocs/website.html", "content": "RegisterBank", "found": [] }
  types["mail"] = { "path": "/Public/htdocs/website.html", "content": "RegisterMail", "found": [] }
  types["rental"] = { "found": [] }

  ips = []
  if typeof(numOrPath) == "number" then
    // Random IPs
    for i in range(1, numOrPath)
      ips.push(getRandomIp)
    end for
  else
    // IP list file
    file = HOST_SHELL.host_computer.File(numOrPath)
    if not file or not file.has_permission("r") then
      error("Could not load file")
      return {}
    end if
    for line in file.get_content.split("\n")
      if is_valid_ip(resolveIp(line.trim)) then ips.push(resolveIp(line.trim))
    end for
  end if

  i = 0
  for ip in ips
    print(_white("[" + (i + 1) + "/" + ips.len + "] Targeting " + _bold(ip)))

    // If only port 22 open, most likely a rental server, continue to next IP
    openPorts = []
    router = get_router(ip)
    if not router then continue
    for port in router.used_ports
      if port.get_lan_ip != router.local_ip then openPorts.push(port.port_number)
    end for
    if openPorts.len == 1 and openPorts[0] == 22 then
      types.rental.found.push(ip)
      continue
    end if

    objs = hack(ip, 80)
    _sessions[ip] = objs

    for obj in objs
      // Get root dir file
      rootDir = null
      if obj.type == "file" then
        rootDir = getRootDir(obj.res)
      else if obj.type == "computer" then
        rootDir = obj.res.File("/")
      else if obj.type == "shell" then
        rootDir = obj.res.host_computer.File("/")
      else
        // Try all objs until one actually exists
        continue
      end if

      // Search for specific files
      // If a type matches, break and continue to next ip
      foundMachine = false
      for type in types.indexes
        if type == "rental" then continue // Skip rental check, already done
        if foundMachine or types[type].found.indexOf(ip) != null then break
        file = getSpecificFile(rootDir, types[type].path)
        if not file then continue

        if types[type].hasIndex("content") and not file.is_binary then
          // Check file contents
          if file.has_permission("r") and typeof(file.get_content) == "string" and file.get_content.indexOf(types[type].get_content) != null then
            types[type].found.push(ip)
            foundMachine = true
          end if
        else
          // Just check file existence
          types[type].found.push(ip)
          foundMachine = true
        end if
      end for

      // All the checked files should be readable by guest,
      // so should be fine to continue on to next IP
      break
    end for

    i = i + 1
  end for

  success = false
  for type in types.indexes
    if types[type].found.len then
      success = true
      print(_white("Found " + types[type].found.len + " " + type + "s"))
      found = types[type].found
      if not found.len then continue
      saveDirName = PROGRAM_NAME + "loot"
      saveDir = "/" + active_user
      if active_user != "root" then saveDir = "/home" + saveDir
      filename = type + "IPs.txt"
      savePath = saveDir + "/" + saveDirName + "/" + filename

      comp = HOST_SHELL.host_computer
      if not comp.File(saveDir + "/" + saveDirName) then comp.create_folder(saveDir, saveDirName)
      comp.touch(saveDir + "/" + saveDirName, filename)
      dumpFile = comp.File(savePath)
      if not dumpFile then
        error("Could not load file at " + savePath)
        continue
      end if

      res = dumpFile.set_content(removeDuplicateStrs(dumpFile.get_content.split("\n") + found).join("\n"))
      if res == 1 then
        print(_white("Appended " + found.len +" IPs to file at " + savePath))
      else
        error(res)
      end if
    end if
  end for

  if not success then print(_red("No interesting machines found"))
  return _sessions
end function

spy = function(comp, seconds)
  if typeof(seconds) != "number" then seconds = 1000000

  printChanges = function(last, curr)
    getString = function(strOrFile)
      if typeof(strOrFile) == "string" then return "PROC: " + strOrFile
      return "FILE: " + strOrFile.obj.path
    end function

    for c in curr
      match = false
      for l in last
        cStr = getString(c)
        lStr = getString(l)
        if cStr == lStr then
          match = true
          break
        end if
      end for
      if not match then print(_blue("[+] " + cStr))
    end for
    
    for l in last
      match = false
      for c in curr
        cStr = getString(c)
        lStr = getString(l)
        if cStr == lStr then
          match = true
          break
        end if
      end for
      if not match then print(_red("[-] " + lStr))
    end for
  end function

  print(_white("Spying for " + seconds + " seconds..."))
  lastProcs = comp.show_procs.split("\n")
  lastFiles = dirSearch(comp.File("/"))
  start = time

  while time - start < seconds
    procs = comp.show_procs.split("\n")
    files = dirSearch(comp.File("/"))
    printChanges(lastProcs, procs)
    printChanges(lastFiles, files)
    lastProcs = procs
    lastFiles = files
    wait(0.5)
  end while
end function

appendCommandHistory = function(section, command)
  HISTORY.push([current_date, section, command].join(" :: "))
end function

parseReuseCommand = function(command)
  if command.indexOf("!") != null then
    n = 0
    for char in command
      if char == "!" then n = n + 1
    end for
    if n <= globals.HISTORY.len then
      command = globals.HISTORY[n * -1].split(" :: ")[-1]
      print(_white("Reusing command: " + _bold(_grey(command))))
    end if
  end if
  return command
end function

getUserInput = function(section, ip, lan = null, perms = null)
  command = parseReuseCommand(user_input(userInputStr(section, ip, lan, perms)))
  appendCommandHistory(section, command)
  return command
end function

rshell = function(args)
  shells = meta.rshell_server
  if typeof(shells) == "string" then return error(shells.split(":")[-1].trim)
  if typeof(args.to_int) == "number" and shells.hasIndex(args.to_int - 1) then
    shell = shells[args.to_int - 1]
    comp = shell.host_computer
    use({ "type": "shell", "res": shell, "ip": comp.public_ip, "lan": comp.local_ip, "perms": guessPerms(comp) })
  else if shells.len then
    strs = ["ID IP LAN"]
    i = 1
    while i <= shells.len
      strs.push(i + " " + shells[i - 1].host_computer.public_ip + " " + shells[i - 1].host_computer.local_ip)
      i = i + 1
    end while
    print("\n" + _white("Available shells:"))
    print(_white(format_columns(strs.join("\n"))))
  else
    error("No shells available")
  end if
end function

executeCode = function(code)
  // Allow multi-line if no code supplied in args
  if code == "" then
    line = ""
    while 1
      line = user_input(_white(_bold("> ")))
      if line == "" then break
      code = code + "\n" + line
    end while
  end if

  comp = HOST_SHELL.host_computer

  // Create temp src file
  comp.touch("/home/guest", ".stuxtmp.src")
  tmp = comp.File("/home/guest/.stuxtmp.src")
  if not tmp then return error("Could not create tmp file")

  // Set src content, build, clear src content
  tmp.set_content(code)
  err = HOST_SHELL.build(tmp.path, "/home/guest")
  tmp.set_content("")
  if err.len then return error("Build error: " + err)

  // Run
  HOST_SHELL.launch("/home/guest/.stuxtmp")

  // Clear both files
  tmp.set_content("0")
  HOST_SHELL.build(tmp.path, "/home/guest")
  tmp.set_content("")
end function

printTargetInfo = function(ip, objs)
  if ip then nmap(ip)
  if objs and objs.len then printObjects(objs)
end function

// Loops and handlers
//-----------------------------------------
runMain = function(command)
  commands = UNIVERSAL_COMMANDS + MAIN_COMMANDS
  if not command then command = ""

  while command != "exit"
    comm = command.split(" ")[0].lower
    args = ""
    if command.split(" ").len > 1 then args = command.split(" ")[1:].join(" ")

    if comm == "help" then
      printHelpCommands(commands)
    else if handleUniversalCommands(comm, args) then
    else if comm == "local" then
      runLocal
    else if comm == "random" or comm == "rand" then
      runRemote(getRandomIp)
    else if comm == "router" then
      runRemote(get_router.public_ip)
    else if comm == "sessions" or comm == "sess" then
      if args == "clear" then
        print(_white(SESSIONS.len + " sessions cleared"))
        SESSIONS = {}
        LAST_SESSION = null
      else
        lines = ["ID TARGET OBJECTS"]
        i = 0
        for kv in SESSIONS
          i = i + 1
          lines.push("[" + i + "] " + kv.key + " " + kv.value.len)
        end for
        hr = createHr(getLongestStr(lines).len)
        print(hr + _white(format_columns(lines.join("\n"))) + hr)
      end if
    else if comm == "resume" then
      ip = null
      if args.len then
        ix = SESSIONS.len - 1
        if args.len then ix = args.to_int - 1
        if SESSIONS.indexes.hasIndex(ix) then
          ip = SESSIONS.indexes[ix]
        else
          error("Invalid session ID")
        end if
      else if LAST_SESSION then
        ip = LAST_SESSION
      else if SESSIONS.len then
        ip = SESSIONS.indexes[SESSIONS.len - 1]
      else
        error("No sessions available")
      end if

      if ip then
        objs = SESSIONS[ip]
        print(_white("Resuming session " + _bold(ip)))
        if ip == "local" then
          runLocal(objs)
        else
          runRemote(ip, objs)
        end if
      end if
    else if comm == "heist" and typeof(args.to_int) == "number" then
      if meta then
        sessions = heist(args.to_int)
        for key in sessions.indexes
          SESSIONS[key] = sessions[key]
        end for
      else
        error("Metaxploit required")
      end if
    else if comm == "find" and args.len then
      if meta then
        numOrPath = args
        if typeof(numOrPath.to_int) == "number" then numOrPath = numOrPath.to_int
        sessions = findMachines(numOrPath)
        for key in sessions.indexes
          SESSIONS[key] = sessions[key]
        end for
      else
        error("Metaxploit required")
      end if
    else if comm == "banner" then
      printHeader
    else if comm == "ssh" then
      split = args.split(" ")
      if split.len == 3 then
        remoteShell = HOST_SHELL.connect_service(split[2], 22, split[0], split[1])
        if remoteShell then use({ "type": "shell", "res": remoteShell, "ip": split[2], "lan": remoteShell.host_computer.local_ip, "perms": split[0] })
      end if
    else if comm == "rshell" then
      rshell(args)
    else if command and resolveIp(command) then
      runRemote(command)
    end if

    command = getUserInput("Main", null, null, guessPerms(HOST_SHELL))
  end while
end function

runRemote = function(target, objs)
  commands = UNIVERSAL_COMMANDS + REMOTE_COMMANDS
  ip = resolveIp(target)
  if not ip then return error("Invalid target: " + target)
  if not get_router(ip) then return error("Could not connect to router at " + ip)
  command = ""
  objects = []
  if objs then objects = objs

  printTargetInfo(ip, objects)

  while command != "exit" and command != "back"
    comm = command.split(" ")[0].lower
    args = ""
    if command.split(" ").len > 1 then args = command.split(" ")[1:].join(" ")

    if comm == "help" then
      printHelpCommands(commands)
    else if handleUniversalCommands(comm, args) then
    else if comm == "nmap" then
      nmap(ip)
    else if comm == "whois" then
      print("\n" + _white(whois(ip)) + "\n")
    else if comm == "hack" and args.len then
      opts = args.split(" ")
      argPort = opts[0].to_int
      argExtra = null
      if opts.len > 1 then argExtra = opts[1]
      objects = removeDuplicateObjs(objects + hack(ip, argPort, argExtra))
      if meta then printObjects(objects)
    else if comm == "objects" or comm == "obj" then
      printObjects(objects)
    else if comm == "use" and args.len and typeof(args.to_int) == "number" and objects.hasIndex(args.to_int - 1) then
      use(objects[args.to_int - 1])
    else if comm == "loot" then
      routerOnly = user_input(_white("Also hack open ports? y/n > ")).lower != "y"
      objects = removeDuplicateObjs(objects + loot(ip, routerOnly))
    else if comm == "info" then
      printTargetInfo(ip, objects)
    else if comm == "overflow" then
      objects = removeDuplicateObjs(objects + manualOverflow(ip))
    else if comm == "brute" and args.split(" ").len > 2 then
      split = args.split(" ")
      extra = null
      if split.len == 4 then extra = split[3]
      objects = removeDuplicateObjs(objects + bruteOverflow(ip, split[0], split[1], split[2], extra))
    end if

    command = getUserInput("Remote", ip)
  end while

  SESSIONS[target] = objects
  globals.LAST_SESSION = target
end function

runLocal = function(objs)
  commands = UNIVERSAL_COMMANDS + LOCAL_COMMANDS + FILE_COMMANDS + COMP_COMMANDS + SHELL_COMMANDS
  command = ""
  objects = []
  if objs then objects = objs

  printTargetInfo(null, objects)

  while command != "exit" and command != "back"
    comm = command.split(" ")[0].lower
    args = ""
    if command.split(" ").len > 1 then args = command.split(" ")[1:].join(" ")

    if comm == "help" then
      printHelpCommands(commands)
    else if handleUniversalCommands(comm, args) then
    else if handleFileCommands(HOST_SHELL.host_computer.File("/"), comm, args) then
    else if handleComputerCommands(HOST_SHELL.host_computer, comm, args) then
    else if handleShellCommands(HOST_SHELL, comm, args) then
    else if comm == "hack" and args.len then
      opts = args.split(" ")
      arg1 = opts[0]
      arg2 = null
      if opts.len > 1 then arg2 = opts[1]
      objects = removeDuplicateObjs(objects + hack(arg1, arg2))
      printObjects(objects, true)
    else if comm == "objects" or comm == "obj" then
      printObjects(objects, true)
    else if comm == "use" and objects.hasIndex(args.to_int - 1) then
      use(objects[args.to_int - 1])
    else if comm == "sudo" and args.split(" ").len == 2 then
      userPass = args.split(" ")
      newShell = get_shell(userPass[0], userPass[1])
      if newShell then
        print(_white("Logged in as " + userPass[0]))
        HOST_SHELL = newShell
      else
        error("Incorrect user or password")
      end if
    else if comm == "exec" then
      executeCode(args)
    else if comm == "info" then
      printTargetInfo(null, objects)
    else if comm == "overflow" then
      objects = removeDuplicateObjs(objects + manualOverflow(args))
    else if comm == "sniffer" or comm == "snif" then
      sniffer()
    end if

    command = getUserInput("Local", null, null, guessPerms(HOST_SHELL))
  end while

  SESSIONS["local"] = objects
  globals.LAST_SESSION = "local"
end function

use = function(vuln)
  if vuln.type == "file" then
    useFile(getRootDir(vuln.res), vuln)
  else if vuln.type == "computer" then
    useComputer(vuln.res, vuln)
  else if vuln.type == "shell" then
    useShell(vuln.res, vuln)
  end if
end function

useFile = function(file, vuln)
  commands = UNIVERSAL_COMMANDS + FILE_COMMANDS
  command = ""

  while command != "exit" and command != "back"
    comm = command.split(" ")[0].lower
    args = ""
    if command.split(" ").len > 1 then args = command.split(" ")[1:].join(" ")

    if comm == "help" then
      printHelpCommands(commands)
    else if handleUniversalCommands(comm, args) then
    else if handleFileCommands(file, comm, args) then
    end if

    command = getUserInput("File", vuln.ip, vuln.lan, vuln.perms)
  end while
end function

useComputer = function(comp, vuln)
  commands = UNIVERSAL_COMMANDS + FILE_COMMANDS + COMP_COMMANDS
  command = ""
  file = comp.File("/")

  while command != "exit" and command != "back"
    comm = command.split(" ")[0].lower
    args = ""
    if command.split(" ").len > 1 then args = command.split(" ")[1:].join(" ")

    if comm == "help" then
      printHelpCommands(commands)
    else if handleUniversalCommands(comm, args) then
    else if handleFileCommands(file, comm, args) then
    else if handleComputerCommands(comp, comm, args) then
    end if

    command = getUserInput("Computer", vuln.ip, vuln.lan, vuln.perms)
  end while
end function

useShell = function(shell, vuln)
  //TODO: Only add REMOTE_SHELL_COMMANDS if actually remote
  commands = UNIVERSAL_COMMANDS + FILE_COMMANDS + COMP_COMMANDS + SHELL_COMMANDS + REMOTE_SHELL_COMMANDS
  command = ""
  comp = shell.host_computer
  file = comp.File("/")

  while command != "exit" and command != "back"
    comm = command.split(" ")[0].lower
    args = ""
    if command.split(" ").len > 1 then args = command.split(" ")[1:].join(" ")

    if comm == "help" then
      printHelpCommands(commands)
    else if handleUniversalCommands(comm, args) then
    else if handleFileCommands(file, comm, args) then
    else if handleComputerCommands(comp, comm, args) then
    else if handleShellCommands(shell, comm, args) then
    else if handleRemoteShellCommands(shell, comm, args) then
    end if

    command = getUserInput("Shell", vuln.ip, vuln.lan, vuln.perms)
  end while
end function

handleUniversalCommands = function(comm, args = "")
  handled = true
  if comm == "clear" or comm == "cls" then
    clear_screen
  else if comm == "md5" then
    res = md5(args)
    hr = createHr(res.len)
    print(hr + _white(res) + hr)
  else if comm == "decipher" or comm == "dec" then
    decipher(args)
  else if comm == "history" or comm == "hist" then
    if args == "clear" then
      globals.HISTORY = []
      print(_white("History cleared"))
    else
      hr = createHr(getLongestStr(HISTORY).len)
      out = []
      for hist in HISTORY
        out.push(_white(hist))
      end for
      print(hr + out.join("\n") + hr)
    end if
  else if comm == "ifconfig" or comm == "if" then
    ifconfig
  else
    handled = false
  end if
  return handled
end function

handleFileCommands = function(file, comm, args = "")
  handled = true
  if comm == "cat" and args.len then
    cat(file, args)
  else if comm == "find" then
    find(file, args)
  else if comm == "ls" and args.len then
    ls(file, args)
  else if comm == "delete" and args.len then
    deleteFile(file, args)
  else if comm == "edit" and args.len then
    editFile(file, args)
  else if comm == "copy" and args.len then
    copyFile(file, args)
  else if comm == "dump" then
    dump(file, true)
  else if comm == "nuke" then
    nukeMachine(file)
  else if comm == "chmod" then
    chmod(file, args)
  else if comm == "chgrp" then
    chgrp(file, args)
  else if comm == "rename" then
    renameFile(file, args)
  else if comm == "mv" then
    moveFile(file, args)
  else if comm == "perm" then
    findPermFiles(file, args)
  else if comm == "unique" or comm == "uniq" then
    showUniqueFiles(file)
  else
    handled = false
  end if
  return handled
end function

handleComputerCommands = function(comp, comm, args = "")
  handled = true
  if comm == "chpass" and args.len then
    changePassword(comp, args)
  else if comm == "ps" then
    ps(comp)
  else if comm == "kill" then
    kill(comp, args)
  else if comm == "touch" then
    touch(comp, args)
  else if comm == "mkdir" then
    mkdir(comp, args)
  else if comm == "userdel" then
    deleteUser(comp, args)
  else if comm == "useradd" then
    addUser(comp, args)
  else if comm == "groups" then
    printGroups(comp, args)
  else if comm == "dos" then
    dos(comp, args.to_int)
  else if comm == "hide" then
    hideSystem(comp)
  else if comm == "unhide" then
    unhideSystem(comp)
  else if comm == "zip" or comm == "zipbomb" then
    zipBomb(comp)
  else if comm == "spy" then
    spy(comp, args.to_int)
  else if comm == "backdoor" then
    addBackdoorUser(comp)
  else
    handled = false
  end if
  return handled
end function

handleShellCommands = function(shell, comm, args = "")
  handled = true
  if comm == "shell" and user_input(_red("Hit enter to confirm")) == "" then
    shell.start_terminal
  else if comm == "run" and args.len then
    run(shell, args)
  else
    handled = false
  end if
  return handled
end function

handleRemoteShellCommands = function(shell, comm, args = "")
  handled = true
  if comm == "upload" then
    scp(HOST_SHELL, shell, args)
  else if comm == "download" and args.len then
    scp(shell, HOST_SHELL, args)
  else if comm == "pivot" then
    pivot(shell)
  else if comm == "nuke" then
    nukeMachine(shell.host_computer.File("/"))
  else
    handled = false
  end if
  return handled
end function

// File commands
//-----------------------------------------
cat = function(rootDir, args)
  foundFile = getSpecificFile(rootDir, args)

  if foundFile then
    if foundFile.permissions[0] == "d" then
      error("File is a directory")
    else if foundFile.is_binary then
      error("File is binary")
    else if not foundFile.has_permission("r") then
      error("Permission denied")
    else
      hr = createHr(max(getLongestStr(foundFile.get_content.split("\n")).len, 8))
      print(hr + _white(foundFile.get_content) + hr)
    end if
  else
    error("File not found")
  end if
end function

find = function(rootDir, args = "all")
  if args == "" then args = "all"
  results = dirSearch(rootDir, args)

  if results.len then
    strings = []
    for result in results
      strings.push(result.desc)
    end for

    heading = " \nPERMS +RWX PATH OWNER GROUP SIZE TYPE\n"
    print(_white(format_columns(heading + strings.join("\n"))))
  else
    error("No files found")
  end if
end function

ls = function(rootDir, args)
  foundFiles = dirSearch(rootDir)
  filteredFiles = []

  for found in foundFiles
    if found.obj.path.indexOf(args) == 0 then filteredFiles.push(found.desc)
  end for

  if filteredFiles.len then
    heading = " \nPERMS +RWX PATH OWNER GROUP SIZE TYPE\n"
    print(_white(format_columns(heading + filteredFiles.join("\n"))))
  else
    error("File not found")
  end if
end function

findPermFiles = function(rootDir, perm)
  if ["w","r","x"].indexOf(perm) == null then return error("Usage: " + _bold("perm [w|r|x]"))
  allFiles = dirSearch(rootDir)

  found = []
  for result in allFiles
    if result.obj.has_permission(perm) then found.push(result.desc)
  end for

  if found.len then
    heading = " \nPERMS +RWX PATH OWNER GROUP SIZE TYPE\n"
    print(_white(format_columns(heading + found.join("\n"))))
  else
    error("No files found")
  end if
end function

deleteFile = function(rootDir, path)
  foundFile = getSpecificFile(rootDir, path)

  if foundFile then
    err = foundFile.delete
    if not err.len then
      print(_white("Deleted " + _bold(path)))
      return 1
    else
      error(err)
    end if
  else
    error("File not found")
  end if
  return 0
end function

editFile = function(rootDir, path)
  foundFile = getSpecificFile(rootDir, path)

  if foundFile then
    if foundFile.has_permission("w") then
      choice = user_input("[1] Append\n[2] Overwrite\n>")
      if choice == "1" then
        newContent = user_input(_white("Append > "))
        res = foundFile.set_content(foundFile.get_content + "\n" + newContent)
        if res == 1 then
          print(_white("Appended file"))
        else
          error(res)
        end if
      else if choice == "2" then
        newContent = user_input(_white("Overwrite > "))
        res = foundFile.set_content(newContent)
        if res == 1 then
          print(_white("Overwrote file"))
        else
          error(res)
        end if
      end if
    else
      error("No write permissions")
    end if
  else
    error("File not found")
  end if
end function

copyFile = function(rootDir, args)
  split = args.split(" ")
  if not split.len == 2 then return error("Usage: " + _bold("copy [remote file] [host file]"))
  remotePath = split[0]
  hostPath = split[1]

  foundFile = getSpecificFile(rootDir, remotePath)

  if foundFile then
    if foundFile.has_permission("r") then
      comp = HOST_SHELL.host_computer

      comp.touch(hostPath.split("/")[:-1].join("/"), hostPath.split("/")[-1])
      hostFile = comp.File(hostPath)
      if not hostFile then return error("Can't create file at " + hostPath)

      content = foundFile.get_content
      if hostFile.get_content then content = hostFile.get_content + "\n" + content
      res = hostFile.set_content(content)
      if res == 1 then
        print(_white("File copied to host machine"))
      else
        error(res)
      end if
    else
      error("No read permissions")
    end if
  else
    error("File not found")
  end if
end function

moveFile = function(rootDir, args)
  split = args.split(" ")
  if split.len != 2 then return error("Usage: " + _bold("mv [file] [new dir]"))
  filePath = split[0]
  newDir = split[1]
  foundFile = getSpecificFile(rootDir, filePath)

  if foundFile then
    err = foundFile.move(newDir, foundFile.name)
    if err == 1 then
      print(_white("Moved " + _bold(filePath) + " to " + _bold(newDir)))
    else
      error(err)
    end if
  else
    error("File not found")
  end if
end function

dump = function(rootDir, saveToFile = false)
  queries = ["Bank.txt","Mail.txt","passwd"]
  creds = []
  for q in queries
    foundFiles = dirSearch(rootDir, q)

    for found in foundFiles
      file = found.obj
      if file.name == q and not file.is_binary and file.has_permission("r") then
        for line in file.get_content.split("\n")
          if line.len and line.indexOf(":") != null then creds.push(line)
        end for
      end if
    end for
  end for

  if not saveToFile then return creds

  if creds.len then
    hr = createHr(getLongestStr(creds).len)
    print(hr + _white(creds.join("\n")) + hr)
    saveDir = "/" + active_user + "/" + PROGRAM_NAME + "loot/"
    filename = "dump.txt"
    if active_user != "root" then saveDir = "/home" + saveDir
    savePath = saveDir + filename

    comp = HOST_SHELL.host_computer
    comp.touch(saveDir, filename)
    dumpFile = comp.File(savePath)
    if not file then return error("Could not load file at " + _bold(savePath))

    res = dumpFile.set_content(dumpFile.get_content + hr + creds.join("\n"))
    if res == 1 then
      print(_white("Appended to file at " + _bold(savePath)))
    else
      error(res)
    end if
  else
    error("No credential files found")
  end if
end function

chmod = function(rootDir, args)
  split = args.split(" ")
  if split.len != 2 then return error("Usage: " + _bold("chmod [perms] [file]"))
  foundFile = getSpecificFile(rootDir, split[1])

  if foundFile then
    res = foundFile.chmod(split[0], true)
    if res.len then
      error(res)
    else
      print(_white("Permissions modified"))
    end if
  else
    error("File not found")
  end if
end function

chgrp = function(rootDir, args)
  split = args.split(" ")
  if split.len != 2 then return error("Usage: " + _bold("chgrp [file] [group]"))
  foundFile = getSpecificFile(rootDir, split[0])

  if foundFile then
    res = foundFile.set_group(split[1])
    if res.len then
      error(res)
    else
      print(_white("Group changed"))
    end if
  else
    error("File not found")
  end if
end function

renameFile = function(rootDir, args)
  split = args.split(" ")
  if split.len != 2 then return error("Usage: " + _bold("rename [file] [new name]"))
  foundFile = getSpecificFile(rootDir, split[0])

  if foundFile then
    err = foundFile.rename(split[1])
    if err.len then
      error(err)
    else
      print(_white("Renamed file"))
    end if
  else
    error("File not found")
  end if
end function

showUniqueFiles = function(rootDir)
  // These are all the files that *may* be on a computer by default
  defaults = []
  defaults.push("/etc")
  defaults.push("/etc/passwd")
  defaults.push("/etc/xorg.conf")
  defaults.push("/etc/fstab")
  defaults.push("/lib")
  defaults.push("/lib/kernel_module.so")
  defaults.push("/lib/kernel_router.so")
  defaults.push("/lib/init.so")
  defaults.push("/lib/net.so")
  defaults.push("/lib/crypto.so")
  defaults.push("/lib/libhttp.so")
  defaults.push("/lib/libftp.so")
  defaults.push("/lib/libssh.so")
  defaults.push("/lib/libsql.so")
  defaults.push("/lib/libsmtp.so")
  defaults.push("/sys")
  defaults.push("/sys/xorg.sys")
  defaults.push("/sys/config.sys")
  defaults.push("/sys/network.cfg")
  defaults.push("/root")
  defaults.push("/root/Desktop")
  defaults.push("/root/Downloads")
  defaults.push("/root/Config")
  defaults.push("/root/Config/Mail.txt")
  defaults.push("/root/Config/Bank.txt")
  defaults.push("/root/StudentsViewer.exe")
  defaults.push("/root/PoliceRecord.exe")
  defaults.push("/root/trafficNetwork")
  defaults.push("/root/.Trash")
  defaults.push("/home")
  defaults.push("/var")
  defaults.push("/var/system.log")
  defaults.push("/bin")
  defaults.push("/bin/aircrack")
  defaults.push("/bin/aireplay")
  defaults.push("/bin/airmon")
  defaults.push("/bin/build")
  defaults.push("/bin/cat")
  defaults.push("/bin/cd")
  defaults.push("/bin/chgrp")
  defaults.push("/bin/chmod")
  defaults.push("/bin/chown")
  defaults.push("/bin/cp")
  defaults.push("/bin/ftp")
  defaults.push("/bin/groupadd")
  defaults.push("/bin/groupdel")
  defaults.push("/bin/groups")
  defaults.push("/bin/ifconfig")
  defaults.push("/bin/iwconfig")
  defaults.push("/bin/iwlist")
  defaults.push("/bin/kill")
  defaults.push("/bin/ls")
  defaults.push("/bin/mkdir")
  defaults.push("/bin/mv")
  defaults.push("/bin/nslookup")
  defaults.push("/bin/passwd")
  defaults.push("/bin/ping")
  defaults.push("/bin/ps")
  defaults.push("/bin/pwd")
  defaults.push("/bin/reboot")
  defaults.push("/bin/rm")
  defaults.push("/bin/rmdir")
  defaults.push("/bin/ssh")
  defaults.push("/bin/sudo")
  defaults.push("/bin/touch")
  defaults.push("/bin/useradd")
  defaults.push("/bin/userdel")
  defaults.push("/bin/whois")
  defaults.push("/bin/EmployeesViewer.exe")
  defaults.push("/bin/StudentsViewer.exe")
  defaults.push("/usr")
  defaults.push("/usr/bin")
  defaults.push("/usr/bin/FileExplorer.exe")
  defaults.push("/usr/bin/Terminal.exe")
  defaults.push("/usr/bin/Mail.exe")
  defaults.push("/usr/bin/Browser.exe")
  defaults.push("/usr/bin/Notepad.exe")
  defaults.push("/usr/bin/Settings.exe")
  defaults.push("/usr/bin/LogViewer.exe")
  defaults.push("/usr/bin/CodeEditor.exe")
  defaults.push("/usr/bin/Map.exe")
  defaults.push("/usr/bin/Manual.exe")
  defaults.push("/usr/bin/ScanLan.exe")
  defaults.push("/boot")
  defaults.push("/boot/System.map")
  defaults.push("/boot/initrd.img")
  defaults.push("/boot/kernel.img")
  defaults.push("/server")
  defaults.push("/server/httpd")
  defaults.push("/server/ftpd")
  defaults.push("/server/sshd")
  defaults.push("/server/accountsd")
  defaults.push("/server/studentsd")
  defaults.push("/server/employeesd")
  defaults.push("/server/encode.src")
  defaults.push("/server/decode.bin")
  defaults.push("/server/conf")
  defaults.push("/server/conf/students.db")
  defaults.push("/server/conf/employees.db")
  defaults.push("/server/conf/account.db")
  defaults.push("/server/conf/httpd.conf")
  defaults.push("/server/conf/ftpd.conf")
  defaults.push("/server/conf/sshd.conf")
  defaults.push("/server/conf/Transactions")
  defaults.push("/Public")
  defaults.push("/Public/htdocs")
  defaults.push("/Public/htdocs/website.html")
  defaults.push("/Public/htdocs/downloads")
  defaults.push("/Public/Downloads")

  homes = []
  homes.push("StudentsViewer.exe")
  homes.push("Desktop")
  homes.push("Desktop/File Explorer")
  homes.push("Desktop/Terminal")
  homes.push("Desktop/Map")
  homes.push("Desktop/Mail")
  homes.push("Desktop/Browser")
  homes.push("Desktop/Notepad")
  homes.push("Desktop/Manual")
  homes.push("Desktop/CodeEditor")
  homes.push("Downloads")
  homes.push("Config")
  homes.push("Config/Mail.txt")
  homes.push("Config/Bank.txt")
  homes.push("Config/Browser.txt")
  homes.push(".Trash")
  homes.push("StudentsViewer.exe")
  homes.push("PoliceRecord.exe")
  homes.push("trafficNetwork")

  systemFiles = dirSearch(rootDir)
  systemPaths = []
  found = false

  for file in systemFiles
    if defaults.indexOf(file.obj.path) == null then
      // Check if home
      path = file.obj.path
      if path.indexOf("/home/") == 0 then
        if path.split("/").len <= 3 then continue // /home/<user>
        homePath = path.split("/")[3:].join("/")
        if homes.indexOf(homePath) != null then continue // Known home file
      end if
      found = true
      print("[+] " + path)
    end if
  end for
  if not found then print(_white("No unique files found"))
end function

// Computer commands
//-----------------------------------------
changePassword = function(comp, args)
  split = args.split(" ")
  if split.len == 2 then
    user = split[0]
    pass = split[1]
    if comp.change_password(user, pass) then
      print(_white("Changed " + user + " password to " + pass))
    else
      error("Could not change password for " + user)
    end if
  else
    return error("Usage: " + _bold("chpass [user] [new pass]"))
  end if
end function

ps = function(comp)
  print("\n" + _white(format_columns(comp.show_procs)) + "\n")
end function

kill = function(comp, pid)
  if not pid.len then return error("Usage: <b>kill [pid]</b>")
  res = comp.close_program(pid)
  if res == 1 then
    print(_white("Killed " + _bold(pid)))
  else
    error("Could not kill process")
  end if
end function

touch = function(comp, args)
  split = args.split(" ")
  if not split.len == 2 then return error("Usage: <b>touch [path] [filename]</b>")
  res = comp.touch(split[0], split[1])
  if res == 1 then
    print(_white("Created file"))
  else
    error(res)
  end if
end function

mkdir = function(comp, dirPath)
  split = dirPath.split("/")
  path = split[:-1].join("/")
  dir = split[-1]

  res = comp.create_folder(path, dir)
  if res then
    print(_white("Created " + dirPath))
  else
    error("Could not create " + dirPath)
  end if
end function

deleteUser = function(comp, user)
  if not user then return error("Usage: " + _bold("userdel [user]"))
  delHome = user_input(_white("Delete home folder? y/n > ")).lower == "y"
  res = comp.delete_user(user, delHome)
  if res == 1 then
    print(_white("User " + _bold(user) + " deleted"))
  else if typeof(res) == "string" then
    error(res)
  else
    error("Could not delete user")
  end if
end function

addUser = function(comp, args)
  split = args.split(" ")
  if split.len != 2 then return error("Usage: " + _bold("useradd [user] [pass]"))
  res = comp.create_user(split[0], split[1])
  if res == 1 then
    print(_white("Created user " + _bold(split[0])))
    return 1
  else if typeof(res) == "string" then
    error(res)
  else
    error("Could not create user")
  end if
  return 0
end function

printGroups = function(comp, user)
  groups = comp.groups(user).split("\n")
  if groups.len > 1 then groups = groups[:-1]
  groupStr = groups.join(", ")
  hr = createHr(groupStr.len)
  print(hr + _white(groupStr) + hr)
end function

addBackdoorUser = function(comp)
  user = user_input(_white("User name > "))
  addUserRes = comp.create_user(user, "stux")
  if addUserRes == 1 then
    print(_white("Created new user " + _bold(user + ":stux")))

    original = { "owner": "guest", "group": "guest" }
    if comp.File("/home/guest") then
      original.owner = comp.File("/home/guest").owner
      original.group = comp.File("/home/guest").group
    end if
    if comp.File("/home/" + user).move("/home", "guest") == 1 then
      print(_white("Hid new user home directory"))
      comp.File("/home/guest").set_owner(original.owner, 1)
      comp.File("/home/guest").set_group(original.group, 1)
    else
      error("Could not hide new user home directory")
    end if

    if comp.create_group(user, "root") == 1 then
      print(_white("Added user to root group"))
      sudo = comp.File("/bin/sudo")
      if sudo and sudo.chmod("o+x") == "" then print(_white("Added o+x perms for /bin/sudo"))
    else
      error("Could not add user to root group")
    end if

    // /etc/passwd gets created and updated when user is added
    // Get root pass, and remove new user
    passwd = comp.File("/etc/passwd")
    if passwd then
      lines = []
      for line in passwd.get_content.split("\n")
        if line.indexOf("root") == 0 then print(_white("Found root hash:\n" + _grey(line)))
        if line.indexOf(user) != 0 then lines.push(line)
      end for
      passwd.set_content(lines.join("\n"))
      print(_white("Removed new user from /etc/passwd"))
    end if
    print(_white("Backdoor complete"))
  else if typeof(addUserRes) == "string" and addUserRes.indexOf("already exists") != null then
    print(_white("Backdoor user already exists"))
    if comp.groups(user).indexOf("root") != null then print(_white("User already in root group"))
  else
    error("Backdoor failed, could not create hidden user")
  end if
end function

// Shell commands
//-----------------------------------------
run = function(shell, args)
  split = args.split(" ")
  _args = ""
  if split.len > 1 then _args = split[1:].join(" ")
  res = shell.launch(split[0], _args)
  if res == null then
    print(_white("Ran " + _bold(args)))
  else
    error("Could not run " + args)
  end if
end function

scp = function(host, remote, args)
  split = args.split(" ")
  if split.len != 2 then return error("Usage: " + _bold("scp [from/path] [to/dir]"))

  // Make usable by guest
  file = host.host_computer.File(split[0])
  origPerms = "---"
  if file then
    origPerms = file.permissions[-3:] // "r-x"
    file.chmod("o+wrx", true)
  end if

  res = host.scp(split[0], split[1], remote)
  if res == 1 then
    // Restore perms
    file.chmod("o-wrx", true)
    origPerms = origPerms.replace("-", "")
    if origPerms.len then file.chmod("o+" + origPerms)
    return 1
  end if
  error(res)
  return 0
end function

pivot = function(shell)
  paths = [program_path, "/lib/metaxploit.so", current_path + "/stuxvulns"]
  targetDir = "/home/guest"

  while 1
    print(_grey("Files to upload:\n" + paths.join("\n")))
    newPath = user_input(_white("Input another path, enter when done > "))
    if newPath == "" then break
    paths.push(newPath)
  end while

  newPath = user_input(_white("Target dir, default " + targetDir + " > "))
  print("<b> ") // scp overwrites
  if newPath != "" then targetDir = newPath

  count = 0
  for path in paths
    // Make usable as guest on target
    fromFile = HOST_SHELL.host_computer.File(path)
    origPerms = "---"
    if fromFile then
      origPerms = fromFile.permissions[-3:] // "r-x"
      fromFile.chmod("o+wrx", true)
    else
      error(path + " not found")
      continue
    end if
    count = count + scp(HOST_SHELL, shell, [path,targetDir].join(" "))

    // Restore perms
    fromFile.chmod("o-wrx", true)
    origPerms = origPerms.replace("-", "")
    if origPerms.len then fromFile.chmod("o+" + origPerms)
  end for

  print(_white("Uploaded " + count + " files to " + targetDir))
end function

// Malicious commands
//-----------------------------------------
nukeMachine = function(file)
  paths = ["/boot","/usr/bin","/bin/sudo","/bin/cd","/bin/ls","/bin/pwd","/server","/Public","/var","/lib","/etc/passwd"]
  count = 0
  if user_input(_red(_bold("Hit enter to confirm"))).len != 0 then return
  for p in paths
    print(_white("Deleting " + _bold(p) + "..."))
    count = count + deleteFile(file, p)
  end for
  if count then
    print(_grey("Connect with shell and run <b>reboot</b> to finish it off"))
  else
    error("Insufficient privileges")
  end if
end function

dos = function(comp, seconds)
  if typeof(seconds) != "number" then return error("Usage: " + _bold("dos [seconds]"))
  start = time
  print(_white("Denying service for " + seconds + " seconds..."))
  while time - start < seconds
    procs = comp.show_procs.split("\n")
    for proc in procs
      pid = proc.split(" ")[1].to_int
      procName = proc.split(" ")[4]
      if procName != program_path.split("/")[-1] then
        res = comp.close_program(pid)
        if res == 1 then print(_red("Killed " + _bold(procName) + " [" + pid + "]"))
      end if
    end for
    wait
  end while
end function

hideSystem = function(comp)
  rootDir = comp.File("/")
  comp.create_folder("/", ".xxx")
  hiddenRootDir = comp.File("/.xxx")
  if not hiddenRootDir then return error("Could not create hidden directory")

  for folder in rootDir.get_folders
    if folder.path == "/.xxx" then continue
    print(_white("Hiding " + folder.path))
    res = folder.move("/.xxx", folder.name)
    if typeof(res) == "string" and res.len then error(res)
  end for
end function

unhideSystem = function(comp)
  rootDir = comp.File("/")
  hiddenRootDir = comp.File("/.xxx")
  if not hiddenRootDir then return error("Could not find hidden directory")

  for folder in hiddenRootDir.get_folders
    print(_white("Restoring " + folder.path))
    res = folder.move("/", folder.name)
    if typeof(res) == "string" and res.len then error(res)
  end for
end function

zipBomb = function(comp)
  targetDirs = ["/root"]
  if comp.File("/home").get_folders.len > 1 then
    for homeFolder in comp.File("/home").get_folders
      if homeFolder.name != "guest" then targetDirs.push(homeFolder.path + "/Desktop")
    end for
  end if

  for dir in targetDirs
    print(_white("Bombing " + dir))
    for i in range(1, 100)
      if comp.touch(dir, i + ".txt") != 1 then
        error("Permission denied")
        break
      end if
    end for
  end for
end function

// Other stuff
//-----------------------------------------

runProxy = function(args)
  if not is_valid_ip(PROXY_IP) or user_input(_white("Use hardcoded proxy? y/n > ")).lower != "y" then
    globals.PROXY_IP = user_input(_white("IP > "))
    globals.PROXY_USER = user_input(_white("User > "))
    globals.PROXY_PASS = user_input(_white("Password > "), 1)
  end if
  proxy = HOST_SHELL.connect_service(PROXY_IP, 22, PROXY_USER, PROXY_PASS)
  if not proxy then return error("Could not connect to proxy server")

  // Upload tools if not already available
  tools = ["/root/stux", "/lib/metaxploit.so", "/lib/crypto.so"]
  for tool in tools
    if not proxy.host_computer.File(tool) then HOST_SHELL.scp(tool, parent_path(tool), proxy)
  end for

  // Run new stux instance on proxy machine
  print(_white("Connected to proxy"))
  args = "fucktrump" + current_date.split(" ")[1][:2] + " " + args
  proxy.launch("/root/stux", args)
end function

runOtpClient = function()
  lastCode = ""

  while 1
    otp = TOTP.format(TOTP.generate(OTP_SEED))

    if otp != lastCode then
      clear_screen
      print("\n\n\n\n\n")
      print("<align=center>.------------.")
      print("<align=center>|  <b>" + otp + "  |")
      print("<align=center>`------------`")
    end if

    lastCode = otp
    wait
  end while
end function

sniffer = function()
  if not meta then return error("Metaxploit required")
  print(_white("Listening..."))
  print(meta.sniffer(true))
  print(_blue("Saved encode.src"))
end function

PROGRAM_NAME = "stux"
HISTORY = []
SESSIONS = {}
VULNS = {}
LAST_SESSION = null
HOST_SHELL = get_shell
OTP_SEED = "suiertjkbhsnvpeyt946nd73hf"

PROXY_IP = "109.221.2.246"
PROXY_USER = "root"
PROXY_PASS = "Hicked"

UNIVERSAL_COMMANDS = [{ "title": "Universal Commands:" }]
UNIVERSAL_COMMANDS.push({ "title": "clear", "desc": "Clear the terminal" })
UNIVERSAL_COMMANDS.push({ "title": "md5 [string]", "desc": "Create MD5 hash of provided string" })
UNIVERSAL_COMMANDS.push({ "title": "decipher [user:hash]", "desc": "Decipher provided MD5 hash" })
UNIVERSAL_COMMANDS.push({ "title": "ifconfig", "desc": "Show local connection info" })
UNIVERSAL_COMMANDS.push({ "title": "history [clear?]", "desc": "Show or clear command history" })
UNIVERSAL_COMMANDS.push({ "title": "![!...]", "desc": "Poor substitute for the up arrow key" })

MAIN_COMMANDS = [{ "title": "Main Commands:" }]
MAIN_COMMANDS.push({ "title": "banner", "desc": "Show header and metaxploit version" })
MAIN_COMMANDS.push({ "title": "[IP or URL]", "desc": "Hack the specified target" })
MAIN_COMMANDS.push({ "title": "random", "desc": "Hack a random target" })
MAIN_COMMANDS.push({ "title": "router", "desc": "Hack your own network" })
MAIN_COMMANDS.push({ "title": "local", "desc": "Interact with host machine" })
MAIN_COMMANDS.push({ "title": "sessions [clear?]", "desc": "Show or clear background sessions" })
MAIN_COMMANDS.push({ "title": "resume [sess id?]", "desc": "Resume specific or most recent background session" })
MAIN_COMMANDS.push({ "title": "heist [num IPs]", "desc": "Steal credentials from random IPs" })
MAIN_COMMANDS.push({ "title": "find [num IPs or list path]", "desc": "Loop through IPs to find interesting machines" })
MAIN_COMMANDS.push({ "title": "ssh [user] [pass] [IP]", "desc": "Get shell on remote machine" })
MAIN_COMMANDS.push({ "title": "rshell [shell id?]", "desc": "Show or use available reverse shells" })

REMOTE_COMMANDS = [{ "title": "Remote Commands:" }]
REMOTE_COMMANDS.push({ "title": "info", "desc": "Show target info and exploit objects obtained" })
REMOTE_COMMANDS.push({ "title": "nmap", "desc": "Basic nmap scan with some extra info" })
REMOTE_COMMANDS.push({ "title": "whois", "desc": "Show whois info" })
REMOTE_COMMANDS.push({ "title": "hack [sub-router lan or port]", "desc": "Scan port for vulnerabilities" })
REMOTE_COMMANDS.push({ "title": "objects", "desc": "Show objects available from exploits" })
REMOTE_COMMANDS.push({ "title": "use [object id]", "desc": "Interact with object" })
REMOTE_COMMANDS.push({ "title": "loot", "desc": "Hack creds from machines connected to router" })
REMOTE_COMMANDS.push({ "title": "overflow", "desc": "Manually exploit a vulnerability" })
REMOTE_COMMANDS.push({ "title": "brute", "desc": "Manually exploit a vulnerability until success" })

LOCAL_COMMANDS = [{ "title": "Local Commands:" }]
LOCAL_COMMANDS.push({ "title": "info", "desc": "Show target info and objects obtained" })
LOCAL_COMMANDS.push({ "title": "hack", "desc": "Scan local lib for vulnerabilities" })
LOCAL_COMMANDS.push({ "title": "objects", "desc": "Show objects available from exploits" })
LOCAL_COMMANDS.push({ "title": "use [object id]", "desc": "Interact with object" })
LOCAL_COMMANDS.push({ "title": "sudo [user] [pass]", "desc": "Escalate local shell" })
LOCAL_COMMANDS.push({ "title": "exec [code?]", "desc": "Build and run some code locally, supply nothing for multiline" })
LOCAL_COMMANDS.push({ "title": "overflow [lib path]", "desc": "Manually exploit a local library" })
LOCAL_COMMANDS.push({ "title": "sniffer", "desc": "Listen for network connections" })

FILE_COMMANDS = [{ "title": "File Commands:" }]
FILE_COMMANDS.push({ "title": "cat [file]", "desc": "Show contents of a file" })
FILE_COMMANDS.push({ "title": "find [query?]", "desc": "Show all files, or files matching query" })
FILE_COMMANDS.push({ "title": "perm [w|r|x]", "desc": "Show files with certain permission" })
FILE_COMMANDS.push({ "title": "ls [path]", "desc": "Show files in a directory (recursive)" })
FILE_COMMANDS.push({ "title": "edit [file]", "desc": "Append or overwrite a file" })
FILE_COMMANDS.push({ "title": "copy [remote file] [host file]", "desc": "Copy text file contents to local file (append)" })
FILE_COMMANDS.push({ "title": "rename [file] [new name]", "desc": "Rename a file" })
FILE_COMMANDS.push({ "title": "delete [file]", "desc": "Delete a file" })
FILE_COMMANDS.push({ "title": "mv [file] [dir]", "desc": "Move a file to different directory" })
FILE_COMMANDS.push({ "title": "dump", "desc": "Copy credential files to host" })
FILE_COMMANDS.push({ "title": "chmod [perms] [file]", "desc": "Modify file permissions" })
FILE_COMMANDS.push({ "title": "chgrp [file] [group]", "desc": "Modify file group (ROOT)" })
FILE_COMMANDS.push({ "title": "nuke", "desc": "Delete system files on the machine (ROOT)" })
FILE_COMMANDS.push({ "title": "unique", "desc": "Show all non-default files" })

COMP_COMMANDS = [{ "title": "Computer Commands:" }]
COMP_COMMANDS.push({ "title": "ps", "desc": "Show running processes" })
COMP_COMMANDS.push({ "title": "kill [pid]", "desc": "Kill a process" })
COMP_COMMANDS.push({ "title": "touch [path] [filename]", "desc": "Create a text file" })
COMP_COMMANDS.push({ "title": "mkdir [path/to/dir]", "desc": "Create a directory" })
COMP_COMMANDS.push({ "title": "groups [user]", "desc": "List groups a user is in" })
COMP_COMMANDS.push({ "title": "useradd [user] [pass]", "desc": "Create a user (ROOT)" })
COMP_COMMANDS.push({ "title": "userdel [user]", "desc": "Delete a user (ROOT)" })
COMP_COMMANDS.push({ "title": "chpass [user] [new pass]", "desc": "Change a password (ROOT)" })
COMP_COMMANDS.push({ "title": "hide", "desc": "Move entire file system to hidden directory (ROOT)" })
COMP_COMMANDS.push({ "title": "unhide", "desc": "Restore hidden file system (ROOT)" })
COMP_COMMANDS.push({ "title": "zipbomb", "desc": "Create tons of files in /root and users' desktop (ROOT)" })
COMP_COMMANDS.push({ "title": "dos [seconds]", "desc": "Kill all processes on target for set time (ROOT)" })
COMP_COMMANDS.push({ "title": "spy [seconds]", "desc": "Show player actions in real time" })
COMP_COMMANDS.push({ "title": "backdoor", "desc": "Add hidden user to root group for future use (ROOT)" })

SHELL_COMMANDS = [{ "title": "Shell Commands:" }]
SHELL_COMMANDS.push({ "title": "run [file] [args?]", "desc": "Run a binary program" })
SHELL_COMMANDS.push({ "title": "shell", "desc": "Launch interactive shell" })

REMOTE_SHELL_COMMANDS = []
REMOTE_SHELL_COMMANDS.push({ "title": "upload [from/path] [to/dir]", "desc": "Upload file to target" })
REMOTE_SHELL_COMMANDS.push({ "title": "download [from/path] [to/dir]", "desc": "Download file to host" })
REMOTE_SHELL_COMMANDS.push({ "title": "pivot", "desc": "Upload necessary tools to target" })

if params.len and params[0] == "otp" then exit(runOtpClient)
meta = null
printHeader
authorize

commandAndArgs = ""
if params.len > 0 then

  // Remove optional args and pass if provided and populate history
  _params = []
  for p in params
    if ["-s", "--save", "-p", "--proxy"].indexOf(p) == null and p.indexOf("fucktrump") == null then _params.push(p)
  end for
  if _params.len then appendCommandHistory("Main", _params.join(" "))

  // Run remotely if credentials provided
  if isAParam("-p") or isAParam("--proxy") then
    __params = []
    for p in params
      if ["-p", "--proxy"].indexOf(p) == null then __params.push(p)
    end for
    runProxy(__params.join(" "))
    exit
  end if
end if

runMain(commandAndArgs)
