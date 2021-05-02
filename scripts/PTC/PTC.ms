DEBUG = false
VERSION = "0.1.0"

USER_DB_PATH = "/etc/users.db"
MINING_DB_PATH = "/etc/mining.db"
DB_COL_SPLIT = "::"
DB_ROW_SPLIT = char(10)

SERVER_IP = "67.41.99.146"
SERVER_PASS_BASE = "SfMQ8VYHyWlvEh2bnza5FCsLPrwoJ96kX4upK0xqtci+BNmOIdD-1GR73TjAgZUe"
SERVER_HMAC_SECRET = "eMVyv2zFLw9XpxcBODG3AUf8Hl"
SERVER_SHELL = null
CRYPTO = null
PASS_SALT = "pass_s4lt"
SHOP_KEY_SALT = "shop_key_s4lt"
COMPUTER_COLOR_SALT = "color_s4lt"
EMAIL_SALT = "email_s4lt"

BTC_USERNAME = "Pot"
BTC_SHOP_KEY = "1234567890abcdefghijklmnopqrstuvwxyz"


debug = function(text)
  if DEBUG then print("<color=orange>" + text)
end function

error = function(text, shouldExit = true)
  text = "<color=red>" + text
  if shouldExit then exit(text)
  print(text)
end function

exitUsage = function()
  print("PTC [action]")
  print("Available actions:")
  exit("[register] [login] [mine] [transfer] [purchase] [delete]")
end function

generateShopKey = function(name)
  userDb = readUserDb()
  if not userDb.hasIndex(name) then error("User not found: " + name)
  return md5(SHOP_KEY_SALT + name + userDb[name].pass)
end function

generateComputerColor = function()
  hash = md5(COMPUTER_COLOR_SALT + get_router.public_ip)
  return hash[:6]
end function

printTimeRemainingBar = function(timeRemaining, waitTime)
  if typeof(timeRemaining) != "number" then return print("[###################################]==[ ?s ]")
  BAR_LEN = 35
  percentWaited = ((waitTime - timeRemaining) / waitTime)
  numDashes = floor(percentWaited * BAR_LEN)
  bar = ("#" * (BAR_LEN - numDashes)) + ("-" * numDashes)
  print("[" + bar + "]==[ " + timeRemaining + "s ]")
end function

isAlphaNumeric = function(text)
  for char in text.values
    num = code(char)
    if num < 48 then return false
    if num > 57 and num < 65 then return false
    if num > 90 and num < 97 then return false
    if num > 122 then return false
  end for
  return true
end function

addSign = function(num)
  if num > 0 then return "+" + num
  return num
end function

verifyUserMachine = function()
  if not user_bank_number then return false
  if not user_mail_address then return false
  return true
end function

getTime = function(dateStr)
  dateTime = dateStr.split(" ")
  dateParts = dateTime[0].split("-")
  timeParts = dateTime[1].split(":")

  years = dateParts[2].to_int - 1990
  months = dateParts[1].to_int - 1
  days = dateParts[0].to_int - 1
  hours = timeParts[0].to_int
  minutes = timeParts[1].to_int

  gameMinutes = minutes + (hours * 60) + (days * 24 * 60) + (months * 30 * 24 * 60) + (years * 12 * 30 * 24 * 60)

  // 1 game minute = 4 real seconds
  return gameMinutes * 4
end function

readUserDb = function()
  // name:pass:balance:last_transaction:email
  file = SERVER_SHELL.host_computer.File(USER_DB_PATH)

  users = {}

  for line in file.get_content.split(DB_ROW_SPLIT)
    parts = line.split(DB_COL_SPLIT)
    if parts.len != 5 then continue
    users[parts[0]] = { "name": parts[0], "pass": parts[1], "balance": parts[2].to_int, "lastTransaction": parts[3].to_int, "email": parts[4] }
  end for

  return users // { "name": { "name": "name", "pass": "hash", "balance": 0, "lastTransaction": 0, "email": "hash" } }
end function

