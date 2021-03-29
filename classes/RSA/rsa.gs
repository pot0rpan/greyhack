// https://muirlandoracle.co.uk/2020/01/29/rsa-encryption/

RSA = {}
RSA._MIN_PQ = 10
RSA._MAX_PQ = 16

// Private methods ----------------------
RSA._gcd = function(a, b)
  if b == 0 then return a
  return self._gcd(b, a % b)
end function

RSA._isPrime = function(num)
  if num < 2 then return false
  if num == 2 then return true
  for i in range(2, num - 1)
    if num % i == 0 then return false
  end for
  return true
end function

RSA._getRandomPrime = function()
  while true
    num = ceil(rnd * (RSA._MAX_PQ - RSA._MIN_PQ)) + RSA._MIN_PQ
    if (self._isPrime(num)) then return num
  end while
end function

RSA._generatePublicKey = function(n, phi)
  keyChoices = []

  for i in range(2, phi - 1)
    if self._gcd(i, phi) == 1 and self._gcd(i, n) == 1 then keyChoices.push(i)
    if keyChoices.len > 99 then break
  end for

  print("Public key choices: " + keyChoices)

  keyChoices.shuffle
  return keyChoices.pop
end function

RSA._generatePrivateKey = function(e, phi)
  keyChoices = []
  i = 2

  while keyChoices.len < 3
    if i * e % phi == 1 then keyChoices.push(i)
    i = i + 1
  end while

  print("Private key choices: " + keyChoices)

  keyChoices.shuffle
  return keyChoices.pop
end function

// Public methods ----------------------
RSA.generateKeys = function()
  p = self._getRandomPrime
  print(p)

  q = self._getRandomPrime
  print(q)

  n = p * q
  print(n)

  phi = (p - 1) * (q - 1)
  print(phi)

  e = self._generatePublicKey(n, phi)
  print(e)

  d = self._generatePrivateKey(e, phi)
  print(d)

  return { "e": e, "d": d, "n": n }
end function

RSA.encryptString = function(string, e, n)
  enc = []
  for char in string
    enc.push(code(char) ^ e % n)
  end for
  return enc.join(":")
end function

RSA.decryptString = function(string, d, n)
  nums = string.split(":")
  dec = []
  for num in nums
    dec.push(char(num.to_int ^ d % n))
  end for
end function

keys = RSA.generateKeys()
print("Public key pair: (" + keys.e + ", " + keys.n + ")")
print("Private key pair: (" + keys.d + ", " + keys.n + ")")

encrypted = RSA.encryptString("test", keys.e, keys.n)
print(encrypted)
decrypted = RSA.decryptString(encrypted, keys.d, keys.n)
print(decrypted)
