ROOT_DIR = "/root"
BOTS_DIR = "bots"

getBots = function()
  ipsPath = ROOT_DIR + "/" + BOTS_DIR
  bots = []

  ipsDir = get_shell.host_computer.File(ipsPath)
  if not ipsDir then exit("Could not find " + ipsPath)

  for file in ipsDir.get_files
    lines = file.content.split("\n")
    // First line should be: LAST_DATE[::ROOT_PASS]
    info = lines[0].split("::")

    // { ip, rootPass, currentCommand, lastActiveDate }
    bot = {}
    bot.ip = file.name
    bot.rootPass = null
    bot.currentCommand = null
    bot.lastActiveDate = info[0].replace(" ", "_")
    if info.len > 1 then bot.rootPass = info[1]

    // Second lines and after are the current unexecuted command
    if lines.len > 1 then
      bot.currentCommand = lines[1:].join("\n")
    end if
    bots.push(bot)
  end for

  // Most recently active at top
  bots.sort("lastActiveDate").reverse
  return bots
end function

printBots = function(bots)
  out = ["ID LAST_ACTIVE IP ROOT_PASS COMMAND_PENDING"]
  i = 1
  for bot in bots
    o = "[" + i + "] " + bot.lastActiveDate + " " + bot.ip + " "
    rootPass = "?"
    commandPending = "NO"
    if bot.rootPass then rootPass = bot.rootPass
    if bot.currentCommand then commandPending = "YES"
    out.push(o + rootPass + " " + commandPending)
    i = i + 1
  end for
  print(format_columns(out.join("\n")))
end function

commandBot = function(bot, commandStr)
  botFile = get_shell.host_computer.File(ROOT_DIR + "/bots/" + bot.ip)
  content = botFile.content.split("\n")[0]
  if commandStr then content = content + "\n" + commandStr
  botFile.set_content(content)
end function

commandBots = function(bots, commandStr)
  for bot in bots
    commandBot(bot, commandStr)
  end for
end function

lockdownFile = function(file)
  file.set_owner("root")
  file.chmod("u-wrx")
  file.chmod("g-wrx")
  file.chmod("o-wrx")
end function


if active_user != "root" then exit("Root only")
// Make this program root only
thisProgram = get_shell.host_computer.File(program_path)
lockdownFile(thisProgram)

while 1
  bots = getBots
  if not bots or not bots.len then exit("No bots have connected yet")
  printBots(bots)
  print("\n" + bots.len + " bots ready to command")
  print("[1] Command  [2] Stop\n ")
  input = user_input("At your service >")

  if input == "1" then
    // Command
    print("Commands are to be written outside the terminal,")
    print("HOST and SERVER shells are injected as variables for use")
    commandPath = user_input("Enter path to command file once written >")
    commandFile = get_shell.host_computer.File(commandPath)
    if commandFile then
      lockdownFile(commandFile)
      if commandFile.content.len then
        botId = user_input("Bot ID or blank for all >").trim
        if botId.len and typeof(botId.to_int) == "number" and bots.hasIndex(botId.to_int - 1) then
          commandBot(bots[botId.to_int - 1], commandFile.content)
        else
          commandBots(bots, commandFile.content)
        end if
      else
        print("File is empty")
      end if
    else
      print("Could not load file")
    end if
  else if input == "2" then
    // Stop
    botId = user_input("Bot ID or blank for all >").trim
    if botId.len and typeof(botId.to_int) == "number" and bots.hasIndex(botId.to_int - 1) then
      commandBot(bots[botId.to_int - 1])
    else
      commandBots(bots)
    end if
  end if
end while
