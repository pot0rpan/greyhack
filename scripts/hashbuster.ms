exitUsage = function()
  tab = "<b>  </b>"
  print("Hashbuster - find valid passwords")
  print("Usage: hashbuster [options]")
  print(tab + "-p [password] - Password to check")
  print(tab + "-w [wordlist] - Wordlist to check")
  print(tab + "-o [outfile]  - Write matches to file")
  exit(tab + "-s [n]        - Skip to word n of wordlist")
end function

hasParam = function(p)
  return params.indexOf(p) != null
end function

getParam = function(p)
  ix = params.indexOf(p)
  if ix == null or not params.hasIndex(ix + 1) then exitUsage
  return params[ix + 1]
end function

// -------------------------------------------
if not params or params.len % 2 then exitUsage
crypto = include_lib("/lib/crypto.so")
if not crypto then exit("Crypto.so not found")

words = []
if hasParam("-p") then
  words.push(getParam("-p"))
else
  wordlistFile = get_shell.host_computer.File(getParam("-w"))
  if not wordlistFile then exit("Wordlist not found")
  words = wordlistFile.get_content.split("\n")
end if

outFile = null
if hasParam("-o") then
  outFilePath = getParam("-o")
  outFileName = outFilePath.split("/")[-1]
  outFileDir = outFilePath.split("/")[:-1].join("/")
  if outFileDir.indexOf("/") != 0 then outFileDir = current_path + "/" + outFileDir
  get_shell.host_computer.touch(outFileDir, outFileName)
  outFile = get_shell.host_computer.File(outFilePath)
  if not outFile then exit("Could not create output file")
end if

numWords = words.len
found = []
start = time
startIndex = 0

if hasParam("-s") then
  skipNum = getParam("-s").to_int
  if typeof(skipNum) == "number" then
    if not words.hasIndex(skipNum) then exit("Skip index out of range")
    startIndex = skipNum
  else
    exitUsage
  end if
end if

i = startIndex
while i < numWords
  word = words[i]
  print("[" + (i + 1) + "/" + numWords + "]: " + word)
  if outFile and outFile.get_content.split("\n").indexOf(word) != null then
    print("Continuing to next word, already in output file")
    i = i + 1
    continue
  end if
  enc = md5(word)
  print("<b> </b>")
  dec = crypto.decipher(enc)
  clear_screen
  if dec == word then
    found.push(word)
    if outFile then outFile.set_content((outFile.get_content.split("\n") + [word]).join("\n"))
  end if

  if found then
    print("== Successes ==")
    print(found.join("\n"))
    print("===============")
    print(found.len + " matches found")
  end if
  i = i + 1
end while

o = "Tried " + (numWords - startIndex) + " words in " + round(time - start) + " seconds"
print("=" * o.len)
print(o)
print("Found " + found.len + " valid passwords")