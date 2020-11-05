# PotDB

PotDB is a self-managed, auto-scaling database for storing Maps in GreyScript. It handles sorting/indexing as well as file splitting to stay under file character limit.

## Usage

```lua
// Initialize the database
db = new PotDB

// Customize any properties you want, all are optional
db.ROOT_DIR = "/root/dbs"
db.MAX_FILE_CHARS = 10000

// Implement _stringify and _parse methods to work with your data
db._stringify = function(obj)
  return obj.ip + ":" + obj.isPlayer
end function

db._parse = function(str)
  split = str.split(":")
  return { "ip": split[0], "isPlayer": split[1].to_int }
end function

// Initialize with DB name and optional primary key
db.init("ips", "ip")
// void

// Use the database
db.insertOne({ "ip": "867.53.0.9", "isPlayer": 0 })
// { "ip": "867.53.0.9", "isPlayer": 0 }

db.insertOne({ "ip": "1.1.1.1", "isPlayer": 1 })
// { "ip": "1.1.1.1", "isPlayer": 1 }

db.findOne({ "ip": "867.53.0.9" })
// { "ip": "867.53.0.9", "isPlayer": 0 }

db.findMany({ "isPlayer": 0 })
// [{ "ip": "867.53.0.9", "isPlayer": 0 }]

db.findMany({})
// [{ "ip": "1.1.1.1", "isPlayer": 1 }, { "ip": "867.53.0.9", "isPlayer": 0 }]

db.updateOne({ "ip": "867.53.0.9" }, { "isPlayer": 1 })
// { "ip": "867.53.0.9", "isPlayer": 1 }

db.deleteOne({ "ip": "1.1.1.1" })
// true

db.deleteOne({ "ip": "1.1.1.1" })
// false

db.findMany({})
// [{ "ip": "867.53.0.9", "isPlayer": 1 }]
```

### Public Properties

Both properties are optional and have default fallbacks. But _they should only be changed **before** `db.init()` is called_.

- `ROOT_DIR`
  - Root directory to store the DB files in
  - A new directory will be created inside with the database name
- `MAX_FILE_CHARS`
  - Max characters per file before creating new one

### Public Methods

- `init(dbName, primaryKeyName?) => void`
  - Initialize the database for usage
  - Primary key defaults to `id` if not supplied
  - _Must be called before any other methods_
- `insertOne(object) => object | null`
  - Insert one object into the database
  - Returns `null` if primary key already exists
  - If no primary key is supplied, one will be generated
- `insertMany(object[]) => { "success": bool, "count": int }`
  - Insert many objects into the database
- `findOne(query) => object | null`
  - Find first object matching `query`
  - Any number of `query` keys can be used for more specificity
- `findMany(query) => object[]`
  - Find all objects matching `query`
  - Any number of `query` keys can be used for more specificity
  - Returns all objects if query is empty like `{}`
  - Found objects are sorted by the primary key
- `updateOne(query, updates) => object | null`
  - Apply changes in `updates` to first object matching `query`
  - Any number of `query` keys can be used for more specificity
- `deleteOne(query) => bool`
  - Delete first object matching `query`
  - Any number of `query` keys can be used for more specificity

### Helper Methods

These **must** be implemented before using any public methods. This allows PotDB to work with Maps of any shape tailored to your use case.

- `_stringify(object) => string`
  - Convert your object into a string representation
  - The first segment of the string **must** be the primary key for indexing to work
- `_parse(string) => object`
  - Convert a string representation to its original object
