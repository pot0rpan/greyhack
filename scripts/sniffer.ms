includes = function(string, query)
  return string.indexOf(query) != null
end function

loadLibrary = function(libFileName)
	paths = [current_path, "/home/guest", "/lib"]
	for p in paths
		lib = include_lib(p + "/" + libFileName)
		if lib then return lib
	end for
	exit("Could not find library: " + libFileName)
end function

formatConnection = function(conn)
  encrypted = "clear"
  if conn.encrypted then encrypted = "encrypted"
  return [conn.time.replace(" ", "@"), conn.source, conn.user + "@" + conn.pass, conn.destination, conn.port, encrypted].join(" ")
end function

printConnections = function(connections)
  lines = ["TIMESTAMP SOURCE LOGIN DESTINATION PORT TYPE"]

  for conn in connections
    lines.push(formatConnection(conn))
  end for
  print(format_columns(lines.join("\n")))
end function

parseOutput = function(output)
  connection = { "time": current_date, "encrypted": false }
  for line in result.split("\n")[2:]
    split = line.split("</b>")
    if includes(split[0], "Source") then
      connection.source = split[1].trim
    else if includes(split[0], "Destination") then
      connection.destination = split[1].trim
    else if includes(split[0], "Protocol") then
      connection.port = split[1].trim.to_int
    else if includes(split[0], "USER") then
      connection.user = split[1].trim
    else if includes(split[0], "PASSWORD") then
      connection.pass = split[1].trim
      if includes(split[0], "encrypted") then connection.encrypted = true
    end if
  end for
  if connection.indexes.len != 7 then return null
  return connection
end function

sniff = function()
  result = META.sniffer(true)
  conn = parseOutput(result)
  if not conn then exit(result)

  connFile = COMP.File(current_path + "/sniffs/connections.txt")
  connFile.set_content(connFile.get_content + formatConnection(conn) + "\n")

  encodeName = conn.destination + ".src"
  encodeFile = COMP.File(current_path + "/encode.src")
  if encodeFile then
    encodeFile.move(current_path + "/sniffs", encodeName)
  end if

  return conn
end function

init = function()
  COMP.create_folder(current_path, "sniffs")
  COMP.touch(current_path + "/sniffs", "connections.txt")
  connFile = COMP.File(current_path + "/sniffs/connections.txt")
  if connFile.get_content == "" then connFile.set_content("TIMESTAMP SOURCE LOGIN DESTINATION PORT TYPE\n")
  encode = COMP.File(current_path + "/encode.src")
  if encode then encode.delete
end function

printListenMessage = function()
  center = "<align=center>"
  print("\n" + center + "« Listening for connections »")
  print("\n" + center + "Connection logs are saved to <b>" + current_path + "/sniffs/connections.txt")
  print(center + "encode.src files are saved to <b>" + current_path + "/sniffs/<ip>.src\n")
end function


COMP = get_shell.host_computer
META = loadLibrary("metaxploit.so")
CONNECTIONS = []

init
clear_screen
printListenMessage

while true
  conn = sniff
  CONNECTIONS.push(conn)

  clear_screen
  printConnections(CONNECTIONS)
  printListenMessage
end while
