DB = { "name": 0, "_stringify": 0, "_parse": 0 }
DB.index = "id"
DB.comp = get_shell.host_computer
DB.ROOT_DIR = "/etc/DB"
DB.MAX_FILE_CHARS = 70000

// Private methods ------------------------------------
DB._cloneObj = function(obj)
  _obj = {}
  for key in obj.indexes
    _obj[key] = obj[key]
  end for
  return _obj
end function

DB._updateObj = function(obj, updates)
  _obj = self._cloneObj(obj)
  for key in updates.indexes
    _obj[key] = updates[key]
  end for
  return _obj
end function

DB._generateID = function()
  chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
  timeStr = current_date.remove(" ").replace("-", "").replace(":", "")
  random = ""
  for i in range(0, 4)
    random = random + chars[floor(rnd * chars.len)]
  end for
  return timeStr + random
end function

// Returns index of found obj, or -1
// Array MUST be sorted by first key in query object,
// and the first key is the only key checked
DB._binarySearch = function(query, array, from, to)
  if typeof(from) != "number" then from = 0
  if typeof(to) != "number" then to = array.len - 1
  middle = floor((from + to) / 2)
  if from > to then return -1
  
  queryKey = query.indexes[0]
  queryVal = query[queryKey]
  obj = array[middle]
  val = obj[queryKey]
  
  if queryVal == val then
    return middle
  else if queryVal < val then
    return self._binarySearch(query, array, from, middle - 1)
  else
    return self._binarySearch(query, array, middle + 1, to)
  end if
  
  return -1
end function

DB._checkFullQuery = function(obj, query)
  for key in query.indexes
    if obj[key] != query[key] then return false
  end for
  return true
end function

DB._parseFile = function(file)
  parsedObjs = []
  for line in file.get_content.split("\n")
    if line == "" then continue
    parsedObjs.push(self._parse(line))
  end for
  return parsedObjs
end function

DB._writeFile = function(file, lines)
  strings = lines
  if lines.len < 1 then return file.set_content("")
  if typeof(lines[0]) != "string" then
    strings = []
    for obj in lines
      strings.push(self._stringify(obj))
    end for
  end if
  file.set_content(strings.join("\n"))
end function

// Public methods ------------------------------------
DB.init = function(dbName, index)
  if not dbName then exit("You must provide a database name to <b>init()")
  if index then self.index = index

  // Create self.ROOT_DIR
  self.comp.create_folder(parent_path(self.ROOT_DIR), self.ROOT_DIR.split("/")[-1])
  rootDir = self.comp.File(self.ROOT_DIR)
  if not rootDir then exit("Could not create DB root dir at " + self.ROOT_DIR)

  // Create dir for this DB
  self.comp.create_folder(self.ROOT_DIR, dbName)
  dbDir = self.comp.File(self.ROOT_DIR + "/" + dbName)
  if not rootDir then exit("Could not create DB dir at " + self.ROOT_DIR + "/" + dbName)
  self.name = dbName
end function

DB.insertOne = function(obj)
  _obj = self._cloneObj(obj)
  if _obj.hasIndex(self.index) then
    // Make sure index field is not taken
    query = {}
    query[self.index] = _obj[self.index]
    if self.findOne(query) then return null
  else
    // Generate unique ID if not provided
    _obj[self.index] = self._generateID
  end if

  dbDir = self.comp.File(self.ROOT_DIR + "/" + self.name)
  if not dbDir then exit("Could not find db directory")

  dbFiles = dbDir.get_files
  if not dbFiles.len then
    self.comp.touch(dbDir.path, "0.pdb")
    dbFiles.push(self.comp.File(dbDir.path + "/0.pdb"))
  end if

  // Get smallest existing file, and highest file number
  writeFile = dbFiles[0]
  highestNum = 0
  for file in dbFiles
    if file.get_content.len < writeFile.get_content.len then writeFile = file
    fileNum = file.name.split(".")[0].to_int
    if typeof(fileNum) == "number" and fileNum > highestNum then highestNum = fileNum
  end for

  // Create new file (highestNum + 1) if smallest is over MAX_FILE_CHARS
  if writeFile.get_content.len > self.MAX_FILE_CHARS then
    nextFileName = (highestNum + 1) + ".pdb"
    self.comp.touch(dbDir.path, nextFileName)
    writeFile = self.comp.File(dbDir.path + "/" + nextFileName)
  end if

  // Write to file, sorted as strings (first part of string is indexed field)
  lines = writeFile.get_content.split("\n")
  if lines[0] == "" then lines = []
  lines.push(self._stringify(_obj))
  self._writeFile(writeFile, lines.sort)

  return _obj
