TMP_SRC_NAME = ".gesttmp.src"

GEST_QUIET_PRINT_SRC = "__print__ = @print
globals.print = function(_); return null; end function"

GEST_VERBOSE_PRINT_SRC = "__print__ = @print
globals.print = function(str)
  for line in str.split(""\n"")
    __print__(""<b>   </b>"" + line)
  end for
end function"

GEST_SRC = "GestExpect = { ""_description"": """", ""_result"": 0 }
GestExpect._fail = function(expected)
  __print__(""<color=red><b>FAILED: "" + self._description)
  __print__(""<b></b> Expected: <color=green><b>"" + expected)
  __print__(""<b></b> Received: <color=red><b>"" + self._result)
end function
GestExpect.toBe = function(expected)
  if self._result != expected then self._fail(expected)
  return self
end function
GestExpect.toBeType = function(expected)
  if typeof(self._result) != expected then
    self._result = typeof(self._result)
    self._fail(expected)
  end if
  return self
end function
GestExpect.toBeNull = function()
  if typeof(self._result) != ""null"" then self._fail(""null"")
  return self
end function
expect = function(description, result)
  res = new GestExpect
  res._description = description
  res._result = result
  return res
end function"

info = function(str)
  if globals.verbose then print(str)
end function

error = function(str, _exit = false)
  globals.hadError = true
  fn = @print
  if _exit then fn = @exit
  fn("<color=#ff0000>" + str)
end function


if params.len < 1 or params[-1][-4:] != ".src" then exit("Usage: gest [opt: -v] [src_file.src]")
verbose = false
gestPrintSrc = GEST_QUIET_PRINT_SRC

// Handle verbose mode
if params[0] == "-v" then
  verbose = true
  gestPrintSrc = GEST_VERBOSE_PRINT_SRC
  params.pull
else
  clear_screen
end if

print("Gest v0.2.0")
info("Discovering tests for <b>" + params[0] + "</b>...")
comp = get_shell.host_computer
numTests = 0
hadError = false

// Get source file
srcFile = comp.File(params[0])
if not srcFile then error("Source file not found", 1)

// Get test source file
testFileName = srcFile.path.split("/")[-1].split(".src")[0] + ".test.src"
testFile = comp.File(parent_path(srcFile.path) + "/" + testFileName)
if not testFile then error("No test file found, create <b>" + testFileName + "</b> in the same directory", 1)
info("Found test file <b>" + testFile.name)

// Count number of tests in .test.src file
for line in testFile.get_content.split("\n")
  if line.indexOf("expect(") != null then numTests = numTests + 1
end for
info("Found " + numTests + " tests, running...")

// Concatenate sources together with Gest code
outSrc = [gestPrintSrc, GEST_SRC, srcFile.get_content, testFile.get_content].join("\n")
if outSrc.len > 80000 then error("Could not build test file, character limit exceeded", 1)

// Build test runner file
comp.touch(parent_path(srcFile.path), TMP_SRC_NAME)
tmpFile = comp.File(parent_path(srcFile.path) + "/" + TMP_SRC_NAME)
tmpFile.set_content(outSrc)
buildRes = get_shell.build(tmpFile.path, parent_path(tmpFile.path))

if buildRes.len then
  error("Build error, exiting...")
else
  // Actually run the tests
  get_shell.launch(tmpFile.path[:-4]) // Fails silently, returns null either way
end if

// Cleanup
tmpFile.set_content("0")
get_shell.build(tmpFile.path, parent_path(tmpFile.path))
tmpFile.set_content("")
tmpFile.delete
comp.File(tmpFile.path[:-4]).delete

if not hadError then
  s = "s"
  if numTests == 1 then s = ""
  print("Done. Ran " + numTests + " test"+s + " in " + str(time)[:4] + " seconds")
end if
