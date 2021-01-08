DOMAIN_LIST_PATH = "/etc/IPs"
DOMAIN_PASS_SECRET = "secret" // see generatePassword()
ROOT_PASS = "1111"
USER_NAME = "dns"
USER_PASS = "goodluck"

generatePassword = function(ip)
  return md5(DOMAIN_PASS_SECRET + ip)[:15]
end function

newDomain = function(ip)
  url = whois(ip).split("\n")[1].replace("Domain name: ", "")
  return { "ip": ip, "url": url }
end function

loadDomains = function()
  file = comp.File(DOMAIN_LIST_PATH)
  if not file then exit("An error occurred")
  domains = []
  for ip in file.get_content.split("\n")
    if is_valid_ip(ip) then
      domains.push(newDomain(ip))
    end if
  end for
  return domains
end function

printDomains = function(domains)
  clear_screen
  print("<align=center>-- AVAILABLE DOMAINS --")
  for d in domains
    print(d.url)
  end for
end function

purchaseDomain = function(domains)
  url = user_input("URL >")
  domain = null
  for d in domains
    if d.url == url then
      domain = d
      break
    end if
  end for
  if not domain then return print("Domain not found")

  // TODO: BTC payment

  // Delete entry from file
  file = comp.File(DOMAIN_LIST_PATH)
  filtered = []
  for line in file.get_content.split("\n")
    if line != domain.ip then filtered.push(line)
  end for
  file.set_content(filtered.join("\n"))

  // Delete entry from domains[]
  domains.remove(domains.indexOf(domain))

  // Give user credentials
  print("\n<color=green>Thank you for your purchase")
  lines = ["IP " + domain.ip, "User root", "Pass " + generatePassword(domain.ip)]
  print(format_columns(lines.join("\n")))
end function

addDomain = function(domains)
  ip = user_input("IP >")
  if not is_valid_ip(ip) then return print("Invalid IP")
  pass = user_input("Root Password >", 1)

  remote = get_shell.connect_service(ip, 22, "root", pass)
  if not remote then return print("Could not connect")

  // Change password
  res = remote.host_computer.change_password("root", generatePassword(ip))
  if res != 1 then
    print(res)
    return print("Could not secure server")
  end if

  // Secure server
  root = remote.host_computer.File("/")
  root.chmod("u-wrx", 1)
  root.chmod("g-wrx", 1)
  root.chmod("o-wrx", 1)

  // Add IP to file
  file = comp.File(DOMAIN_LIST_PATH)
  file.set_content((file.get_content.split("\n") + [ip]).join("\n"))

  domains.push(newDomain(ip))
  print("Domain added")

  // TODO: BTC payment
end function

init = function()
  // Create domain list file
  comp.touch(parent_path(DOMAIN_LIST_PATH), DOMAIN_LIST_PATH.split("/")[-1])

  // Create user for clients to ssh as
  comp.create_user(USER_NAME, USER_PASS)

  // Secure all files
  root = comp.File("/")
  root.chmod("u-wrx", 1)
  root.chmod("g-wrx", 1)
  root.chmod("o-wrx", 1)

  // Make this program runnable by user
  prog = comp.File(program_path)
  prog.set_owner(USER_NAME)
  prog.chmod("u+x")

  // Lock down other stuff
  replaceLibs = ["/lib/init.so", "/lib/net.so"]
  for path in replaceLibs
    file = comp.File(path)
    if file and file.is_binary then
      file.delete
      comp.touch("/lib", path.split("/")[-1])
    end if
  end for

  // Move /usr/bin to /bin, and delete /usr
  if comp.File("/usr/bin") then
    for file in comp.File("/usr/bin").get_files
      file.move("/bin", file.name)
    end for
    comp.File("/usr").delete
  end if

  // Keep log clean
  comp.File("/var/system.log").delete
end function


comp = get_shell("root", ROOT_PASS).host_computer
init
domains = loadDomains

while 1
  opts = ["", "[1] See available domains"]
  opts.push("[2] Purchase a domain")
  opts.push("[3] Add a domain")

  print(opts.join("\n"))
  input = user_input(">").to_int

  if input == 1 then
    printDomains(domains)
  else if input == 2 then
    purchaseDomain(domains)
  else if input == 3 then
    addDomain(domains)
  end if
end while
