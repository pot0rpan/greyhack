Array = {}

// @param {List} array List to work with
// @param {Function} callback Function to run on each element, returning new element value
// @return {List} New List after running callback on each element
Array.map = function(array, callback)
	_arr = []
	i = 0

	for el in array
		_arr.push(callback(el, i))
		i = i + 1
	end for
  
	return _arr
end function
// callback = function(el, i)
//   return el * 2
// end function
// map([1, 2, 3], callback) => [2, 4, 6]


// @param {List} array List to work with
// @param {Function} callback Function to run on each element, returning true or false
// @return {List} New List after filtering out elements where callback returns false
Array.filter = function(array, callback)
  _arr = []
  i = 0

  for el in array
    if callback(el, i) then _arr.push(el)
    i = i + 1
  end for

  return _arr
end function
// callback = function(el, i)
//   return el >= 2
// end function
// filter([1, 2, 3], callback) => [2, 3]

// @param {List} array List to work with
// @param {Function} callback Function to run on each element, returning new reduced value
// @param {Any} initialValue Value to start reducing from, default first element value
// @return {List} New List after running callback on each element
Array.reduce = function(array, callback, initialValue = null)
  accumulator = null
  index = 0
  
  if initialValue != null then
    accumulator = initialValue
  else
    accumulator = array[0]
    index = 1
  end if

  while index < array.len
    accumulator = callback(accumulator, array[index], index, array)
    index = index + 1
  end while

  return accumulator
end function
// callback = function(acc, el, i, array)
//   return acc + el
// end function
// reduce([1, 2, 3], callback) => [2, 3]

Array.find = function(array, callback)
  for el in array
    if callback(el, i) then return el
  end for
  return null
end function

Array.findIndex = function(array, callback)
  i = 0
  for el in array
    if callback(el, i) then return i
    i = i + 1
  end for
  return -1
end function

Array.includes = function(array, value)
  return array.indexOf(value) != null
end function
// includes([1, 2, 3], 2) => true

Array.includesSubstring = function(array, substr)
  for el in array
    if el.indexOf(substr) != null then return true
  end for
  return false
end function
// includesSubstring(["hello", "world"], "ello") => true

Array.indexOfSubstring = function(array, substr)
  for el in array
    if el.indexOf(substr) != null then return array.indexOf(el)
  end for
  return -1
end function
// indexOfSubstring(["hello", "world"], "ello") => 0

Array.flatten = function(array)
  flat = []
  for el in array
    if typeof(el) == "list" then
      flat = flat + self.flat(el)
    else
      flat.push(el)
    end if
  end for
  return flat
end function
// flatten([1, 2, [3, [4]]]) => [1, 2, 3, 4]

Array.unique = function(array)
  unique = {}
  for el in array
    unique[el] = true
  end for
  return unique.indexes
end function
// unique([1, 2, 3, 2]) => [1, 2, 3]

Array.of = function(length, value)
  if length < 1 then return []
  array = []
  for i in range(1, length)
    array.push(value)
  end for
  return array
end function
// of(4, 0) => [0, 0, 0, 0]


Object = {}

Object.assign = function(initialObj, assignObj)
  for key in assignObj.indexes
    initialObj[key] = assignObj[key]
  end for
  return initialObj
end function
// assign({}, {"a": 1}) => {"a": 1}
// assign({"a": 0, "c": 3}, {"a": 1, "b": 2}) => {"a": 1, "b": 2, "c": 3}

Object.is = function(obj, type)
  return typeof(obj) == type
end function
// is(get_shell, "shell") => true

Object.deepEqual = function(a, b)
  if a.len != b.len then return false // Quick, easy check
  for key in a.indexes + b.indexes
    if not b.hasIndex(key) or not a.hasIndex(key) or a[key] != b[key] then return false
  end for
  return true
end function
// deepEqual({"a": 1}, {"a": 1}) => true


Math = {}

Math.min = function(a, b)
  if a < b then return a
  return b
end function

Math.max = function(a, b)
  if a > b then return a
  return b
end function

