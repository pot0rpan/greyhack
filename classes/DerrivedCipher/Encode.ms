// password = <64_char_shuffled_alphabet><32_char_otp_hash_for_second_layer_of_security>

CONFIG = {}
CONFIG.ALPHA = "SfMQ8VYHyWlvEh2bnza5FCsLPrwoJ96kX4upK0xqtci+BNmOIdD-1GR73TjAgZUe"
CONFIG.OTP = "abcdefghijklmnopqrstuvwzyz012345"

Encode = function(password)
  alpha = password[:-32]
  _to_int = alpha[40] + alpha[27] + "_" + alpha[42] + alpha[16] + alpha[40]

  // Sign is either 1 or -1, to obfuscate add/subtract
  // In this case, it is 1, decode uses -1
  crypt = function(_char, nr, _sign)
    return alpha[(alpha.indexOf(_char) + (nr * _sign)) % alpha.len]
  end function

  o = []
  // i = 3
  i = password[56][_to_int]
  for _char in password
    o.push(crypt(_char, i, password[-44][_to_int])) // _sign of 1
    // i = i + 2
    i = i + password[14][_to_int]
  end for
  return o.join("")
end function

print(Encode(CONFIG.ALPHA + CONFIG.OTP))