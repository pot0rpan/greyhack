SAVE_PATH = "/root/servers.txt"

getRandomIp = function()
  ip = "867.53.0.9"
  while not is_valid_ip(ip)
    octets = []
    for i in range(0, 3)
      octets.push(floor(rnd * 255))
    end for
    ip = octets.join(".")
  end while
	return ip
end function

removeDuplicateStrs = function(strs)
  filtered = []
  for s in strs
    if filtered.indexOf(s) == null then
      filtered.push(s)
    end if
  end for
  return filtered
end function

findServer = function()
  while 1
    ip = getRandomIp
    if is_lan_ip(ip) then continue
    router = get_router(ip)
    if not router then continue
    print("Scanning <b>" + ip)
    ports = router.used_ports
    if ports.len and ports[0].port_number == 22 and ports[0].get_lan_ip == "192.168.0.2" and router.devices_lan_ip.len == 2 then
      return { "ip": ip, "port": ports[0] }
    end if
    if params.len and params[0].val > 0 then wait(params[0].val)
  end while
end function


if active_user != "root" then exit("Run as root")
get_shell.host_computer.touch(parent_path(SAVE_PATH), SAVE_PATH.split("/")[-1])
saveFile = get_shell.host_computer.File(SAVE_PATH)
if not saveFile then exit("Could not create save file")

while 1
  server = findServer
  str = server.ip + " -> " + server.port.get_lan_ip
  content = str
  if saveFile.content.len then content = saveFile.content + "\n" + content
  saveFile.set_content(removeDuplicateStrs( content.split("\n") ).join("\n"))
  print("<color=red>Possible player found")
  print("<color=red> " + str)
  user_input("Hit enter to continue searching")
end while