Math.clamp = function(num, min, max)
  if num < min then return min
  if num > max then return max
  return num
end function

Math.avg = function(numArr)
  if not numArr then return 0
  total = 0
  for num in numArr
    total = total + num
  end for
  return total / numArr.len
end function

Math.median = function(numArr)
  if not numArr then return 0
  sorted = numArr[0:]
  sorted.sort
  return sorted[floor(numArr.len / 2)]
end function


General = {}

// getAcksNeeded(100) => 3000
General.getAcksNeeded = function(pwr)
  return 300000 / pwr
end function

General.getRootDir = function(file)
  _file = file
  while _file.parent
    _file = _file.parent
  end while
  return _file
end function

General.getAllFiles = function(rootDir)
  files = rootDir.get_files + rootDir.get_folders
  for folder in rootDir.get_folders
    files = files + self.getAllFiles(folder)
  end for
  return files
end function

General.getFiles = function(rootDir, query)
  files = []
  for file in rootDir.get_files + rootDir.get_folders
    if file.path.indexOf(query) != null then files.push(file)
  end for
  for folder in rootDir.get_folders
    files = files + self.getFiles(folder)
  end for
  return files
end function

General.getRandomIp = function()
  // 1-223.0-255.0-255.0-255
  octets = []
  for i in range(0, 3)
    if i == 0 then
      octets.push(ceil(rnd * 223))
    else
      octets.push(floor(rnd * 256))
    end if
  end for
	return octets.join(".")
end function

General.formatColumns = function(text, sep = " ")
  getLen = function(text)
    length = 0
    tags = []
    for ch in text
      if ch == "<" then tags.push(ch)
      if not tags then length = length + 1
      if ch == ">" then tags.pop
    end for
    return length
  end function

  newLine = char(10)
  lines = text.split(newLine)
  colLens = []

  for line in lines
    cols = line.split(sep)
    i = 0
    while i < cols.len
      col = cols[i]
      colLen = getLen(col)
      if colLens.len <= i then colLens.push(0)
      if colLen > colLens[i] then colLens[i] = colLen
      i = i + 1
    end while
  end for

  out = []
  for line in lines
    cols = line.split(sep)
    i = 0
    words = []
    while i < cols.len
      col = cols[i]
      colLen = getLen(col)
      pad = " " * (colLens[i] - colLen)
      words.push(col + pad)
      i = i + 1
    end while
    out.push(words.join(" "))
  end for
  return out.join(newLine)
end function

