TMP_SRC_NAME = ".gesttmp.src"
GEST_SRC = "GestExpect = { ""_description"": """", ""_result"": 0 }
GestExpect._fail = function(expected)
  print(""<color=red><b>FAILED: "" + self._description)
  print(""<b></b> Expected: <color=green><b>"" + expected)
  print(""<b></b> Received: <color=red><b>"" + self._result)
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

if params.len != 1 or params[0][-4:] != ".src" then exit("Usage: gest [src_file]")
clear_screen
print("Running tests...")
comp = get_shell.host_computer
numTests = 0

// Get source file
srcFile = comp.File(params[0])
if not srcFile then exit("Source file not found")

// Get test source file
testFileName = srcFile.path.split("/")[-1].split(".src")[0] + ".test.src"
testFile = comp.File(parent_path(srcFile.path) + "/" + testFileName)
if not testFile then exit("No test file found, create <b>" + testFileName + "</b> in the same directory")

// Count number of tests test source file
for line in testFile.get_content.split("\n")
  if line.indexOf("expect(") != null then numTests = numTests + 1
end for

// Concatenate sources together with Gest code
outSrc = [GEST_SRC, srcFile.get_content, testFile.get_content].join("\n")
if outSrc.len > 80000 then exit("Could not build test file, char limit exceeded")

// Build test runner file
comp.touch(parent_path(srcFile.path), TMP_SRC_NAME)
tmpFile = comp.File(parent_path(srcFile.path) + "/" + TMP_SRC_NAME)
tmpFile.set_content(outSrc)
get_shell.build(tmpFile.path, parent_path(tmpFile.path))

// Actually run the tests
get_shell.launch(tmpFile.path[:-4])

// Cleanup
tmpFile.set_content("0")
get_shell.build(tmpFile.path, parent_path(tmpFile.path))
tmpFile.set_content("")
tmpFile.delete
comp.File(tmpFile.path[:-4]).delete

print("Ran " + numTests + " tests in " + str(time)[:4] + " seconds")
