// https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Set

Set = { "_set": 0 }

Set._new = function()
  s = new Set
  s._set = []
  return s
end function

Set.size = function()
  return self._set.len
end function

Set.add = function(value)
  if self._set.indexOf(value) == null then self._set.push(value)
  return self
end function

Set.clear = function()
  self._set = []
end function

Set.delete = function(value)
  ix = self._set.indexOf(value)
  if ix == null then return false
  self._set = self._set[:ix] + self._set[ix+1:]
  return true
end function

Set.has = function(value)
  return self._set.indexOf(value) != null
end function

Set.values = function()
  return self._set[0:]
end function


// Usage
// set = Set._new
// set.add(1).add(2).add(3)

// print(set.has(2))     // true
// print(set.delete(2))  // true
// print(set.delete(2))  // false, already deleted
// print(set.has(2))     // false
// print(set.size)       // 2
// print(set.values)     // [1,3]
// set.clear()
// print(set.size)       // 0
// print(set.values)     // []