// Script: byte.src
// S Vers: 1.0.0
// Author: HoneyHex
// S Date: 2020-12-26
// R Date: 2020-12-27

// Helper Classes
newbyte = function()
	Byte = {}
	Byte.digits = [0,0,0,0,0,0,0,0]
	Byte.tobin = function()
		total = ""
		for i in range(0,7)
			total = total + "" + self.digits[i]
		end for
		return total
	end function
	Byte.toint = function()
		total = 0
		for i in range(0,7)
			total = total + ((2 ^ (7 - i)) * self.digits[i])
		end for
		return total
	end function
	Byte.tohex = function()
		total = ""
		for i in range(0,1)
			index = i * 4
			hex = (8 * self.digits[index]) + (4 * self.digits[index+1]) + (2 * self.digits[index+2]) + (1 * self.digits[index+3])
			if hex < 10 then hex = "" + hex
			if hex == 15 then hex = "f"
			if hex == 14 then hex = "e"
			if hex == 13 then hex = "d"
			if hex == 12 then hex = "c"
			if hex == 11 then hex = "b"
			if hex == 10 then hex = "a"
			total = total + hex
		end for
		return total
	end function
	return Byte
end function

// Helper Functions
frombintobytes = function(bin)
	bitlen = bin.len
	
	// Calculate partial bits per byte
	parbitlen = bitlen % 8
	parbits = bin[:parbitlen]
	
	// Calculate full (8) bits per byte
	fulbitslen = bitlen - parbitlen
	fulbits = bin[parbitlen:]
	
	// Calculate number of full bytes needed
	fullbytelen = fulbitslen / 8
	fullbyterange = fullbytelen - 1
	
	// Set up a byte storage array
	Bytes = []
	
	// Calculate the byte that uses remaining bits
	if parbitlen > 0 then
		tmpbyte = newbyte()
		for i in range(0,7)
			if i < parbitlen then
				bit = parbits[parbitlen - (i + 1)]
				if bit == "0" then
					tmpbyte.digits[i] = 0
				else
					tmpbyte.digits[i] = 1
				end if
			else
				tmpbyte.digits[i] = 0
			end if
		end for
		tmpbyte.digits.reverse
		Bytes.push(tmpbyte)
	end if
	
	// Calculate the bytes that use complete bits
	if fullbyterange >= 0 then
		for i in range(0,fullbyterange)
			tmpbyte = newbyte()
			for j in range(0,7)
				bit = fulbits[(i*8)+j]
				if bit == "0" then
					tmpbyte.digits[j] = 0
				else
					tmpbyte.digits[j] = 1
				end if
			end for
			Bytes.push(tmpbyte)
		end for
	end if
	return Bytes
end function
frominttobytes = function(int)
	inttotal = int
	
	// Calculate number of bytes needed
	numbytes = 1
	while inttotal > ((2 ^ (8 * numbytes)) - 1)
		numbytes = numbytes + 1
	end while
	byterange = numbytes - 1
	
	// Set up a byte storage array
	Bytes = []
	
	// Calculate the Bytes
	for i in range(0,byterange)
		tmpbyte = newbyte()
		for j in range(0,7)
			exp = (8 * (numbytes - i)) - (j + 1)
			if inttotal >= (2 ^ exp) then
				tmpbyte.digits[j] = 1
				inttotal = inttotal - (2 ^ exp)
			else
				tmpbyte.digits[j] = 0
			end if
		end for
		Bytes.push(tmpbyte)
	end for
	return Bytes
end function
fromhextobytes = function(hex)
	converthextohalfbyte = function(hexchar)
		if hexchar == "f" then return [1,1,1,1]
		if hexchar == "e" then return [1,1,1,0]
		if hexchar == "d" then return [1,1,0,1]
		if hexchar == "c" then return [1,1,0,0]
		if hexchar == "b" then return [1,0,1,1]
		if hexchar == "a" then return [1,0,1,0]
		if hexchar == "9" then return [1,0,0,1]
		if hexchar == "8" then return [1,0,0,0]
		if hexchar == "7" then return [0,1,1,1]
		if hexchar == "6" then return [0,1,1,0]
		if hexchar == "5" then return [0,1,0,1]
		if hexchar == "4" then return [0,1,0,0]
		if hexchar == "3" then return [0,0,1,1]
		if hexchar == "2" then return [0,0,1,0]
		if hexchar == "1" then return [0,0,0,1]
		if hexchar == "0" then return [0,0,0,0]
		return [0,0,0,0]
	end function

	hexlen = hex.len
	
	// Calculate partial hex per byte
	parhexlen = hexlen % 2
	parhex = hex[:parhexlen]
	
	// Calculate full (2) hex per byte
	fulhexlen = hexlen - parhexlen
	fulhex = hex[parhexlen:]
	
	// Get range of indices
	fulhexrange = (fulhexlen / 2) - 1
	
	// Set up a byte storage array
	Bytes = []
	
	// Calculate the byte that uses remaining hex
	if parhexlen > 0 then
		tmpbyte = newbyte()
		for i in range(0,3)
			tmpbyte.digits[i] = 0
		end for
		halfbyte = converthextohalfbyte(parhex)
		for j in range(0,3)
			tmpbyte.digits[j+4] = halfbyte[j]
		end for
		Bytes.push(tmpbyte)
	end if
	
	// Calculate the bytes that use complete hex
	counter = 0
	if fulhexlen > 0 then
		for i in range(0,fulhexrange)
			tmpbyte = newbyte()
			halfbyte = converthextohalfbyte(fulhex[counter])
			for j in range(0,3)
				tmpbyte.digits[j] = halfbyte[j]
			end for
			counter = counter + 1
			halfbyte = converthextohalfbyte(fulhex[counter])
			for k in range(0,3)
				tmpbyte.digits[k+4] = halfbyte[k]
			end for
			counter = counter + 1
			Bytes.push(tmpbyte)
		end for
	end if
	return Bytes
