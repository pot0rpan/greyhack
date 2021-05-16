// deno run --allow-read --allow-write compiler/ghc.ts scripts/pfind.ms
// import ../classes/PotDB/PotDB.ms

getLans = function(ip)
  router = get_router(ip)
  if not router then return []
  return router.devices_lan_ip
end function

getRandomIp = function()
  // 1-223.0-255.0-255.0-255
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
        str = str + "ONLINE"
      else
        str = str + "OFFLINE"
      end if
      players.push(str)
    end if
  end for

  heading = "IP LAN STATUS\n"
  formatted = format_columns(heading + players.join("\n"))
  formatted = formatted.replace("ONLINE", "<color=green>ONLINE</color>").replace("OFFLINE", "<color=red>OFFLINE</color>")
  print("\n" + formatted + "\n")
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

viewDbStats = function()
  stats = db.stats
  print("DB Name:         " + stats.db)
  print("Total Objects:   " + stats.objects)
  print("Total Files:     " + stats.files)
  print("Avg Object Size: " + stats.avgObjSize + "ch")
  print("Avg File Size:   " + stats.avgFileSize + "ch")
end function

cleanDb = function()
  entries = db.findMany({})
  players = []

  for entry in entries
    if entry.playerLan != "" then players.push(entry)
  end for

  print("Found " + players.len + " player IPs out of " + entries.len + " total")
  if user_input("Hit Enter to remove all non-player IPs") != "" then return

  dbDir = get_shell.host_computer.File(db.ROOT_DIR + "/" + db.name)
  for file in dbDir.get_files
    file.delete
  end for

  db.insertMany(players)
  print("Deleted " + (entries.len - players.len) + " entries")
end function


// Set up database to store `{ ip: string, playerLan: string, lans: string[] }`
// as `ip:playerLan:lan,lan,lan...`
_stringify = function(obj)
  return obj.ip + ":" + obj.playerLan + ":" + obj.lans.join(",")
end function
_parse = function(str)
  parts = str.split(":")
  obj = {}
  obj.ip = parts[0]
  obj.playerLan = parts[1]
  obj.lans = parts[2].split(",")
  if obj.lans[0] == "" then obj.lans = []
  return obj
end function
db = PotDB.init("players", "ip", @_stringify, @_parse)

while 1
  opts = ["[1] Scan for players", "[2] Display known players", "[3] Manually add new IP", "[4] View IP data", "[5] DB stats", "[6] Clean DB"]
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
  else if choice == 5 then
    viewDbStats
  else if choice == 6 then
    cleanDb
  else
    break
  end if
end while
