loadFile = function(path)
  absPath = path
  parentPath = parent_path(absPath)
  if path[0] != "/" then
    absPath = current_path + "/" + path
    parentPath = parent_path(absPath)
  end if
  fileName = absPath.split("/")[-1]
  get_shell.host_computer.touch(parentPath, fileName)
  file = get_shell.host_computer.File(path)

  if not file then exit("File not found")
  if file.is_folder then exit("File is a directory")
  if file.is_binary then exit("File is binary")

  return file
end function

formatNumber = function(num)
  s = str(num).values
  s.reverse
  stack = []
  i = 0
  while i < s.len
    if i and not i % 3 then stack.push(",")
    stack.push(s[i])
    i = i + 1
  end while
  stack.reverse
  return stack.join("")
end function

printFile = function()
  numLines = LINES.len
  padLen = 3 + str(numLines - 1).len
  i = 0
  while i < numLines
    num = "[" + i + "] "
    num = num + (" " * (padLen - num.len))
    lStart = "<color=#4488ff>~</color>"
    lEnd = "<color=#4488ff>$"
    print(num + lStart + LINES[i] + lEnd)
    i = i + 1
  end while
end function

printSummary = function()
  numLines = LINES.len
  nLines = formatNumber(numLines)
  nChars = formatNumber(LINES.join("\n").len)
  print("""" + FILE.name + """ " + nLines + "L, " + nChars + "C")
end function

toggle = function(bool)
  if bool then return false
  return true
end function

printMessages = function()
  if not globals.MESSAGES then print("<b> </b>")
  for msg in globals.MESSAGES
    print("<color=white><mark=#ff000050>" + msg)
  end for
  globals.MESSAGES = []
end function

printMenu = function(commands)
  commList = []
  for comm in commands
    if SHOW_FULL_MENUS then
      commList.push(comm.key + "-" + comm.value)
    else
      commList.push(comm.key)
    end if
  end for
  joiner = "  "
  if SHOW_FULL_MENUS then joiner = "   "
  print("\n<b>" + commList.join(joiner))
  printMessages
  printSummary
end function

getInput = function(text = "")
  prompt = "<b><color=#4488ff>$</color>"
  if text then return user_input(text + " " + prompt)
  return user_input(prompt)
end function

editFile = function(lineNum)
  if not LINES.hasIndex(input.to_int) then return false
  opts = {}
  opts.o = "Overwrite"
  opts.a = "Append"
  opts.p = "Insert above"
  opts.n = "Insert below"
  opts.d = "Delete"

  clear_screen
  printFile
  printMenu(opts)
  input = getInput("L" + lineNum)

  if input == "o" then
    LINES[lineNum] = getInput
  else if input == "a" then
    LINES[lineNum] = LINES[lineNum] + getInput
  else if input == "p" then
    globals.LINES = LINES[:lineNum] + [getInput] + LINES[lineNum:]
  else if input == "n" then
    globals.LINES = LINES[:lineNum + 1] + [getInput] + LINES[lineNum + 1:]
  else if input == "d" then
    globals.LINES = LINES[:lineNum] + LINES[lineNum + 1:]
  else
    return false
  end if

  return true
end function

run = function()
  commands = {}
  commands[":q"]  = "Quit"
  commands[":w"]   = "Write out"
  commands["N"]   = "Edit line N"
  commands[":m"]   = "Collapse menus"
  // commands["/"]   = "Find"

  isDirty = false

  while true
    clear_screen
    printFile
    printMenu(commands)
    input = getInput
    if not input then continue

    if input == ":q" then
      if isDirty then
        globals.MESSAGES.push("No write since last change (add ! to override)")
      else
        exit
      end if
    else if input == ":q!" then
      exit
    else if input == ":w" then
      FILE.set_content(LINES.join("\n"))
      isDirty = false
    else if input == ":wq" then
      FILE.set_content(LINES.join("\n"))
      exit
    else if typeof(input.to_int) == "number" then
      if editFile(input.to_int) then isDirty = true
    else if input == ":m" then
      globals.SHOW_FULL_MENUS = toggle(SHOW_FULL_MENUS)
    end if
  end while
end function


if not params then exit("Usage: pi <file>")

SHOW_FULL_MENUS = true
MESSAGES = []
FILE = loadFile(params[0])
LINES = FILE.get_content.split("\n")

run