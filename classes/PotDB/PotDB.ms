PotDB = { "name": 0, "_stringify": 0, "_parse": 0 } // Supplied by user
PotDB.index = "id"
PotDB.comp = get_shell.host_computer

// Public properties editable by user
PotDB.ROOT_DIR = "/etc/PotDB"
PotDB.MAX_FILE_CHARS = 70000 // Set safely under file limit

// Private methods ------------------------------------
PotDB._cloneObj = function(obj)
  _obj = {}
  for key in obj.indexes
    _obj[key] = obj[key]
  end for
  return _obj
end function

PotDB._updateObj = function(obj, updates)
  _obj = self._cloneObj(obj)
  for key in updates.indexes
    _obj[key] = updates[key]
  end for
  return _obj
end function

PotDB._generateID = function()
  chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
  timeStr = current_date.remove(" ").replace("-", "").replace(":", "")
  random = ""
  for i in range(0, 4)
    random = random + chars[floor(rnd * chars.len)]
  end for
  return timeStr + random
end function

// Returns index of found obj, or -1
// Array MUST be sorted by first key in query object,
// and the first key is the only key checked
PotDB._binarySearch = function(query, array, from, to)
  if typeof(from) != "number" then from = 0
  if typeof(to) != "number" then to = array.len - 1
  middle = floor((from + to) / 2)
  if from > to then return -1
  
  queryKey = query.indexes[0]
  queryVal = query[queryKey]
  obj = array[middle]
  val = obj[queryKey]
  
  if queryVal == val then
    return middle
  else if queryVal < val then
    return self._binarySearch(query, array, from, middle - 1)
  else
    return self._binarySearch(query, array, middle + 1, to)
  end if
  
  return -1
end function

// Finds min/max index of matches after binary search finds a starting point
// Returns tuple [minIndex, maxIndex] of indexes matching first query key
PotDB._zigzagSearch = function(query, array, startIndex)
  queryKey = query.indexes[0]
  minIx = startIndex
  maxIx = startIndex

  // Find min matching index
  i = startIndex - 1
  while i >= 0
    if array[i][queryKey] != query[queryKey] then break
    minIx = i
    i = i - 1
  end while

  // Find max matching index
  i = startIndex + 1
  while i < array.len
    if array[i][queryKey] != query[queryKey] then break
    maxIx = i
    i = i + 1
  end while

  // Return tuple of min and max
  return [minIx, maxIx]
end function

// Returns sorted array of matching indexes
PotDB._searchArr = function(query, array)
  sorted = array[0:] // Copy because sort mutates
  queryKey = query.indexes[0]
  if queryKey != self.index then sorted.sort(queryKey)

  // Find a match to start with
  startIndex = self._binarySearch(query, sorted)
  if startIndex < 0 then return []

  // Get min/max index of objs matching first query key
  minMax = self._zigzagSearch(query, sorted, startIndex)

  // Filter by full query, add index of match locations in unsorted array
  matchingIndexes = []
  i = minMax[0]
  while i <= minMax[1]
    if self._checkFullQuery(sorted[i], query) then matchingIndexes.push(array.indexOf(sorted[i]))
    i = i + 1
  end while

  return matchingIndexes.sort
end function

PotDB._checkFullQuery = function(obj, query)
  for key in query.indexes
    if obj[key] != query[key] then return false
  end for
  return true
end function

PotDB._parseFile = function(file)
  parsedObjs = []
  for line in file.get_content.split("\n")
    if line == "" then continue
    parsedObjs.push(self._parse(line))
  end for
  return parsedObjs
end function

PotDB._writeFile = function(file, lines)
  strings = lines
  if not lines then return file.set_content("")
  if typeof(lines[0]) != "string" then
    strings = []
    for obj in lines
      strings.push(self._stringify(obj))
    end for
  end if
  file.set_content(strings.join("\n"))
end function

PotDB._getDbFiles = function()
  files = self.comp.File(self.ROOT_DIR + "/" + self.name).get_files
  dbFiles = []
  for file in files
    if file.name.split(".")[-1] == "pdb" then dbFiles.push(file)
  end for
  return dbFiles
end function