end function

frombytestostr = function(Bytes)
	// Calculate the loop range
	numbytes = Bytes.len
	byterange = numbytes - 1
	
	// Calculate the bytes
	total = ""
	for i in range(0,byterange)
		total = total + "{0x"
		exp = 0
		byteval = 0
		for j in range(7,0)
			byteval = byteval + ((2 ^ exp) * Bytes[i].digits[j])
			exp = exp + 1
		end for
		total = total + "" + byteval + "}"
	end for
	return total
end function
frombytestobin = function(Bytes)
	// Calculate the loop range
	byte_range = Bytes.len - 1
	
	// Calculate the Bits
	total = ""
	for i in range(0,byte_range)
		for j in range(0,7)
			total = total + "" + Bytes[i].digits[j]
		end for
	end for
	return total
end function
frombytestoint = function(Bytes)
	// Calculate the loop range
	byte_range = Bytes.len - 1
	
	// Calculate the Int
	total = 0
	exp = 0
	for i in range(byte_range,0)
		for j in range(7,0)
			total = total + ((2 ^ exp) * Bytes[i].digits[j])
			exp = exp + 1
		end for
	end for
	return total
end function
frombytestohex = function(Bytes)
	// Calculate the loop range
	byte_range = Bytes.len - 1
	
	// Calculate the Hex
	total = ""
	for i in range(0,byte_range)
		for j in range(0,1)
			k = j * 4
			hex = (8 * Bytes[i].digits[k]) + (4 * Bytes[i].digits[k+1]) + (2 * Bytes[i].digits[k+2]) + (1 * Bytes[i].digits[k+3])
			if hex < 10 then hex = "" + hex
			if hex == 15 then hex = "f"
			if hex == 14 then hex = "e"
			if hex == 13 then hex = "d"
			if hex == 12 then hex = "c"
			if hex == 11 then hex = "b"
			if hex == 10 then hex = "a"
			total = total + hex
		end for
	end for
	return total
end function

while true
	print("Type a binary value to test Byte Conversion.")
	print("Note: All non-zero values will be interpreted as 1.")
	testbin = user_input("Binary Value: ", false)
	print("Testing (Origin Bin): " + testbin)
	BinBytes = frombintobytes(testbin)
	print("--------------------------------------")
	print("Testing (Bin -> Byt): " + frombytestostr(BinBytes))
	print("--------------------------------------")
	print("Testing (Byt -> Bin): " + frombytestobin(BinBytes))
	print("Testing (Byt -> Int): " + frombytestoint(BinBytes))
	print("Testing (Byt -> Hex): " + frombytestohex(BinBytes))
	user_input("Press Enter to continue or Ctrl+C to terminate.", false)
	clear_screen()
	
	print("Type an integer value to test Byte Conversion.")
	print("<b>Note: Non-numeric values are not interpreted properly.</b>")
	testint = user_input("Type an integer value to test: ", false)
	testint = testint.to_int
	print("Testing (Origin Int): " + testint)
	IntBytes = frominttobytes(testint)
	print("--------------------------------------")
	print("Testing (Int -> Byt): " + frombytestostr(IntBytes))
	print("--------------------------------------")
	print("Testing (Byt -> Bin): " + frombytestobin(IntBytes))
	print("Testing (Byt -> Int): " + frombytestoint(IntBytes))
	print("Testing (Byt -> Hex): " + frombytestohex(IntBytes))
	user_input("Press Enter to continue or Ctrl+C to terminate.", false)
	clear_screen()
	
	print("Type a hexadecimal value to test Byte Conversion.")
	print("Note: All values outside of 0-f will be interpreted as 0.")
	testhex = user_input("Hexadecimal Value: ", false)
	print("Testing (Origin Hex): " + testhex)
	HexBytes = fromhextobytes(testhex)
	print("--------------------------------------")
	print("Testing (Hex -> Byt): " + frombytestostr(HexBytes))
	print("--------------------------------------")
	print("Testing (Byt -> Bin): " + frombytestobin(HexBytes))
	print("Testing (Byt -> Int): " + frombytestoint(HexBytes))
	print("Testing (Byt -> Hex): " + frombytestohex(HexBytes))
	user_input("Press Enter to continue or Ctrl+C to terminate.", false)
	clear_screen()
end while
