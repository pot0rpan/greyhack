SERVER_IP = "203.187.208.206"
SERVER_USER = "searchsploit"
SERVER_PASS = "searchsploit"
SERVER_LIB_ROOT_DIR = "/root/exploits"
SERVER_HANDLER_PATH = "/root/handler"
LIB_NAME_VERSION_SPLIT = "_v"
VULN_SPLIT = "::"
MEM_VAL_SPLIT = ":"
UNKNOWN_VALUE = "unknown"

LIB_NAMES = ["kernel_router","kernel_module","init","net","libssh","libhttp","libftp","libsmtp","libsql","crypto","metaxploit"]

validateMemory = function(mem)
  if mem.indexOf("0x") == 0 then return true
  return false
end function

exitHelp = function()
  print("\nSearchSploit is a shared vulnerability database for all players.")
  print("If you find the database is lacking, feel free to upload your own findings.")
  print("Simply run `<b>searchsploit upload</b>` for an interactive upload wizard.")
  print("Current supported upload formats are:")
  print("<b> </b>Microx v2 file format")
  print("<b> </b>memory" + MEM_VAL_SPLIT + "value[:type?]")

  print("\nUsage:")
  print("<b> </b>searchsploit term1 [term2] … [termN]")
  print("<b> </b>searchsploit upload [vuln list path]")

  print("\nExamples:")
  print("<b> </b>searchsploit ssh")
  print("<b> </b>searchsploit http 1.0")
  print("<b> </b>searchsploit upload")
  print("<b> </b>searchsploit upload /lib/kernel_router.so_v1.0.0.txt")
  exit
end function

getHiddenShell = function(ip, port, user, pass)
  if active_user != "root" then exit("Please run as root to ensure file access")
	comp = get_shell.host_computer
	
	// Move log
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
	
	// Connect to server
	serverShell = get_shell.connect_service(ip, port, user, pass)
	
	// Return log
	bak = comp.File("/var/system.log.bak")
	if bak then	bak.move("/var", "system.log")
	
	return serverShell
end function

getLibFiles = function(libsRootDir, query = null)
  files = []
  for file in libsRootDir.get_files
    if query then
      if file.name.indexOf(query) != null then files.push(file)
    else
      files.push(file)
    end if
  end for
  return files
end function

printLibFiles = function(libs)
  out = ["ID NAME VERSION VULNS"]
  for i in range(0, libs.len - 1)
    file = libs[i]
    split = file.name.split(LIB_NAME_VERSION_SPLIT)
    out.push("[" + i + "] " + split[0] + " " + split[1] + " " + parseVulns(file).len)
  end for
  print("\n" + format_columns(out.join("\n")))
end function

printLibVulns = function(vulns)
  out = ["MEMORY VALUE TYPE"]
  for vuln in vulns
    out.push([vuln.mem, vuln.val, vuln.type].join(" "))
  end for
  print("\n" + format_columns(out.join("\n")))
end function

parseVulns = function(file)
  if not file.content.len then
    print("File is empty")
    return []
  end if

  vulns = parseMicroxVulns(file)
  if vulns == null then
    vulns = []
    if file.content.split("\n")[0].split(MEM_VAL_SPLIT).len > 1 then
      for line in file.content.split("\n")
        split = line.split(MEM_VAL_SPLIT)
        if split.len > 1 and validateMemory(split[0]) then
          vuln = { "mem": split[0], "val": split[1], "type": UNKNOWN_VALUE }
          if split.len > 2 then vuln.type = split[2].lower
          vulns.push(vuln)
        end if
      end for
    else
      print("Invalid file format")
      return []
    end if
  end if

  return vulns
end function

parseMicroxVulns = function(exploitLibFile)
  if exploitLibFile.content.split("::")[0] != "exploit" then return null
  print("Microx format detected")

  // Taken from Microx v2.3 -------------------
  // Edited to remove and sanitize necessary data
  vulns = []
	vuln = false
	lines = exploitLibFile.content.split("\n")
	
	for line in lines
		if line.len == 0 then continue
		colsUntrimmed = line.split("::")
		cols = []
		for col in colsUntrimmed
			cols.push(col.trim)
		end for
		if cols.len < 2 then continue
		if cols[0] == "exploit" then
			if vuln and [vuln.mem,vuln.val].indexOf(UNKNOWN_VALUE) == null then vulns.push(vuln)
			vuln = { "type": cols[1].lower, "mem": UNKNOWN_VALUE, "val": UNKNOWN_VALUE }
		else if cols[0] == "memory" and validateMemory(cols[1]) then
			vuln.mem = cols[1]
		else if cols[0] == "string" then 
      vuln.val = cols[1]
    else if cols[0] == "type" then
      vuln.type = cols[1].lower
		end if
	end for
	if vuln and [vuln.mem,vuln.val].indexOf(UNKNOWN_VALUE) == null then vulns.push(vuln)
  // ------------------------------------------

  return vulns
end function

