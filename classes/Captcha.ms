Captcha = { "key": "", "test": "" }

Captcha.create = function(length = 5)
  generateKey = function(length)
    alph = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789".values
    alph.shuffle
    return alph[:length].join("")
  end function

  generateTest = function(key)
    getRandomColor = function()
      return md5("" + rnd).replace("0","f").replace("1","e").replace("2","d")[:6]
    end function

    bg = getRandomColor + "33"
    str = "<mark=#" + bg + "><cspace=0.5rem>"
    for char in key.values
      angle = floor(rnd * 40) - 20
      color = getRandomColor
      size = 100 + (floor(rnd * 20) - 10)
      addStrike = rnd < 0.4
      startStrike = "<s>"
      endStrike = "</s>"
      if not addStrike then
        startStrike = ""
        endStrike = ""
      end if
      str = str + "<rotate=" + angle + "><color=#" + color + "><size=" + size + "%>" + startStrike + char + endStrike + "</size></color></rotate>"
    end for
    return str + "</cspace></mark>"
  end function

  captcha = new Captcha
  captcha.key = generateKey(length)
  captcha.test = generateTest(captcha.key)
  return captcha
end function

Captcha.verify = function(input, caseSensitive = false)
  if caseSensitive then return input == self.key
  return input.lower == self.key.lower
end function


// Usage
// captcha = Captcha.create
// print("Please fill out the captcha below")
// print(captcha.test)
// if not captcha.verify(user_input("> ")) then exit("Captcha failed")
// print("Captcha passed")