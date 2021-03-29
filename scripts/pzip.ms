UNZIP_CODE = "
if __PASSWORD and user_input(""Password: "", true) != __PASSWORD then exit(""Incorrect password"")

cwd = parent_path(program_path)
unzippedName = program_path.split(""/"")[-1].split(""."")[:-1].join(""."")
get_shell.host_computer.touch(cwd, unzippedName)

unzippedFile = get_shell.host_computer.File(cwd + ""/"" + unzippedName)
unzippedFile.set_content(__CONTENT)

get_shell.host_computer.File(program_path).delete
print(""Unzipped to "" + cwd + ""/"" + unzippedName)
"

zip = function(file, password = "")
  zipContent = "__CONTENT = """ + file.get_content.replace("""","""""") + """"
  passwordContent = "\n__PASSWORD = """ + password + """"
  fileContent = zipContent + passwordContent + UNZIP_CODE
  
  if fileContent.len > 80000 then exit("File too large")

  get_shell.host_computer.touch(parent_path(file.path), file.name + ".pzip.src")
  zipSrc = get_shell.host_computer.File(parent_path(file.path) + "/" + file.name + ".pzip.src")

  zipSrc.set_content(fileContent)
  get_shell.build(zipSrc.path, parent_path(zipSrc.path))
  zipSrc.set_content("")
  zipSrc.delete
  file.delete
  print("Zipped to " + file.path + ".pzip")
end function

unzip = function(file)
  get_shell.launch(file.path)
end function


if not params or ["-h", "--help", "help"].indexOf(params[0]) != null then
  print("Usage: pzip [-d] file")
  exit("Password protect text files in-place")
end if

if active_user != "root" then exit("Please run as root")
if launch_path.split("/")[-1] == "sudo" then exit("Please run as root, not sudo")

file = get_shell.host_computer.File(params[-1])
if not file then exit("File not found: " + params[-1])
if file.is_folder then exit("Directories not supported")

if params[0] == "-d" then
  unzip(file)
else
  if file.is_binary then exit("File must be a text file")
  password = user_input("Password or leave blank: ", true)
  zip(file, password)
end if