readMiningDb = function()
  // ip:name:time
  file = SERVER_SHELL.host_computer.File(MINING_DB_PATH)
  entries = []

  for line in file.get_content.split(DB_ROW_SPLIT)
    parts = line.split(DB_COL_SPLIT)
    if parts.len != 3 then continue
    entries.push({ "ip": parts[0], "name": parts[1], "time": parts[2] })
  end for

  return entries // [{ "ip": "ip", "name": "username", "time": "timestamp" }]
end function

login = function(args)
  name = args.pull
  pass = args.pull
  users = readUserDb()
  showVerification = false

  // Get username if not provided
  if not name or name == "user_input_name" then name = user_input("Username: ")
  if not users.hasIndex(name) then error("Invalid username")

  // Get pass and show verification if not provided
  if not pass or pass == "user_input_pass" then
    color = "#" + generateComputerColor()
    print("Verifying authenticity of PTC by your computer's color: <mark=" + color + "><color=" + color + ">######")
    print("Current balance: " + users[name].balance)
    print("Last transaction: " + addSign(users[name].lastTransaction))
    pass = user_input("Password: ", true)
  end if

  // Verify hash matches
  hashedPass = md5(PASS_SALT + pass)
  user = users[name]
  if user.pass != hashedPass then error("Invalid password")

  // Add name to obj
  user.name = name
  return user
end function

connectToServer = function()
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

  connect = function()
    password = SERVER_PASS_BASE + hmac(current_date + SERVER_HMAC_SECRET)
    return get_shell.connect_service(SERVER_IP, 22, "root", password)
  end function
  
  print("Connecting to server")
  // Retry 1 time if first connection fails (due to OTP SSH encryption)
  server = connect()
  if not server then
    server = connect()
    if not server then error("Could not connect to server")
  end if

  globals.SERVER_SHELL = server

  SERVER_SHELL.host_computer.touch(parent_path(USER_DB_PATH), USER_DB_PATH.split("/")[-1])
  SERVER_SHELL.host_computer.touch(parent_path(MINING_DB_PATH), MINING_DB_PATH.split("/")[-1])

  // TODO: Check for updates
end function

doIntegrityChecks = function()
  // Used to only allow 1 instance to run on a machine
  if program_path.split("/")[-1] != "PTC" then exit
end function

initialize = function()
  if params[0] == "mine" then
    globals.CRYPTO = include_lib(current_path + "/crypto.so")
    if not CRYPTO then globals.CRYPTO = include_lib("/lib/crypto.so")
    if not CRYPTO then error("Crypto.so not found in /lib or current path")
  end if
  doIntegrityChecks()
  connectToServer()
end function

updateWebsite = function(userDbContent)
  website = SERVER_SHELL.host_computer.File("/Public/htdocs/website.html")
  userDbContent = userDbContent.replace(DB_ROW_SPLIT, "|") // single line string easier

  websiteContent = website.get_content

  // replace between INSERTSTART and INSERTEND
  // //INSERT-START
  // const userDb = 'user::pass::bal::last::email|Pot::pass::10::-1::email';
  // //INSERT-END
  START_BLOCK = "//INSERT-START"
  END_BLOCK = "//INSERT-END"
  before = websiteContent.split(START_BLOCK)[0]
  after = websiteContent.split(END_BLOCK)[1]
  usersString = "const userDb = '" + userDbContent + "';"
  website.set_content(before + START_BLOCK + "\n" + usersString + "\n" + END_BLOCK + after)
end function


COMMANDS = {}

// []
COMMANDS.register = function(_)
  if not verifyUserMachine() then error("Can only register on home computer")

  // Make sure email hash does not match any users
  users = readUserDb()
  hashedEmail = md5(EMAIL_SALT + user_mail_address)
  for user in users.values
    if user.email == hashedEmail then error("Only 1 account per player allowed")
  end for
  
  // Get valid name from user
  name = user_input("Name: ")
  if not isAlphaNumeric(name) then error("Name must be alphanumeric")
  if name.len > 12 then error("Name must be 12 characters or less")
  users = readUserDb() // Re-read, could change before user_input completes
  if users.hasIndex(name) then error("Name already taken")

  // Get password from user and hash it
  pass = user_input("Password: ", true)
  verifyPass = user_input("Verify password: ", true)
  if pass != verifyPass then error("Passwords do not match")
  hashedPass = md5(PASS_SALT + pass)

  // Insert user into db
  entry = [name, hashedPass, 0, 0, hashedEmail].join(DB_COL_SPLIT)
  db = SERVER_SHELL.host_computer.File(USER_DB_PATH)
  newContent = db.get_content + DB_ROW_SPLIT + entry
  db.set_content(newContent)
  updateWebsite(newContent)
  print("Account created")