end function

DB.insertMany = function(objs)
  count = 0
  for obj in objs
    if self.insertOne(obj) then count = count + 1
  end for
  return { "success": count > 0, "count": count }
end function

DB.findOne = function(query)
  queryKey = query.indexes[0]
  for file in self.comp.File(self.ROOT_DIR + "/" + self.name).get_files
    parsedObjs = self._parseFile(file)
    if queryKey != self.index then parsedObjs = parsedObjs.sort(queryKey)
    index = self._binarySearch(query, parsedObjs)
    if index >= 0 and self._checkFullQuery(parsedObjs[index], query) then return parsedObjs[index]
  end for
  return null
end function

DB.findMany = function(query)
  queryKey = null
  if query.indexes.len then queryKey = query.indexes[0]
  found = []

  for file in self.comp.File(self.ROOT_DIR + "/" + self.name).get_files
    parsedObjs = self._parseFile(file)

    if queryKey then
      if queryKey != self.index then parsedObjs = parsedObjs.sort(queryKey)
    else
      // Add all objects and go to next file if query is empty {}
      found = found + parsedObjs
      continue
    end if

    // Binary search to make sure matching objects exist in this file
    if self._binarySearch(query, parsedObjs) < 0 then continue
    
    // Linear search until better idea
    started = false
    for obj in parsedObjs
      if obj[queryKey] == query[queryKey] then
        started = true
        if self._checkFullQuery(obj, query) then found.push(obj)
      else if started == true then
        // Since sorted, no more in this file should match
        break
      end if
    end for
  end for

  return found.sort(self.index)
end function

DB.deleteOne = function(query)
  queryKey = query.indexes[0]

  for file in self.comp.File(self.ROOT_DIR + "/" + self.name).get_files
    parsedObjs = self._parseFile(file)
    if queryKey != self.index then parsedObjs = parsedObjs.sort(queryKey)
    index = self._binarySearch(query, parsedObjs)

    if index >= 0 then
      if not self._checkFullQuery(parsedObjs[index], query) then continue
      if index == parsedObjs.len - 1 then
        parsedObjs.pop
      else
        parsedObjs = parsedObjs[:index] + parsedObjs[index + 1:]
      end if
      self._writeFile(file, parsedObjs)
      return true
    end if
  end for

  return false
end function

DB.updateOne = function(query, updates)
  queryKey = query.indexes[0]

  for file in self.comp.File(self.ROOT_DIR + "/" + self.name).get_files
    if file.get_content.trim == "" then continue
    parsedObjs = self._parseFile(file)
    if queryKey != self.index then parsedObjs = parsedObjs.sort(queryKey)
    index = self._binarySearch(query, parsedObjs)
    if index >= 0 then
      if not self._checkFullQuery(parsedObjs[index], query) then continue
      updated = self._updateObj(parsedObjs[index], updates)
      lines = file.get_content.split("\n")
      lines[index] = self._stringify(updated)
      self._writeFile(file, lines)
      return updated
    end if
  end for

  return null
end function

// Utils
getLans = function(ip)
  router = get_router(ip)
  if not router then return []
  return router.devices_lan_ip
end function

getRandomIp = function()
  ip = "867.53.0.9"
  while not is_valid_ip(ip)
    octets = []
    for i in range(0, 3)
      octets.push(floor(rnd * 255))
    end for
    ip = octets.join(".")
  end while
	return ip
end function

getTime = function()
  return current_date.split(" ")[1]
end function

