// @param {Map} opts Map of arguments and their types
// @param {Map?} aliases Map of aliases and their opt key, empty by default
// @param {List?} argv List of arguments to parse, `params` by default
// @return {Map | String} Map of parsed arguments or error string
argParse = function(opts, aliases = {}, argv = [])
  if not opts then return "no argument options specified"

  TYPES = ["string", "number", "boolean"]
  result = { "_": [] }

  // Verify valid `opts`
  for key in opts.indexes
    if not key then return "argument key cannot be an empty string"
    if key[0] != "-" then return "argument key must start with `-`"
    if key.len == 1 then return "argument key must have a name, singular `-` keys are not allowed"
    if key[1] != "-" and key.len > 2 then return "short argument keys (with a single hyphen) must have only one character"

    if TYPES.indexOf(opts[key]) < 0 then return "invalid type: " + opts[key]
  end for

  // Verify valid `aliases`
  for key in aliases.indexes
    if not opts.hasIndex(aliases[key]) then return "invalid alias: " + aliases[key]
  end for

  // Read args
  i = 0
  while i < argv.len
    argParts = argv[i].split("=")
    argKey = argParts.pull

    if argParts and argKey[:2] != "--" then return "invalid usage, `=` can only be used with --longhand arguments"

    if aliases.hasIndex(argKey) then
      argKey = aliases[argKey]
    else if not opts.hasIndex(argKey) then
      // Unknown arg
      result._.push(argKey)
      i = i + 1
      continue
    end if

    type = opts[argKey]

    if type == "boolean" then
      result[argKey] = true
    else
      nextArg = null

      if argParts then
        nextArg = argParts.pull
      else if argv.hasIndex(i + 1) then
        i = i + 1
        nextArg = argv[i]
      else
        return "no value provided for argument: " + argKey + ", expected: " + type
      end if

      if opts.hasIndex(nextArg) or aliases.hasIndex(nextArg) then return "invalid value provided for argument: " + argKey + ", expected: " + type

      if type == "number" then
        result[argKey] = val(nextArg)
      else
        result[argKey] = nextArg
      end if
    end if

    i = i + 1
  end while

  return result
end function


// opts = { "--save": "boolean", "--out": "string", "-n": "number" }
// aliases = { "-s": "--save", "-o": "--out" }

// print(argParse(opts, aliases, ["--save", "-o", "file.txt"]))
// print(argParse(opts, aliases, ["-s", "--out", "file.txt"]))
// print(argParse(opts, aliases, ["-s", "--out", "--save"]))
// print(argParse(opts, aliases, ["-s", "--out", "--file.txt"]))
// print(argParse(opts, aliases, ["-s", "--out"]))
// print(argParse(opts, aliases, ["-s", "-v"]))
// print(argParse(opts, aliases, ["-s", "-v", "-n", "-1"]))
// print(argParse(opts, { "-s": "--sAve" }, []))
// print(argParse(opts, aliases, ["--out=file.txt"]))
// print(argParse(opts, aliases, ["-o=file.txt"]))
// print(argParse(opts, aliases, []))
