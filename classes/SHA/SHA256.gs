SHA256 = {}

SHA256.binaryEncode = function(num, bits)
	result = []
	for i in range(0, bits-1)
		result = [floor(num/(2^i)) % 2] + result
	end for
	return result
end function

SHA256.binaryDecode = function(bits)
	bits = bits[0:]
	bits.reverse
	result = 0
	for i in bits.indexes
		if bits[i] then result = result + 2^i
	end for
	return result
end function

SHA256.addnc = function(a, b)
	a = a[0:]
	b = b[0:]
	carry = 0
	result = []
	for i in range(a.len-1)
		result = [((a[i] - b[i])^2 - carry)^2] + result
		if (a[i] and b[i]) or (a[i] and carry) or (b[i] and carry) then carry = 1 else carry = 0
	end for
	return result
end function

SHA256.Ch = function(x, y, z)
	x = x[0:]
	y = y[0:]
	z = z[0:]
	result = []
	for i in x.indexes
		result = result + [(x[i] and y[i]) or ((not x[i]) and z[i])]
	end for
	return result
end function

SHA256.Maj = function(x, y, z)
	x = x[0:]
	y = y[0:]
	z = z[0:]
	result = []
	for i in x.indexes
		result = result + [(x[i] and y[i]) or (x[i] and z[i]) or (y[i] and z[i])]
	end for
	return result
end function

SHA256.rotr = function(bits, iter)
	bits = bits[0:]
	for i in range(iter-1)
		r = bits.pop
		bits = [r] + bits
	end for
	return bits
end function

SHA256.shr = function(bits, shifts)
	bits = bits[0:]
	for i in range(shifts-1)
		bits.pop
		bits = [0] + bits
	end for
	return bits
end function

SHA256.sigma0 = function(x)
	x = x[0:]
	a = self.rotr(x, 7)
	b = self.rotr(x, 18)
	c = self.shr(x, 3)
	result = []
	for i in x.indexes
		result = result + [((a[i] - b[i])^2 - c[i])^2]
	end for
	return result
end function

SHA256.sigma1 = function(x)
	x = x[0:]
	a = self.rotr(x, 17)
	b = self.rotr(x, 19)
	c = self.shr(x, 10)
	result = []
	for i in x.indexes
		result = result + [((a[i] - b[i])^2 - c[i])^2]
	end for
	return result
end function

SHA256.SIGMA0 = function(x)
	x = x[0:]
	a = self.rotr(x, 2)
	b = self.rotr(x, 13)
	c = self.rotr(x, 22)
	result = []
	for i in x.indexes
		result = result + [((a[i] - b[i])^2 - c[i])^2]
	end for
	return result
end function

SHA256.SIGMA1 = function(x)
	x = x[0:]
	a = self.rotr(x, 6)
	b = self.rotr(x, 11)
	c = self.rotr(x, 25)
	result = []
	for i in x.indexes
		result = result + [((a[i] - b[i])^2 - c[i])^2]
	end for
	return result
end function

SHA256.hash = function(input)
	if input.len > 124997 then exit("Input limited to 124,997 characters.")

	bytes = []
	for char in input
		bytes = bytes + [code(char)]
	end for

	Blocks = [[]]
	i=0
	for byte in bytes
		if Blocks[i].len == 512 then
			Blocks = Blocks + [[]]
			i=i+1
		end if
		Blocks[i] = Blocks[i] + self.binaryEncode(byte, 8)
	end for

	msgLen = 0
	for Block in Blocks
		msgLen = msgLen + Block.len
	end for

	if Blocks[-1].len == 512 then Blocks = Blocks + [[]]
	Blocks[-1] = Blocks[-1] + [1]

	while Blocks[-1].len != 492
		if Blocks[-1].len == 512 then Blocks = Blocks + [[]]
		Blocks[-1] = Blocks[-1] + [0]
	end while

	Blocks[-1] = Blocks[-1] + self.binaryEncode(msgLen, 20)

	Kvalues=[]
	Kvalues = Kvalues + [1116352408, 1899447441, 3049323471, 3921009573, 961987163, 1508970993, 2453635748, 2870763221]
	Kvalues = Kvalues + [3624381080, 310598401, 607225278, 1426881987, 1925078388, 2162078206, 2614888103, 3248222580]
	Kvalues = Kvalues + [3835390401, 4022224774, 264347078, 604807628, 770255983, 1249150122, 1555081692, 1996064986]
	Kvalues = Kvalues + [2554220882, 2821834349, 2952996808, 3210313671, 3336571891, 3584528711, 113926993, 338241895]
	Kvalues = Kvalues + [666307205, 773529912, 1294757372, 1396182291, 1695183700, 1986661051, 2177026350, 2456956037]
	Kvalues = Kvalues + [2730485921, 2820302411, 3259730800, 3345764771, 3516065817, 3600352804, 4094571909, 275423344]
	Kvalues = Kvalues + [430227734, 506948616, 659060556, 883997877, 958139571, 1322822218, 1537002063, 1747873779]
	Kvalues = Kvalues + [1955562222, 2024104815, 2227730452, 2361852424, 2428436474, 2756734187, 3204031479, 3329325298]
	K = []
	for value in Kvalues
		K = K + [self.binaryEncode(value, 32)]
	end for

	Hvalues = [1779033703, 3144134277, 1013904242, 2773480762, 1359893119, 2600822924, 528734635, 1541459225]
	H = []
	for value in Hvalues
		H = H + [self.binaryEncode(value, 32)]
	end for

	for Block in Blocks
		W = []
		for i in range(0, 480, 32)
			W = W + [Block[i:i+32]]
		end for
		
		for i in range(16, 63)
			W = W + [self.addnc(self.addnc(self.addnc(self.sigma1(W[i-2]), W[i-7]), self.sigma0(W[i-15])), W[i-16])]
		end for
		
		a = H[0]
		b = H[1]
		c = H[2]
		d = H[3]
		e = H[4]
		f = H[5]
		g = H[6]
		h = H[7]
		
		for i in range(0, 63)
			T1 = self.addnc(self.addnc(self.addnc(self.addnc(self.SIGMA1(e), self.Ch(e, f, g)), h), K[i]), W[i])
			T2 = self.addnc(self.SIGMA0(a), self.Maj(a, b, c))
			h = g
			g = f
			f = e
			e = self.addnc(d, T1)
			d = c
			c = b
			b = a
			a = self.addnc(T1, T2)
		end for
		H[0] = self.addnc(a, H[0])
		H[1] = self.addnc(b, H[1])
		H[2] = self.addnc(c, H[2])
		H[3] = self.addnc(d, H[3])
		H[4] = self.addnc(e, H[4])
		H[5] = self.addnc(f, H[5])
		H[6] = self.addnc(g, H[6])
		H[7] = self.addnc(h, H[7])
	end for

	binHash = []
	for i in H.indexes
		binHash = binHash + H[i]
	end for

	hexTable = "0123456789abcdef"
	hash = ""
	for i in range(0, 252, 4)
		hash = hash + hexTable[self.binaryDecode(binHash[i:i+4])]
	end for

	return hash
end function


// Usage
// print("Hash:" + SHA256.hash(params[0]) + "\nHashed in " + time + " seconds")