end function

COMMANDS.delete = function(args)
  user = login(args)
  print("Ready to delete account")
  error("THIS ACTION CANNOT BE UNDONE", false)
  if user_input("Press Enter to confirm") != "" then exit("Account deletion aborted")

  userDbFile = SERVER_SHELL.host_computer.File(USER_DB_PATH)
  lines = userDbFile.get_content.split(DB_ROW_SPLIT)
  ix = lines.indexOf([user.name, user.pass, user.balance, user.lastTransaction, user.email].join(DB_COL_SPLIT))
  if ix != null then
    lines.remove(ix)
    newContent = lines.join(DB_ROW_SPLIT)
    userDbFile.set_content(newContent)
    updateWebsite(newContent)
  end if
  print("Account deleted")
end function

// [user, pass]
COMMANDS.login = function(args)
  user = login(args)

  print("Current balance: " + user.balance)
  print("Last transaction: " + addSign(user.lastTransaction))
  print("Secret shop key: " + generateShopKey(user.name))
end function

// [payee, pass, seller, price[, info:random:shop:md5(shopkey+seller+price+info+random+shop)]]
COMMANDS.transfer = function(args)
  // Login source account
  pUser = login(args)
  payee = pUser.name
  users = readUserDb()

  // Get destination account from user and verify it exists
  seller = args.pull
  if not seller then seller = user_input("Who you are paying: ")
  if not users.hasIndex(seller) then error("Seller not found")
  if payee == seller then error("You can't pay yourself")

  // Get amount and verify user has high enough balance
  amount = args.pull
  if not amount then amount = user_input("Amount to send: ")
  amount = amount.to_int
  if typeof(amount) != "number" or amount < 0 then error("Invalid transfer amount")
  if amount > users[payee].balance then error("Insufficient balance")

  // Perform transfer
  userDbFile = SERVER_SHELL.host_computer.File(USER_DB_PATH)
  sUser = users[seller]
  // name:pass:balance:last_transaction
  oldPayeeEntry = [payee, pUser.pass, pUser.balance, pUser.lastTransaction, pUser.email].join(DB_COL_SPLIT)
  newPayeeEntry = [payee, pUser.pass, pUser.balance - amount, amount * -1, pUser.email].join(DB_COL_SPLIT)
  oldSellerEntry = [seller, sUser.pass, sUser.balance, sUser.lastTransaction, sUser.email].join(DB_COL_SPLIT)
  newSellerEntry = [seller, sUser.pass, sUser.balance + amount, amount, sUser.email].join(DB_COL_SPLIT)

  userDbFile.set_content(userDbFile.get_content.replace(oldPayeeEntry, newPayeeEntry))
  userDbFile.set_content(userDbFile.get_content.replace(oldSellerEntry, newSellerEntry))
  updateWebsite(userDbFile.get_content)

  print("Transfer complete")
  print("Current balance: " + (pUser.balance - amount))

  // If more args, validate and return to calling script
  if not args then return
  extra = args.pull

  extra = extra.split(":")
  if extra.len != 4 then return
  info = extra.pull
  random = extra.pull
  shop = extra.pull
  key = extra.pull

  // Verify key matches
  if key != md5(generateShopKey(shop) + seller + amount + info + random + shop) then error("Security values do not match")

  // Call launch_path script with args
  //[taker]+[money]+[info]+[random]+[owner]+[key]
  print("Transfer complete, returning to program")
  wait(1)
  hash = md5(seller + amount + info + random + shop + generateShopKey(shop))
  exit(get_shell.launch(launch_path, [seller, amount, info, random, shop, hash].join(" ")))
end function