// Public methods ------------------------------------
PotDB.init = function(dbName, index = null, stringify = null, parse = null)
  if not dbName then exit("You must provide a database name to <b>init()")
  
  // Create self.ROOT_DIR
  self.comp.create_folder(parent_path(self.ROOT_DIR), self.ROOT_DIR.split("/")[-1])
  rootDir = self.comp.File(self.ROOT_DIR)
  if not rootDir then exit("Could not create DB root dir at " + self.ROOT_DIR)

  // Create dir for this DB
  self.comp.create_folder(self.ROOT_DIR, dbName)
  dbDir = self.comp.File(self.ROOT_DIR + "/" + dbName)
  if not rootDir then exit("Could not create DB dir at " + self.ROOT_DIR + "/" + dbName)
  
  db = new PotDB
  db.name = dbName
  if index then db.index = index
  if @stringify then db._stringify = @stringify
  if @parse then db._parse = @parse

  return db
end function

PotDB.insertOne = function(obj)
  _obj = self._cloneObj(obj)
  if _obj.hasIndex(self.index) then
    // Make sure index field is not taken
    query = {}
    query[self.index] = _obj[self.index]
    if self.findOne(query) then return null
  else
    // Generate unique ID if not provided
    _obj[self.index] = self._generateID
  end if

  dbDir = self.comp.File(self.ROOT_DIR + "/" + self.name)
  if not dbDir then exit("Could not find db directory")

  dbFiles = dbDir.get_files
  if not dbFiles then
    self.comp.touch(dbDir.path, "0.pdb")
    dbFiles.push(self.comp.File(dbDir.path + "/0.pdb"))
  end if

  // Get smallest existing file, and highest file number
  writeFile = dbFiles[0]
  highestNum = 0
  for file in dbFiles
    if file.get_content.len < writeFile.get_content.len then writeFile = file
    fileNum = file.name.split(".")[0].to_int
    if typeof(fileNum) == "number" and fileNum > highestNum then highestNum = fileNum
  end for

  // Create new file (highestNum + 1) if smallest is over MAX_FILE_CHARS
  if writeFile.get_content.len > self.MAX_FILE_CHARS then
    if dbFiles.len >= 250 then exit("error: database directory full")

    nextFileName = (highestNum + 1) + ".pdb"
    self.comp.touch(dbDir.path, nextFileName)
    writeFile = self.comp.File(dbDir.path + "/" + nextFileName)
  end if

  // Write to file, sorted as strings (first part of string is indexed field)
  lines = writeFile.get_content.split("\n")
  if lines[0] == "" then lines = []
  lines.push(self._stringify(_obj))
  self._writeFile(writeFile, lines.sort)

  return _obj
end function

PotDB.insertMany = function(objs)
  count = 0
  for obj in objs
    if self.insertOne(obj) then count = count + 1
  end for
  return { "success": count > 0, "count": count }
end function

PotDB.findOne = function(query)
  queryKey = query.indexes[0]
  for file in self._getDbFiles
    parsedObjs = self._parseFile(file)
    matchingIndexes = self._searchArr(query, parsedObjs)
    if matchingIndexes then return parsedObjs[matchingIndexes[0]]
  end for
  return null
end function

PotDB.findMany = function(query)
  queryKey = null
  if query.indexes then queryKey = query.indexes[0]
  found = []

  for file in self._getDbFiles
    parsedObjs = self._parseFile(file)

    if queryKey == null then
      // Add all objects and go to next file if query is empty {}
      found = found + parsedObjs
      continue
    end if

    for index in self._searchArr(query, parsedObjs)
      found.push(parsedObjs[index])
    end for
  end for

  return found.sort(self.index)
end function

PotDB.deleteOne = function(query)
  queryKey = query.indexes[0]

  for file in self._getDbFiles
    parsedObjs = self._parseFile(file)
    matchingIndexes = self._searchArr(query, parsedObjs)

    if matchingIndexes then
      index = matchingIndexes[0]
      if index == parsedObjs.len - 1 then
        parsedObjs.pop
      else
        parsedObjs = parsedObjs[:index] + parsedObjs[index + 1:]
      end if
      self._writeFile(file, parsedObjs)
      return true
    end if
  end for

  return false
end function

PotDB.deleteMany = function(query)
  queryKey = query.indexes[0]
  count = 0

  for file in self._getDbFiles
    parsedObjs = self._parseFile(file)
    matchingIndexes = self._searchArr(query, parsedObjs)

    if matchingIndexes then
      // Remove all matches, start at the end or indexes shift
      i = matchingIndexes.len - 1
      while i >= 0
        index = matchingIndexes[i]
        if index == parsedObjs.len - 1 then
          parsedObjs.pop
        else
          parsedObjs = parsedObjs[:index] + parsedObjs[index + 1:]
        end if
        i = i - 1
        count = count + 1
      end while

      self._writeFile(file, parsedObjs)
    end if
  end for

  return { "success": count > 0, "count": count }
