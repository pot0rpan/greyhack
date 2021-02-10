// Encrypted 32 char pass: 6041ec7e3a8514e5689d7bbfbe728185

// password must be >= 47 chars for N() to work
Encode = function(password)
  M = {"T":4294967295, "aa":1732584193, "bb":4023233417, "cc":2562383102, "dd":271733878, "F":0, "g":0}
  A = new M
  A.smallInts = [7,12,17,22,7,12,17,22,7,12,17,22,7,12,17,22,5,9,14,20,5,9,14,20,5,9,14,20,5,9,14,20,4,11,16,23,4,11,16,23,4,11,16,23,4,11,16,23,6,10,15,21,6,10,15,21,6,10,15,21,6,10,15,21]
  A.bigInts = [3614090360,3905402710,606105819,3250441966,4118548399,1200080426,2821735955,4249261313,1770035416,2336552879,4294925233,2304563134,1804603682,4254626195,2792965006,1236535329,4129170786,3225465664,643717713,3921069994,3593408605,38016083,3634488961,3889429448,568446438,3275163606,4107603335,1163531501,2850285829,4243563512,1735328473,2368359562,4294588738,2272392833,1839030562,4259657740,2763975236,1272893353,4139469664,3200236656,681279174,3936430074,3572445317,76029189,3654602809,3873151461,530742520,3299628645,4096336452,1126891415,2878612391,4237533241,1700485571,2399980690,4293915773,2240044497,1873313359,4264355552,2734768916,1309151649,4149444226,3174756917,718787259,3951481745]
  
  // Returns string, or int if .to_int is successful
  N = function(numArr)
    o = ""
    for n in numArr
      // If .code is < 128, this will be 0
      // Ex: 01111111 >> 7 = 00000000
      o = o + char(bitwise(">>", password[:-15][n].code, 7))
    end for
    return o.to_int
  end function
  
  Vals = {}
  Vals.switchDivide = N([26])  // ?????? used as switch for A.f first arg
  Vals.switchMultiply = N([31])  // ?????? used as switch for A.f first arg
  Vals.c = N([18])        // number
  Vals.d = N([17])        // string single character
  Vals.e = N([0,24])      // number
  Vals.f = N([22])        // string bitwise operator
  Vals.g = N([17,10])     // string
  Vals.h = N([13])        // string bitwise operator
  Vals.i = N([10,17])     // string
  Vals.j = N([17,17])     // string
  Vals.k = N([10,10])     // string
  Vals.l = N([8])         // string bitwise operator
  Vals.m = N([0])         // number > 0, used as second range() arg
  Vals.n = N([14,6])      // number
  Vals.o = N([7])         // number
  Vals.p = N([9,21])      // number
  Vals.int0 = N([14])     // number has to be 0, see usage as A.f range
  Vals.r = N([24])        // number 0 or 1, used for tuple access and second range() arg
  Vals.s = N([19])        // number
  Vals.t = N([3])         // number
  
  // Returns [int, int]
  A.b = function(int)
    inc = 0
    for i in range(0, Vals.e)
      q = int / Vals.c
      int = floor(q)
      if int < q then inc = inc + (2 ^ i)
    end for
    return [int, inc]
  end function

  // Returns number
  A.f = function(switch, int, numLoops)
    if numLoops == 0 then return int
    for i in range(Vals.int0, numLoops)
      if switch == Vals.switchDivide then int = floor(int / Vals.c)
      if switch == Vals.switchMultiply then int = int * Vals.c
    end for
    return int
  end function

  // Returns number or [number, number] ???
  // int1 and int2 are either ints or [int, int] if first char of string == Vals.d ???
  A.bitwise = function(operator, int1, int2, string)
    if string[:1] == Vals.d then // Check first char
      // Transform int into [int, int] ???
      int1 = A.b(int1)
      int2 = A.b(int2)
    end if
    num1 = bitwise(operator, int1[Vals.r], int2[Vals.r])
    num2 = bitwise(operator, int1[Vals.int0], int2[Vals.int0])
    if string[-1:] == Vals.d then return [num1, num2]  // Check last char
    for c in range(0, Vals.e)
      num1 = num1 * Vals.c
    end for
    return num1 + num2
  end function

  // Returns string
  A.v = function(string)  
    A.charCodes = []
    for char in string
      A.charCodes.push(char.code)   
    end for 
    A.charCodes.push(128)
    p = A.charCodes.len % 64
    if p > 56 then
      p = p - 64
    end if
    // This adds padding?
    for i in range(p + 1, 56)
      A.charCodes.push(0)
    end for
    for i in range(0, 7)
      A.charCodes.push(A.bitwise(Vals.f, A.f(Vals.switchDivide, string.len * 8, (i * 8)), 255, Vals.g))
    end for
    for i in range(0, (A.charCodes.len / 64) - 1)
      a = A.aa
      b = A.bb
      c = A.cc
      d = A.dd
      for j in range(0, 63)
        if j <= 15 then
          A.F = A.bitwise(Vals.l, A.bitwise(Vals.f, b, c, Vals.g), A.bitwise(Vals.f, -b - Vals.int0, d, Vals.g), Vals.g)
          A.g = j
        else if j <= 31 then
          A.F = A.bitwise(Vals.l, A.bitwise(Vals.f, d, b, Vals.g), A.bitwise(Vals.f, -d - Vals.int0, c, Vals.g), Vals.g)
          A.g = A.bitwise(Vals.f, (Vals.s * j + 1), 15, Vals.g)
        else if j <= 47 then
          A.F = A.bitwise(Vals.h, b, A.bitwise(Vals.h, c, d, Vals.g), Vals.g)
          A.g = A.bitwise(Vals.f, (Vals.m * j + Vals.s), 15, Vals.g)
        else
          A.F = A.bitwise(Vals.h, c, A.bitwise(Vals.l, b, -d - Vals.int0, Vals.g), Vals.g)
          A.g = A.bitwise(Vals.f, (7 * j), 15, Vals.g)
        end if
        
        z = i * 64 + A.g * Vals.t
        A.F = A.bitwise(Vals.f, (A.F + a + A.bigInts[j] + A.f(Vals.switchMultiply, A.charCodes[z + Vals.m], 24) + A.f(Vals.switchMultiply, A.charCodes[z + 2], 16) + A.f(Vals.switchMultiply, A.charCodes[z + 1], 8) + A.charCodes[z]), A.T, Vals.g)
        a = d
        d = c
        c = b

        A.o = function(x, y)
          while true
            c = A.bitwise(Vals.f, x, y, Vals.k) 
            x = A.bitwise(Vals.h, x, y, Vals.i)
            y = A.f(Vals.switchMultiply, c, Vals.int0)
            if y == 0 then break
            y = A.b(y)
          end while
          return x
        end function

        b = A.bitwise(Vals.f, A.o(A.b(b), A.bitwise(Vals.l, A.f(Vals.switchMultiply, A.F, A.smallInts[j]), A.f(Vals.switchDivide, A.F, (32 - A.smallInts[j])), Vals.j)), A.b(A.T), Vals.k)   
      end for
      A.aa = A.bitwise(Vals.f, (A.aa + a), A.T, Vals.g) 
      A.bb = A.bitwise(Vals.f, (A.bb + b), A.T, Vals.g)
      A.cc = A.bitwise(Vals.f, (A.cc + c), A.T, Vals.g)
      A.dd = A.bitwise(Vals.f, (A.dd + d), A.T, Vals.g)
    end for
    A.U = function(int)
      // Returns string
      A.e = function(num)
        out = ""
        while num != 0
          mod = num % Vals.n
          if mod > Vals.o then mod = char(Vals.p + mod)
          out = str(mod) + out
          num = floor(num / Vals.n)
        end while
        return out
      end function

      t = ""
      for i in range(0, Vals.m)
        h = A.e(A.bitwise(Vals.f, A.f(Vals.switchDivide, int, (i * 8)), 255, Vals.g))
        t = t + "0" * (-h.len + Vals.c) + h
      end for
      return t
    end function

    return A.U(A.aa) + A.U(A.bb) + A.U(A.cc) + A.U(A.dd)
  end function

  // Last 15 chars of password, or entire password if < 15
  // Add random 15 char string to make sure it's at least 15 chars
  return A.v(password[-15:] + "0b25a9c20a5426a")
end function