// [user, pass]
COMMANDS.mine = function(args)
  if not verifyUserMachine() then error("Can only mine on home computer")
  WAIT_INTERVAL = 10
  username = login(args).name
  numMining = -1
  waitSeconds = -1
  waitStart = time

  print("Mining rates depend on the number of miners")
  user_input("Press Enter to start mining")

  while true
    numMiningStr = numMining
    if numMiningStr < 0 then numMiningStr = "unknown"
    timeRemaining = "unknown"
    if waitSeconds > 0 then timeRemaining = waitSeconds - (time - waitStart)
    if typeof(timeRemaining) == "string" then
      // Do nothing
    else if timeRemaining < 0 then
      timeRemaining = 0
    else
      timeRemaining = ceil(timeRemaining)
    end if
    
    if not DEBUG then clear_screen
    debug("numMining: " + numMining)
    debug("waitSeconds: " + waitSeconds)
    debug("waitStart: " + waitStart)
    debug("current time: " + time)

    print("User: " + username)
    print("Current balance: " + readUserDb()[username].balance)
    print("People mining: " + numMiningStr)
    printTimeRemainingBar(timeRemaining, waitSeconds)

    minWait = WAIT_INTERVAL
    if typeof(timeRemaining) == "number" and timeRemaining < WAIT_INTERVAL then minWait = timeRemaining
    wait(minWait)

    machineIp = get_router.public_ip
    miningDb = readMiningDb()
    
    // Remove old entries (now - time > max_decipher_time)
    for miner in miningDb
      dbTime = getTime(miner.time)
      currentTime = getTime(current_date)

      if (currentTime - dbTime) > 60 then
        line = [miner.ip, miner.name, miner.time].join(DB_COL_SPLIT)
        dbFile = SERVER_SHELL.host_computer.File(MINING_DB_PATH)
        dbLines = dbFile.get_content.split(DB_ROW_SPLIT)
        ix = dbLines.indexOf(line)
        if ix != null then
          dbLines.remove(ix)
          dbFile.set_content(dbLines.join(DB_ROW_SPLIT))
          debug("Removed old miner entry: " + miner)
        end if
      end if
    end for

    // Re-read mining db to update
    miningDb = readMiningDb()
    
    // Verify user is only mining on this IP, and only 1 entry for this IP
    count = 0
    for miner in miningDb
      if miner.name == username then
        if miner.ip == machineIp then
          count = count + 1
        else
          error("Can only mine on 1 machine at a time")
        end if
        if count > 1 then error("Can only run once per machine")
      end if
    end for

    // Verify only 1 PTC is running on this machine
    count = 0
    for line in get_shell.host_computer.show_procs.split(char(10))
      if line.split(" ")[-1] == program_path.split("/")[-1] then count = count + 1
      if count > 1 then error("PTC can only run once per machine")
    end for

    // Update mining.db entry for this machine if one exists
    // At this point there _should_ only be 1 or 0 entries for this name
    updated = false
    for miner in miningDb
      dbTime = getTime(miner.time)
      currentTime = getTime(current_date)

      if miner.name == username then
        line = [miner.ip, miner.name, miner.time].join(DB_COL_SPLIT)
        dbFile = SERVER_SHELL.host_computer.File(MINING_DB_PATH)
        dbLines = dbFile.get_content.split(DB_ROW_SPLIT)
        ix = dbLines.indexOf(line)
        if ix != null then
          dbLines.remove(ix)
          dbLines.push([machineIp, username, current_date].join(DB_COL_SPLIT))
          dbFile.set_content(dbLines.join(DB_ROW_SPLIT))
          updated = true
          debug("Updated mining.db entry")
          break
        end if
      end if
    end for

    if not updated then
      dbFile = SERVER_SHELL.host_computer.File(MINING_DB_PATH)
      dbFile.set_content(dbFile.get_content + "\n" + [machineIp, username, current_date].join(DB_COL_SPLIT))
      debug("Added mining.db entry")
    end if

    // Update mining rate values, resetting `waitStart` if changed
    miningDb = readMiningDb()
    newNumMining = miningDb.len
    // If numMining had a valid value (not first loop),
    // and it changed, and it increased, restart waitStart
    if numMining > -1 and numMining != newNumMining and numMining > newNumMining then waitStart = time
    numMining = newNumMining
    waitSeconds = (numMining * 60)
    
    // If waited long enough, receive +1PTC
    if waitSeconds - (time - waitStart) < 0 then
      // Pretend to mine something
      if DEBUG then
        print("Deciphering for 3s...")
        wait(3)
      else
        CRYPTO.decipher("anything")
      end if
      
      // Update entry in users.db
      user = readUserDb()[username]
      oldEntry = [username, user.pass, user.balance, user.lastTransaction, user.email].join(DB_COL_SPLIT)
      newEntry = [username, user.pass, user.balance + 1, 1, user.email].join(DB_COL_SPLIT)

      userDb = SERVER_SHELL.host_computer.File(USER_DB_PATH)
      userDbLines = userDb.get_content.split(DB_ROW_SPLIT)
      ix = userDbLines.indexOf(oldEntry)
      if ix != null then
        userDbLines.remove(ix)
        userDbLines.push(newEntry)
        newContent = userDbLines.join(DB_ROW_SPLIT)
        userDb.set_content(newContent)
        updateWebsite(newContent)
      end if

      print("+1 PTC")
      wait(2)
      waitStart = time
    end if
  end while
