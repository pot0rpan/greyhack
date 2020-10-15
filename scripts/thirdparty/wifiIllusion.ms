: computer = get_shell.host_computer
	currentPath = computer.current_path
	device = get_shell.host_computer.network_devices

	cryptools = include_lib("/lib/crypto.so")
	if not cryptools then
		cryptools = include_lib(currentPath + "/crypto.so")
	end if
	if not cryptools then exit("Error: Missing crypto library")

	output = cryptools.airmon("start", device)

	networks = computer.wifi_networks(device)

	info = ""
	i = 0
	bssidList = []
	essidList = []
	for network in networks
		i = i+1
		//info = info + "\n"+i+") " + network
		info = info + "\n"+i+") "+network.split(" ")[1]+"   aireplay -b " + network.split(" ")[0] + " -e "+network.split(" ")[2]
		bssidList.push(network.split(" ")[0])
		essidList.push(network.split(" ")[2])
	end for

	print(info)