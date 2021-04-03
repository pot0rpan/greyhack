if params.len < 2 then
  print("Usage: sed [options] [replacer] file")
  exit("<b> </b> -i  - Edit file in place")
end if

filePath = params.pop
replacer = params.pop

if replacer[0] != "s" then exit("Invalid syntax")

delimeter = replacer[1]

split = replacer[2:].split(delimeter)
if split.len != 3 then exit("Invalid syntax")

file = get_shell.host_computer.File(filePath)
if not file then exit("File not found")

replaced = null
if split[2] == "g" then
  replaced = file.get_content.replace(split[0], split[1])
else
  content = file.get_content
  ix = content.indexOf(split[0])
  len = split[0].len
  replaced = content[:ix] + split[1] + content[ix + len:]
end if

if params.indexOf("-i") != null then
  file.set_content(replaced)
else
  print(replaced)
end if