end function

COMMANDS.purchase = function(args)
  username = login(args).name
  print("Login success, ready to purchase PTC with BTC")
  print("<color=orange>Note: This is a one way transaction, PTC to BTC is not supported")
  print("Current rate: 1BTC = 1PTC")
  
  amount = user_input("Amount to purchase: ").to_int
  if amount < 1 then error("Invalid amount")

  // Launch BTC to transfer to BTC_USERNAME
  Random = str(rnd()) //Creates a random string for added security, you can use other methods to create this string but it needs to be at least 15 characters long
	if not get_shell.host_computer.File(home_dir+"/BTC") then error(home_dir+"/BTC missing. Download the BTC client from the official BTC website") //Checks if the BTC client can be found on the computer
	//BTC: [action] [payee] [pass] [seller] [price] [info:random:shop:md5(key+seller+price+info+random+shop)]
	//Launches the BTC with the information needed for a transaction
  print("Launching BTC")
	exit(get_shell.launch(home_dir+"/BTC", "transfer client_user_input_username client_user_input_password "+BTC_USERNAME+" "+amount+" "+username+":"+Random+":"+BTC_USERNAME+":"+md5(BTC_SHOP_KEY+BTC_USERNAME+amount+username+Random+BTC_USERNAME)))
end function

COMMANDS.complete_purchase = function(args)
  if args.len != 6 then exitUsage()
  if args[5] != md5(args[0] + args[1] + args[2] + args[3] + args[4] + BTC_SHOP_KEY) then error("Security values do not match")

  amount = args[1].to_int
  username = args[2]

  // Add amount to users balance
  users = readUserDb()
  user = users[username]
  userDbFile = SERVER_SHELL.host_computer.File(USER_DB_PATH)

  oldEntry = [username, user.pass, user.balance, user.lastTransaction].join(DB_COL_SPLIT)
  newEntry = [username, user.pass, user.balance + amount, amount].join(DB_COL_SPLIT)

  newContent = userDbFile.get_content.replace(oldEntry, newEntry)
  userDbFile.set_content(newContent)
  updateWebsite(newContent)
  print("Purchase complete")
  print("Current balance: " + (user.balance + amount))
end function

COMMANDS.admin = function(_)
  // if not DEBUG then exitUsage()
  user_input("Hit Enter to launch terminal")
  SERVER_SHELL.start_terminal
end function


if not params then exitUsage()
debug("PTC params: " + params)
if ["-v", "--version"].indexOf(params[0]) != null then exit("v" + VERSION)
initialize()

action = params.pull

if COMMANDS.hasIndex(action) then
  fn = @COMMANDS[action]
  fn(params)
else if params.len == 5 then
  // Try continuing BTC-PTC purchase, action is not actually action in this case
  // [action] [payee] [pass] [seller] [price] [info:random:shop:md5(key+seller+price+info+random+shop)]
  COMMANDS.complete_purchase([action] + params)
else
  exitUsage()
end if
