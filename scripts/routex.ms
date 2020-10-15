meta = include_lib("/lib/metaxploit.so")
if not meta then
	metaPath = get_shell.host_computer.current_path + "/metaxploit.so"
	meta = include_lib(metaPath)
end if
if not meta then exit("Error: Can't find metaxploit library in the /lib path or the current folder")

ip = params[0]
router = get_router(ip)
lans = router.computers_lan_ip
i = 1
for lan in lans
	print("[" + i + "] " + lan)
end for
lanIndex = user_input("Select LAN IP to target:").to_int - 1

netSession = meta.net_use(ip)
if not netSession then exit("Metaxploit error: Can't connect to ip")

metaLib = netSession.dump_lib
libInfo = metaLib.lib_name + " " + metaLib.version

print("Scanning " + libInfo)
mems = meta.scan(metaLib)
print(mems)

for mem in mems
	print(mem)
	scanRes = meta.scan_address(metaLib, mem)
	print(scanRes)
	
	_vals = scanRes.split("Unsafe check: ")[1:]
	for _val in _vals
		val = _val.split("<b>")[1].split("</b>")[0]
		
    print("Trying exploit: " + mem + ":" + val + " " + lans[lanIndex])
    res = metaLib.overflow(mem, val, lans[lanIndex])
		if res then
			print(typeof(res))
		end if
	end for
end for