guessLibInfo = function(file)
  libName = ""
  libVersion = ""

  // Guess name
  for name in LIB_NAMES
    if file.name.indexOf(name) != null then
      libName = name
      break
    end if
  end for

  // Guess version
  for i in range(20, 1)
    if libVersion.len then break
    for ii in range(10, 0)
      if libVersion.len then break
      for iii in range(10, 0)
        version = [i, ii, iii].join(".")
        if file.name.indexOf(version) != null then
          libVersion = version
          break
        end if
      end for
    end for
  end for

  return { "name": libName, "version": libVersion }
end function

buildVulnsString = function(vulns)
  _vulns = []
  for vuln in vulns
    _vulns.push([vuln.mem, vuln.val, vuln.type].join(MEM_VAL_SPLIT))
  end for
  return _vulns.join(VULN_SPLIT)
end function

getLibFileName = function(name, version)
  if name[-3:] != ".so" then name = name + ".so"
  return name + LIB_NAME_VERSION_SPLIT + version
end function

handleSearch = function(terms)
  foundLibs = getLibFiles(_server.host_computer.File(SERVER_LIB_ROOT_DIR), terms[0])

  if terms.len > 1 then
    filtered = []
    for found in foundLibs
      // Make sure all search terms match
      match = true
      for term in terms[1:]
        if found.name.indexOf(term) == null then match = false
      end for
      if match then filtered.push(found)
    end for
    foundLibs = filtered
  end if

  if not foundLibs.len then return print("No exploits found")

  while 1
    printLibFiles(foundLibs)
    index = user_input("Select a lib to view all vulns >")

    if index.trim == "" or not foundLibs.hasIndex(index.to_int) then break

    selectedLib = foundLibs[index.to_int]
    libVulns = parseVulns(selectedLib)
    printLibVulns(libVulns)
  end while
end function

handleUpload = function(vulnsFilePath = null)
  if not vulnsFilePath then
    print("Populate a file with `memory:value` on each line,")
    print("otherwise Microx v2 files are also supported,")
    vulnsFilePath = user_input("Path to vulns file >")
  end if

  vulnsFile = get_shell.host_computer.File(vulnsFilePath)
  if not vulnsFile then return print("Could not find " + vulnsFilePath)
  if not vulnsFile.content.len then return print("File is empty")
  newVulns = parseVulns(vulnsFile)
  if not newVulns.len then return print("No vulns found")

  // Verify lib name and version with user
  libInfo = guessLibInfo(vulnsFile)
  for key in libInfo.indexes
    if not libInfo[key].len then
      print("\nCould not guess <i>" + key + "</i> from file name")
      libInfo[key] = user_input("Lib " + key + " >")
    else
      print("\nGuessed <i>" + key + "</i> of <i>" + libInfo[key])
      print("If this is correct, hit Enter")
      input = user_input("Otherwise, enter correct <i>" + key + "</i> >")
      if input.len then libInfo[key] = input
    end if
  end for

  libName = libInfo.name
  libVersion = libInfo.version

  if libName.len < 3 or LIB_NAMES.indexOf(libName.remove(".so")) == null then return print("Invalid name")
  if libVersion.split(".").len != 3 then return print("Invalid version")
  if libName[-3:] != ".so" then libName = libName + ".so"

  query = getLibFileName(libName, libVersion)
  libFiles = getLibFiles(_server.host_computer.File(SERVER_LIB_ROOT_DIR), query)

  if libFiles.len == 1 then
    existingLibFile = libFiles[0]
    currentVulns = parseVulns(existingLibFile)
    actualNewVulns = []

    for newVuln in newVulns
      isActuallyNew = true
      for oldVuln in currentVulns
        if oldVuln.mem == newVuln.mem and oldVuln.val == newVuln.val then
          isActuallyNew = false
          break
        end if
      end for
      if isActuallyNew then actualNewVulns.push(newVuln)
    end for

    if actualNewVulns.len then
      print("Found new vulns to add, adding to database")
      appendLibVulns(libName, libVersion, actualNewVulns)
      print("Done, thank you for your contribution")
    else
      print("No new vulns to add")
    end if
  else
    print("Library not yet in database, adding all vulns to database")
    addLibFile(libName, libVersion, newVulns)
    print("Done, thank you for your contribution")
  end if
end function

addLibFile = function(name, version, vulns)
  args = ["CREATE", name, version, buildVulnsString(vulns)].join(" ")
  print(_server.launch(SERVER_HANDLER_PATH, args))
end function

appendLibVulns = function(name, version, vulns)
  args = ["UPDATE", name, version, buildVulnsString(vulns)].join(" ")
  print(_server.launch(SERVER_HANDLER_PATH, args))
end function


if params.len < 1 then exit("Invalid arguments, run `<b>searchsploit -h</b>` for help")
if params[0] == "-h" or params[0] == "--help" or params[0] == "help" then exitHelp

_server = getHiddenShell(SERVER_IP, 22, SERVER_USER, SERVER_PASS)
if not _server then exit("Could not connect to database server")

if params[0] == "upload" then
  path = null
  if params.len > 1 then path = params[1]
  handleUpload(path)
else
  handleSearch(params)
end if