scanForPlayers = function()
  targets = db.findMany({})
  print("[" + getTime + "] Checking " + targets.len + " saved IPs...")

  // Look for changes in all saved IPs' LANs
  for target in targets
    if target.playerLan != "" then continue // Already found the player lan
    currentLans = getLans(target.ip)
    
    if currentLans.len != target.lans.len then
      shorter = currentLans
      longer = target.lans
      if shorter.len > longer.len then
        shorter = target.lans
        longer = currentLans
      end if

      for lan in longer
        if shorter.indexOf(lan) == null then
          db.updateOne({ "ip": target.ip }, { "playerLan": lan, "lans": currentLans })
          verb = "LEFT"
          if shorter == target.lans then verb = "JOINED"
          user_input("<color=red>PLAYER " + verb + ": " + target.ip + "->" + lan)
          break
        end if
      end for
    end if
  end for
end function

scanNewIp = function(ip)
  lans = getLans(ip)
  if lans.len then db.insertOne({ "ip": ip, "lans": lans, "playerLan": "" })
end function

checkOnlinePlayers = function()
  targets = db.findMany({})
  players = []

  for target in targets
    if target.playerLan != "" then
      str = target.ip + " " + target.playerLan + " "
      if getLans(target.ip).indexOf(target.playerLan) != null then
        str = str + "YES"
      else
        str = str + "NO"
      end if
      players.push(str)
    end if
  end for

  heading = "IP LAN ONLINE\n"
  print("\n" + format_columns(heading + players.join("\n")) + "\n")
end function

manuallyAddIp = function()
  print("Edit or add a new IP to the database")
  ip = user_input("IP >")
  if not is_valid_ip(ip) then return print("Invalid IP")

  existing = db.findOne({ "ip": ip })

  if existing then
    if user_input("IP is already in the database, overwrite? y/n >").lower == "y" then
      db.deleteOne({ "ip": ip })
      print("Deleted existing entry")
    else
      return print("Aborting")
    end if
  end if

  playerLan = user_input("Player LAN known? Type LAN or hit Enter >")
  if not is_lan_ip(playerLan) then playerLan = ""

  print("Scanning LANs for IP...")
  lans = getLans(ip)
  db.insertOne({"ip": ip, "lans": lans, "playerLan": playerLan })
  print("New IP added to database")
end function

viewSavedData = function()
  ip = user_input("IP >")
  if not is_valid_ip(ip) then return print("Invalid IP")

  existing = db.findOne({ "ip": ip })

  if not existing then return print("IP not found in database")

  print("\n--------IP--------")
  print(ip)
  print("\n----Player LAN----")
  if existing.playerLan != "" then
    print(existing.playerLan)
  else
    print("unknown")
  end if
  print("\n---Network LANs---")
  for lan in existing.lans
    print(lan)
  end for
  print("<b> </b>")
end function


// Set up database to store `{ ip: string, playerLan: string, lans: string[] }`
// as `ip:playerLan:lan,lan,lan...`
db = new DB
db._stringify = function(obj)
  return obj.ip + ":" + obj.playerLan + ":" + obj.lans.join(",")
end function
db._parse = function(str)
  parts = str.split(":")
  obj = {}
  obj.ip = parts[0]
  obj.playerLan = parts[1]
  obj.lans = parts[2].split(",")
  if obj.lans[0] == "" then obj.lans = []
  return obj
end function
db.init("players", "ip")

while 1
  opts = ["[1] Scan for players", "[2] Display known players", "[3] Manually add new IP", "[4] View IP data"]
  print(opts.join("\n"))
  choice = user_input(">").to_int

  if choice == 1 then
    numNewScans = -1
    while numNewScans < 0 or typeof(numNewScans) != "number"
      numNewScans = user_input("How many new scans per loop? >").to_int
    end while
    
    while 1
      scanForPlayers

      print("[" + getTime + "] Scanning " + numNewScans + " new IPs...")
      if numNewScans == 1 then
        scanNewIp(getRandomIp)
      else if numNewScans > 0 then
        for i in range(1, numNewScans)
          scanNewIp(getRandomIp)
        end for
      end if
    end while
  else if choice == 2 then
    checkOnlinePlayers
  else if choice == 3 then
    manuallyAddIp
  else if choice == 4 then
    viewSavedData
  else
    break
  end if
end while
