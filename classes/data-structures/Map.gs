// https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Map

Map = { "_map": {} }

Map._new = function()
  m = new Map
  m._map = {}
  return m
end function

Map.size = function()
  return self._map.len
end function

Map.set = function(key, value)
  self._map[key] = value
  return self
end function

Map.clear = function()
  self._map = {}
end function

Map.delete = function(key)
  return self._map.remove(key)
end function

Map.has = function(key)
  return self._map.hasIndex(key)
end function

Map.keys = function()
  return self._map.indexes
end function

Map.values = function()
  return self._map.values
end function

Map.entries = function()
  arr = []
  for entry in self._map
    arr.push([entry.key, entry.value])
  end for
  return arr
end function

// Usage
// map = Map._new
// map.set(1, "a").set(2, "b").set(3, "c")

// print(map.has(2))     // true
// print(map.delete(2))  // true
// print(map.delete(2))  // false, already deleted
// print(map.has(2))     // false
// print(map.size)       // 2
// print(map.keys)       // [1,3]
// print(map.values)     // ["a","c"]
// print(map.entries)    // [[1,"a"], [3,"c"]]
// map.clear()
// print(map.size)       // 0
// print(map.values)     // []