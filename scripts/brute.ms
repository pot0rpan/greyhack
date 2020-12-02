if params.len != 5 then exit("brute [ssh|ftp] [ip] [port] [user] [dict_file]")

method = params[0]
ip = params[1]
port = params[2].to_int
user = params[3]
dictPath = params[4]

dict = get_shell.host_computer.File(dictPath)
if not dict then exit("Could not find dictionary file")

numTries = 0
for pass in dict.content.split("\n")
  if not pass.len then continue
  shell = get_shell.connect_service(ip, port, user, pass)
  if shell then exit("SUCCESS: <b>" + method + " " + user + "@" + pass + " " + ip)
  numTries = numTries + 1
end for

print("No passwords matched, tried " + numTries + " passwords in " + str(time)[:4] + " seconds")