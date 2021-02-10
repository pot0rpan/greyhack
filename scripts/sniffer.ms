includes = function(string, query)
  return string.indexOf(query) != null
end function

parseOutput = function(output)
  creds = {}
  for line in result.split("\n")[2:]
    // Each line looks like this:
    // <b>Source:</b> 192.168.0.5
    split = line.split("</b>")
    if includes(split[0], "Destination") then
      creds.ip = split[1].trim
    else if includes(split[0], "Protocol") then
      creds.port = split[1].trim.to_int
    else if includes(split[0], "USER") then
      creds.user = split[1].trim
    else if includes(split[0], "PASSWORD") then
      creds.pass = split[1].trim
    end if
  end for
  if creds.indexes.len != 4 then return null
  return creds
end function

Decode = function(p)
	p = p.values
	a = range(97,122)+range(48,57)+range(65,90)
	for i in range(0, (p.len/2)-1)
		p[2*i] = char(a[(a.indexOf(p[2*i].code) + p[2*i+1].code+1)%62])
	end for
	return p.join("")
end function

meta = include_lib("/lib/metaxploit.so")

result = meta.sniffer(true)
print(result)

creds = parseOutput(result)
if not creds then exit

///
Decode(creds.pass)
///

// Try to ssh immediately
remote = get_shell.connect_service(creds.ip, creds.port, creds.user, creds.pass)
if remote then
  print("SUCCESS")
  user_input("Hit Enter to start terminal")
  remote.start_terminal
end if
