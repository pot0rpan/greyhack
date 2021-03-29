
// After hacking NPC, add creds here and libraries should be accessible via ssh/ftp.
// Can also add additional servers and paths, like your backup server

SERVERS = {}
SERVERS["1.1.1.1"] = { "user": "root", "pass": "password", "port": 22, "service": "ssh" }
SERVERS["2.2.2.2"] = { "user": "root", "pass": "password", "port": 21, "service": "ftp" }

// `apt-get install libssh.so` will search FILES for a match
// `server` refers to the SERVER where the file is available
// `dir` refers to the location of the file on the server
// `localDir` (optional) refers to the location to download to, default same as `dir`
FILES = {}
FILES["libssh.so"] = { "server": "1.1.1.1", "dir": "/lib" }
FILES["libftp.so"] = { "server": "1.1.1.1", "dir": "/lib" }
FILES["libhttp.so"] = { "server": "1.1.1.1", "dir": "/lib" }
FILES["libsmtp.so"] = { "server": "1.1.1.1", "dir": "/lib" }
FILES["crypto.so"] = { "server": "2.2.2.2", "dir": "/lib" }
FILES["metaxploit.so"] = { "server": "2.2.2.2", "dir": "/lib" }
// This would allow downloading myprogram from 3.3.3.3/root to /bin
// FILES["myprogram"] = { "server": "3.3.3.3", "dir": "/root", "localDir": "/bin" }


connectToServer = function(creds)
  return get_shell.connect_service(creds.ip, creds.port, creds.user, creds.pass, creds.service)
end function

install = function(fileNames = [])
  if not fileNames then return print("No files provided")
  start = time
  count = 0
  serversNeeded = {}
  filesNeeded = {}

  for name in fileNames
    // Make sure file is known
    if not FILES.hasIndex(name) then return print("Unknown file: " + name)

    // Make sure server exists
    file = FILES[name]
    if not SERVERS.hasIndex(file.server) then return print("Unknown server for: " + name)

    // Copy data objects to *Needed maps
    if not filesNeeded.hasIndex(name) then filesNeeded[name] = file
    if not serversNeeded.hasIndex(file.server) then serversNeeded[file.server] = SERVERS[file.server]
  end for

  // Connect to servers
  for ip in serversNeeded.indexes
    creds = serversNeeded[ip]
    serverShell = connectToServer(creds)
    if not serverShell then return print("Could not connect to server: " + ip)
    print("Connected to server: " + ip)
    creds.shell = serverShell
  end for

  // Download files
  for fileName in filesNeeded.indexes
    fileData = filesNeeded[fileName]
    serverShell = serversNeeded[fileData.server].shell
    serverFile = server.host_computer.File(fileData.dir + "/" + fileName)
    if not serverFile then
      print("File not found on server: " + fileName)
      continue
    end if

    localDir = fileData.dir
    if fileData.hasIndex("localDir") then localDir = fileData.localDir

    res = null
    if serverShell.hasIndex("scp") then
      res = serverShell.scp(serverFile.path, localDir, get_shell)
    else // ftp
      res = serverShell.put(serverFile.path, localDir, get_shell)
    end if

    if res == 1 then
      print("Downloaded " + fileName + " to " + localDir)
      count = count + 1
    else
      print("Could not download " + fileName + ": " + res)
    end if
  end for
  print("Downloaded " + count + " files in " + round(time, 2) + " seconds")
end function


usage = "Usage: apt install [file[, file ...]]"
if not params then exit(usage)
action = params[0]

if action == "install" then
  install(params[1:])
else
  exit(usage)
end if
