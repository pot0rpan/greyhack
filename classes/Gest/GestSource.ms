GestExpect = { "_description": "", "_result": 0 }

GestExpect._fail = function(expected)
  print("<color=red><b>FAILED: " + self._description)
  print("<b></b> Expected: <color=green><b>" + expected)
  print("<b></b> Received: <color=red><b>" + self._result)
end function

GestExpect.toBe = function(expected)
  if self._result != expected then self._fail(expected)
  return self
end function

GestExpect.toBeType = function(expected)
  if typeof(self._result) != expected then
    self._result = typeof(self._result) // Fix result printout
    self._fail(expected)
  end if
  return self
end function

GestExpect.toBeNull = function()
  if typeof(self._result) != "null" then self._fail("null")
  return self
end function

expect = function(description, result)
  res = new GestExpect
  res._description = description
  res._result = result
  return res
end function

// Usage
expect("1 + 1", 1 + 1).toBe(2)
expect("typeof shell is shell", get_shell).toBeType("shell")
expect("null is null", null).toBeNull()