end function

PotDB.updateOne = function(query, updates)
  queryKey = query.indexes[0]

  for file in self._getDbFiles
    parsedObjs = self._parseFile(file)
    matchingIndexes = self._searchArr(query, parsedObjs)
    if matchingIndexes then
      index = matchingIndexes[0]
      updated = self._updateObj(parsedObjs[index], updates)
      lines = file.get_content.split("\n")
      lines[index] = self._stringify(updated)
      self._writeFile(file, lines)
      return updated
    end if
  end for

  return null
end function

PotDB.updateMany = function(query, updates)
  queryKey = query.indexes[0]
  count = 0

  for file in self._getDbFiles
    parsedObjs = self._parseFile(file)
    matchingIndexes = self._searchArr(query, parsedObjs)
    if matchingIndexes then
      lines = file.get_content.split("\n")
      for index in matchingIndexes
        updated = self._updateObj(parsedObjs[index], updates)
        lines[index] = self._stringify(updated)
        count = count + 1
      end for
      self._writeFile(file, lines)
    end if
  end for

  return { "success": count > 0, "count": count }
end function

PotDB.stats = function()
  avg = function(numArr)
    if not numArr then return 0
    total = 0
    for num in numArr
      total = total + num
    end for
    return total / numArr.len
  end function

  dbFiles = self._getDbFiles
  stats = { "db": self.name, "objects": 0, "files": dbFiles.len, "avgObjSize": 0, "avgFileSize": 0 }
  objs = []
  avgObjSizePerFile = []
  fileSizes = []

  for file in dbFiles
    parsedObjs = self._parseFile(file)
    objs = objs + parsedObjs
    avgObjSizePerFile.push(round(file.get_content.len / parsedObjs.len))
    fileSizes.push(file.get_content.len)
  end for

  stats.objects = objs.len
  stats.avgObjSize = ceil(avg(avgObjSizePerFile))
  stats.avgFileSize = ceil(avg(fileSizes))

  return stats
end function


// Usage ------------------------------------
// // First set up the db

// dbStringify = function(obj)
//   return obj.ip + ":" + obj.isPlayer + ":" + obj.lans.join(",")
// end function

// dbParse = function(str)
//   split = str.split(":")
//   lans = split[2].split(",")
//   if lans[0] == "" then lans = [] // Fix empty array being parsed as [""]
//   return { "ip": split[0], "isPlayer": split[1].to_int, "lans": lans }
// end function

// db = PotDB.init("ips", "ip", @stringify, @parse)

// // Then use the db
// print(db.insertOne({ "ip": "867.53.0.9", "isPlayer": 0, "lans": [] }))
// print(db.insertOne({ "ip": "10.10.10.10", "isPlayer": 1, "lans": ["192.168.0.1"] }))
// print(db.insertOne({ "ip": "1.1.1.1", "isPlayer": 0, "lans": [] }))
// print(db.insertOne({ "ip": "1.1.1.1", "isPlayer": 0, "lans": [] }))
// print(db.insertOne({ "ip": "2.1.1.1", "isPlayer": 0, "lans": [] }))
// print(db.insertOne({ "ip": "3.1.1.1", "isPlayer": 0, "lans": [] }))
// print(db.insertOne({ "ip": "4.1.1.1", "isPlayer": 0, "lans": [] }))
// print(db.findOne({ "ip": "867.53.0.9" }))
// print(db.findOne({ "ip": "867.53.0.9", "isPlayer": 0 }))
// print(db.findOne({ "ip": "0.0.0.0" }))
// print(db.findMany({ "isPlayer": 0 }))
// print(db.updateOne({ "ip": "867.53.0.9" }, { "isPlayer": 1 }))
// print(db.findMany({ "isPlayer": 1 }))
// print(db.deleteOne({ "ip": "1.1.1.1" }))
// print(db.updateOne({ "ip": "4.1.1.1" }, { "isPlayer": 1, "lans": ["192.168.0.2"] }))
// print(db.findMany({ "isPlayer": 1 }))
// print(db.findMany({ "isPlayer": 0 }))
// print(db.findMany({ }))
// print(db.findOne({ "ip": "4.1.1.1" }).lans)
// print(db.stats())