// parseMapCredentials("/root/Config/Map.conf") => [{ip, user, pass}]
General.parseMapCredentials = function(mapFile)
	credsArr = mapFile.get_content.replace("""", "").replace("{", "").replace("}", "").replace("[", "").replace("]", "").remove("accounts:").split(",")[:-1]
	
	creds = []
	i = 0
	while i < credsArr.len
		cred = {}
		cred.user = credsArr[i].split(":")[-1]
		cred.ip = credsArr[i + 1].split(":")[-1]
		cred.pass = credsArr[i + 2].split(":")[-1]
		creds.push(cred)
		i = i + 3
	end while

	return creds
end function

General.loadLibrary = function(libName)
	paths = [current_path, "/home/guest", "/lib"]
	for p in paths
		lib = include_lib(p + "/" + libName)
		if lib then return lib
	end for
	return null
end function

General.isAParam = function(param, insensitive = false)
	for p in params
		if (insensitive and p.lower == param.lower) or (not insensitive and p == param) then return true
	end for
	return false
end function

General.createHr = function(len = 24, char = "=")
  return char * len
end function

General.scanMetaLib = function(metaLib)
  mems = Metaxploit.scan(metaLib)
  vulns = []
  for mem in mems
    scanRes = Metaxploit.scan_address(metaLib, mem)
    _vals = scanRes.split("Unsafe check: ")[1:]
    for _val in _vals
      val = _val.split("<b>")[1].split("</b>")[0]
      vulns.push({ "mem": mem, "val": val })
    end for
  end for
  return vulns
end function

// @param {any} condition Value to check truthiness of
// @param {[any, any?] | any} trueExp Value or list of value and optional accessor key(s)
// @param {[any, any?] | any} falseExp Value or list of value and optional accessor key(s)
General.ternary = function(condition, trueExp, falseExp)
  exp = falseExp
  if condition then exp = trueExp
  if typeof(exp) != "list" then return exp
  val = exp.pull
  while exp
    val = val[exp.pull]
  end while
  return val
end function
// list = [1, 2, 3]
// ternary(list.len, [list, 0], ["list too short"]) => 1
// list = []
// ternary(list.len, [list, 0], ["list too short"]) => "list too short"
// map = { "nums": [1, 2, 3] }
// ternary(map.nums.len, [map, "nums", 0], ["no "])

// @param {string[]} paths List of path parts to join
General.pathJoin = function(paths)
  path = []

  for parts in paths
    for part in parts.split("/")
      if part then path.push(part)
    end for
  end for

  path = path.join("/")
  if paths[0][0] == "/" then path = "/" + path
  return path
end function
// pathJoin(["/root/Desktop/", "/dir/file.txt"]) => "/root/Desktop/dir/file.txt"
// pathJoin(["/root", "Desktop", "dir", "file.txt"]) => "/root/Desktop/dir/file.txt"
// pathJoin(["root", "Desktop", "dir", "file.txt"]) => "root/Desktop/dir/file.txt"

// @param {string} path Absolute path of file to create
// @param {Computer?} comp Computer to create file on
General.touch = function(path, comp = get_shell.host_computer)
  dir = path.split("/")[:-1].join("/")
  name = path.split("/")[-1]
  comp.touch(dir, name)
  return comp.File(path) // File | null
end function
// touch("/root/")

General.writeFile = function(path, content, comp = get_shell.host_computer)
  file = self.touch(path, comp)
  file.set_content(content)
end function

Metaxploit = { "mx": include_lib("/lib/metaxploit.so") }

Metaxploit.scanLib = function(metaLib)
  summarizeRequirements = function(reqs)
    _reqs = []
    for req in reqs
      if req.indexOf("namespace") != null then
        split = req.split("<b>")
        lib = split[1].split("</b>")[0]
        version = split[2].split("</b>")[0]
        _reqs.push(lib + " v" + version)
      else if req.indexOf("root") != null then
        _reqs.push("Active root user")
      else if req.indexOf("an active") != null then
        _reqs.push("Active user")
      else if req.indexOf("registered") != null then
        num = req.split(" ")[-1].replace(".", "")
        _reqs.push(num + " registered users")
      else if req.indexOf("port forwarding") != null then
        num = req.split(" ")[0]
        _reqs.push(num + " ports forwarded")
      else if req.indexOf("existing connection") != null then
        _reqs.push("In local network")
      else
        _reqs.push(req)
      end if
    end for
    return _reqs
  end function

  mems = self.mx.scan(metaLib)
  results = []

  for mem in mems
    scanRes = self.mx.scan_address(metaLib, mem)
    _vals = scanRes.split("Unsafe check: ")[1:]
    for _val in _vals
      val = _val.split("<b>")[1].split("</b>")[0]
      reqs = _val.split("Buffer overflow.")[1].trim.replace("* ", "").split("\n")
      if reqs[0] == "" then reqs = []
      results.push({ "mem": mem, "val": val, "reqs": summarizeRequirements(reqs) })
    end for
  end for

  return results
end function
// scanLib(metaLib) => []

// @param {String} ipOrPath Target IP or local lib path
// @param {Number} port Port number if targeting IP
Metaxploit.scan = function(ipOrPath, port = 0)
  metaLib = null
  if is_valid_ip(ipOrPath) then
    // Remote
    netSession = self.mx.net_use(ipOrPath, port)
    if netSession then metaLib = netSession.dump_lib
  else
    // Local
    metaLib = self.mx.load(ipOrPath)
  end if
  
  if not metaLib then return null
  return self.scanLib(metaLib)
end function
// scan("1.2.3.4") => []
// scan("1.2.3.4", 22) => []
// scan("/lib/crypto.so") => []
