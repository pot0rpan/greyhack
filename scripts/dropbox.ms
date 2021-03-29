showFiles = function(server)
  for file in server.host_computer.File(SERVER_FILE_PATH).get_files
    print(file.name)
  end for
end function

uploadFile = function(server)
  path = user_input("Absolute file path > ")
  localFile = get_shell.host_computer.File(path)
  if not localFile then return print("File not found")
  if localFile.is_folder then return print("Folder upload not supported")

  if server.host_computer.File(SERVER_FILE_PATH + "/" + path.split("/")[-1]) then
    print("File already exists on server")
  end if

  localFile.chmod("u-wrx")
  localFile.chmod("g-wrx")
  localFile.chmod("o-wrx")
  localFile.set_owner("root")
  localFile.set_group("root")

  if localFile.permissions != "----------" then print("Privelege race success")

  result = get_shell.scp(path, SERVER_FILE_PATH, server)
  if result == 1 then
    print("File uploaded")
  else
    print("Error: " + result)
  end if
end function

downloadFile = function(server)
  fileName = user_input("File name > ")
  serverFile = server.host_computer.File(SERVER_FILE_PATH + "/" + fileName)
  if not serverFile then return print("File not found")
  result = server.scp(serverFile.path, current_path, get_shell)
  if result == 1 then
    print("File downloaded to " + current_path)
  else
    print("Error: " + result)
  end if
end function


SERVER_IP = "1.1.1.1"
SERVER_USER = "root"
SERVER_PASS = "pass"
SERVER_FILE_PATH = "/root/Downloads"

if active_user != "root" then exit("Please run as root") // Make sure perms can be removed on upload
server = get_shell.connect_service(SERVER_IP, 21, SERVER_USER, SERVER_PASS, "ftp")
if not server then exit("Could not connect, server may be compromised")

print("[1] View files\n[2] Upload\n[3] Download")
input = user_input("> ").to_int

if input == 1 then
  showFiles(server)
else if input == 2 then
  uploadFile(server)
else if input == 3 then
  downloadFile(server)
end if


// POC to bypass chmod before upload
// Constantly replace perms to make readable by guest
// If server has a guest shell, gg
uplFile = get_shell.host_computer.File("/root/test")

while 1
  uplFile.chmod("o+wrx")
end while