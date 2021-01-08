SERVER_IP = "29.236.241.225"
SERVER_USER = "dns"
SERVER_PASS = "goodluck"

// Connect to server, run server program
server = get_shell.connect_service(SERVER_IP, 22, SERVER_USER, SERVER_PASS)

if not server then exit("Could not connect to DNS")

server.launch("/root/dnsserver")
