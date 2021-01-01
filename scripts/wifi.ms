// command: wifi
crypto = include_lib("/lib/crypto.so")
if not crypto then exit("Error: Missing crypto library")
if params.len > 0 then exit(command_info("Usage: <b>wifi</b>"))

getAcksNeeded = function(pwr)
	return ceil(300000 / pwr)
end function

airmon = function()
	netDevice = get_shell.host_computer.network_devices.split(" ")[0]
	crypto.airmon("start", netDevice)
	return netDevice
end function

iwlist = function(netDevice)
	networksString = get_shell.host_computer.wifi_networks(netDevice)
	networks = []
	output = ""

	for network in networksString
		obj = { }
		obj.bssid = network.split(" ")[0]
		obj.pwr = network.split(" ")[1].replace("%", "").to_int
		obj.essid = network.split(" ")[2]
		obj.acks = getAcksNeeded(obj.pwr)
		networks.push(obj)
	end for
	networks.sort("pwr") // only sorts ascending
	networks.reverse

	for i in range(0, networks.len - 1)
		net = networks[i]
		output = output + "[" + i + "] " + net.pwr + "% " + net.acks + " aireplay -b " + net.bssid + " -e " + net.essid + "\n"
	end for
	// Trim trailing \n from output
	output = output[:-2]
	// Make aireplay strings colored
	output = output.replace("aireplay", "<color=#F4CCB4>aireplay")

	print("\n" + format_columns("[i] PWR ACKS AIREPLAY\n" + output))
	return networks
end function

aireplay = function(bssid, essid, acks)
	err = crypto.aireplay(bssid, essid, acks)
	if err then print(err)
end function

aircrack = function()
	return crypto.aircrack(parent_path(program_path) + "/file.cap")
end function


netDevice = airmon()
networks = iwlist(netDevice)


while 1
	selected = []
	ix = user_input("Pick network to crack, or type 'all' >")

	if ix.lower == "all" then
		selected = networks[0:]
	else if networks.hasIndex(ix.to_int) then
		selected.push(networks[ix.to_int])
	else
		break
	end if

	for net in selected
		print("\nCracking " + net.essid + ", need " + net.acks + " acks.")
		aireplay(net.bssid, net.essid, net.acks)
		print("<color=white>CRACKD: " + [net.essid, aircrack].join(":"))
	end for
end while

crypto.airmon("stop", netDevice)
