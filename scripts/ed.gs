// https://www.howtoforge.com/linux-ed-command/

STATE = "IDLE"  // IDLE | INSERT
BUFFER = []     // Lines of text, either empty or prepended with OUT_FILE contents when loaded
OUT_FILE = null  // Will be param like `ed file.txt` or supplied at write like `w file.txt`
IS_DIRTY = false // Used to warn user file not saved on quit
CURRENT_LINE_NUM = 1

if params then
  OUT_FILE = get_shell.host_computer.File(params[0])
  // TODO: Create a new file if it does not exist
  if not OUT_FILE then exit("ed: file " + params[0] + " not found")
  fileSize = OUT_FILE.get_content.len
  if fileSize > 0 then print(fileSize)
end if

while true
  input = user_input

  if STATE == "IDLE" then
    if input == "a" then
      // Start "INSERT" mode
      STATE = "INSERT"
      BUFFER = []
      if OUT_FILE then
        fileContent = OUT_FILE.get_content
        if fileContent.len then print(fileContent.len)
        BUFFER = fileContent.split("\n") + BUFFER
      end if

    else if (input == "w" and OUT_FILE) or (input.indexOf("w") == 0 and input.split(" ").len == 2 and not OUT_FILE) then
      // Write BUFFER to file
      writeContent = BUFFER.join("\n")
      if input == "w" then
        // File known already
        OUT_FILE.set_content(writeContent)
      else
        // File not known, supplied like `w file.txt`
        fileName = input.split(" ")[1]
        get_shell.host_computer.touch(current_path, fileName)
        OUT_FILE = get_shell.host_computer.File(current_path + "/" + fileName)
        OUT_FILE.set_content(writeContent)
      end if
      IS_DIRTY = false
      print(writeContent.len)

    else if input == "q" or input == "q!" then
      if IS_DIRTY and input == "q" then
        print("! File has unsaved changes, use `q!` to force quit")
      else
        exit
      end if

    else if input == "p" then
      // Print current line
      if BUFFER then print(BUFFER[CURRENT_LINE_NUM - 1])
    
    else if input == "n" then
      // Print current line with line num
      if BUFFER.hasIndex(CURRENT_LINE_NUM - 1) then
        print(CURRENT_LINE_NUM + "    " + BUFFER[CURRENT_LINE_NUM - 1])
      else
        print(CURRENT_LINE_NUM) // Should be 1
      end if

    else if typeof(input.to_int) == "number" then
      // Move CURRENT_LINE_NUM
      newLineNum = input.to_int
      if BUFFER.hasIndex(newLineNum - 1) then CURRENT_LINE_NUM = newLineNum
      print(CURRENT_LINE_NUM + "    " + BUFFER[CURRENT_LINE_NUM - 1])

    else if input == "c" then
      newLineContent = user_input
      if BUFFER then
        BUFFER[CURRENT_LINE_NUM - 1] = CURRENT_LINE_NUM
    end if

  else if STATE == "INSERT" then
    if input == "." then
      // Stop "INSERT" mode
      STATE = "IDLE"
    else
      // Add the typed line to BUFFER
      BUFFER.push(input)
      CURRENT_LINE_NUM = CURRENT_LINE_NUM + 1
      IS_DIRTY = true
    end if
  end if
end while
