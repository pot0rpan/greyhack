// Git server 169.58.79.116
// Encrypted pass: WCHfzIVkrQrLCry
// Decrypted root pass: kCLHIzrWrrfQyCV
// Changed root to minenow (i think)

Encode = function(password)
	key = [7, 13, 3, 10, 5, 4, 14, 0, 8, 11, 6, 2, 1, 9, 12]
  out = []
	for i in range(0, key.len - 1)
		out = out.push("")
	end for
	for i in range(0, key.len - 1)
		out[i] = password[key[i]]
	end for
	wait(1)//AntiBrut
	return out.join("")
end function

