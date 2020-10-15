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

	i = networks.len - 1
	while i >= 0
		net = networks[i]
		output = output + net.pwr + "% " + net.acks + " aireplay -b " + net.bssid + " -e " + net.essid + "\n"
		i = i - 1
	end while
	// Trim trailing \n from output
	output = output[:-2]

	print("\n" + format_columns("PWR ACKS <aireplay -b BSSID -e ESSID>\n" + output))
end function


netDevice = airmon()
iwlist(netDevice)

// 3. aireplay - Coming Soon TM
// 4. aircrack

//crypto.airmon("stop", netDevice)
