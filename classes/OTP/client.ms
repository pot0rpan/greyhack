TOTP = {}
TOTP.CODE_LENGTH = 6
TOTP.INTERVAL = 60 * 5 // Default to 5 game minutes (20 IRL seconds)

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
    codes.push(code(hmac[i]) % 10)
    i = i + 1
  end while

  return codes.join("")
end function

TOTP.validate = function(inputCode, seed)
  return inputCode == self.generate(seed)
end function

TOTP.format = function(otp, sep = " ")
  split = floor(otp.len / 2)
  return otp[:split] + sep + otp[split:]
end function

// ----------------------------------------------

init = function()
  if active_user != "root" then exit("Run as root so accounts file can be secured")
  comp = get_shell.host_computer
  comp.touch(SAVE_PATH, "otp")

  file = comp.File(SAVE_PATH + "/otp")
  file.chmod("u-wrx")
  file.chmod("g-wrx")
  file.chmod("o-wrx")
  file.set_owner("root")
  file.set_group("root")
end function

// Read in as array of { name: "",seed: "" }[]
getSavedAccounts = function()
  accFile = get_shell.host_computer.File(SAVE_PATH + "/otp")
  accounts = []
  for line in accFile.get_content.split("\n")
    split = line.trim.split(":")
    if split.len == 2 then accounts.push({ "name": split[0], "seed": split[1] })
  end for
  return accounts
end function

printCodes = function(accounts)
  colors = ["white","red","green"]
  names = []
  lastCodes = []
  colorIx = 0

  for acc in accounts
    names.push(acc.name)
  end for

  while 1
    codes = []
    for acc in accounts
      codes.push(TOTP.format(TOTP.generate(acc.seed), "-"))
    end for

    // Only print if codes change
    if lastCodes.join("") != codes.join("") then
      zws = char(8203)
      lines = []

      for i in range(0, accounts.len - 1)
        lines.push("<b>" + names[i].replace(" ", zws) + " " + codes[i])
      end for

      clear_screen
      color = colors[colorIx % colors.len]
      print("<align=center><b><color=" + color + ">== OTP CODES ==\n")

      for line in format_columns(lines.join("\n")).split("\n")
        print("<align=center>" + line.replace(zws, " "))
      end for

      colorIx = colorIx + 1
    end if

    lastCodes = codes
    wait
  end while
end function

addNewAccount = function()
  name = user_input("Account name >")
  seed = user_input("Account seed >")

  if not name.len or not seed.len then return

  accFile = get_shell.host_computer.File(SAVE_PATH + "/otp")
  if accFile.get_content == "" then
    accFile.set_content(name + ":" + seed)
  else
    accFile.set_content(accFile.get_content + "\n" + name + ":" + seed)
  end if
end function


SAVE_PATH = "/etc"
init

if params.len then
  if ["help","-h","--help"].indexOf(params[0].lower) != null then
    exit("Usage: otp [add]")
  else if params[0].lower == "add" then
    addNewAccount
  end if
end if
accounts = getSavedAccounts

if not accounts.len then exit("No accounts found, run <b>otp add</b> to add one.")

printCodes(accounts)
