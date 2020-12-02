// Working:
// \w
// \W
// \d
// \D
// \s
// \S
// +
// [a-zA-Z0-9]

// Not working:
// . - It gets escaped no matter what

RegExp = { "_pattern": "" }

RegExp.create = function(pattern)
  if not pattern then exit("<color=red>RegExp: pattern must be passed to RegExp.create()")
  r = new RegExp
  r._pattern = pattern
  return r
end function

RegExp.test = function(string)
  if string.split(self._pattern).len > 1 then return true
  return false
end function

// Usage
emailRegExp = RegExp.create("[a-z]+@[a-z]+.[a-z]+")
print(emailRegExp.test("not an email")) // false
print(emailRegExp.test("test@test.com")) // true