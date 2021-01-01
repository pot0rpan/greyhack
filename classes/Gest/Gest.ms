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

endsWith = function(str, query)
  if str.len >= query.len and str[-query.len:] == query then return true
  return false
end function

pluralize = function(num, str)
  if num == 1 then return num + " " + str
  return num + " " + str + "s"
end function

findNestedSrcPaths = function(dir)
  srcFiles = []
  testFiles = []
  for file in dir.get_files
    if endsWith(file.name, ".test.src") then
      testFiles.push(file.path)
    else if endsWith(file.name, ".src") then
      srcFiles.push(file.path)
    end if
  end for
  for _dir in dir.get_folders
    moreFiles = findNestedSrcPaths(_dir)
    srcFiles = srcFiles + moreFiles[0]
    testFiles = testFiles + moreFiles[1]
  end for
  return [srcFiles, testFiles]
end function

getSrcFilePaths = function(file)
  if file.is_folder then
    files = findNestedSrcPaths(file)
    srcPathsWithTests = []
    // Filter out src files with no associated test files in same dir
    for srcPath in files[0]
      testPath = srcPath.split(".")[:-1].join(".") + ".test.src"
      if files[1].indexOf(testPath) != null then srcPathsWithTests.push(srcPath)
    end for
    return srcPathsWithTests
  else if not file.is_binary and endsWith(file.name, ".src") and not endsWith(file.name, ".test.src") then
    return [file.path]
  end if
  return []
end function

runTests = function(srcPath)
  srcFile = comp.File(srcPath)
  numTests = 0

  // Get test source file
  testFileName = srcPath.split("/")[-1].split(".src")[0] + ".test.src"
  testFile = comp.File(parent_path(srcPath) + "/" + testFileName)
  if not testFile then
    error("No test file found, create <b>" + testFileName + "</b> in the same directory")
    return 0
  end if

  // Count number of tests in .test.src file
  // TODO: This is inaccurate if expect() is in a loop
  for line in testFile.get_content.split("\n")
    if line.indexOf("expect(") != null then numTests = numTests + 1
  end for
  if numTests == 0 then
    info("No tests found inside <b>" + testFileName + "</b>, skipping")
    return 0
  end if
  info("Running " + pluralize(numTests, "test"))

  // Concatenate sources together with Gest code
  outSrc = [gestPrintSrc, GEST_SRC, srcFile.get_content, testFile.get_content].join("\n")
  if outSrc.len > 80000 then
    error("Could not build test file for <b>" + srcPath + "</b>, file character limit exceeded")
    return 0
  end if

  // Build test runner file
  comp.touch(parent_path(srcFile.path), TMP_SRC_NAME)
  tmpFile = comp.File(parent_path(srcFile.path) + "/" + TMP_SRC_NAME)
  tmpFile.set_content(outSrc)
  buildRes = get_shell.build(tmpFile.path, parent_path(tmpFile.path))

  if buildRes.len then
    error("Build error, unable to test <b>" + srcPath)
  else
    // Actually run the tests
    get_shell.launch(tmpFile.path[:-4])
  end if

  // Cleanup temp src and binary test files
  tmpFile.set_content("0")
  get_shell.build(tmpFile.path, parent_path(tmpFile.path))
  tmpFile.set_content("")
  tmpFile.delete
  comp.File(tmpFile.path[:-4]).delete

  return numTests
end function


if params.len and ["-h","--help","help"].indexOf(params[0]) != null then
  print("Usage: <b>gest [opt: -v] [src file/dir]")
  print("Supply a single .src file or an entire directory to test")
  print("Directories are recursively searched for testable files")
  exit("If no src path is supplied, current directory is used")
end if

comp = get_shell.host_computer
verbose = false
hadError = false
numTests = 0
gestPrintSrc = GEST_QUIET_PRINT_SRC

// Handle verbose mode
if params.len and params[0] == "-v" then
  verbose = true
  gestPrintSrc = GEST_VERBOSE_PRINT_SRC
  params.pull
end if

if not verbose then clear_screen
print("<align=center><smallcaps><size=115%><b>Gest</b></size> v0.3.0")

// Get test path from user, or use current_path
testPath = current_path
if params.len then testPath = params[0]

// Load test entry file/dir
testPathFile = get_shell.host_computer.File(testPath)
if not testPathFile then error("Could not find <b>" + testPath, 1)

// Get all testable src files from entry file/dir
info("Discovering tests for <b>" + testPath + "</b>")
srcPaths = getSrcFilePaths(testPathFile)
if not srcPaths.len then error("No testable files found, <b>.test.src</b> files must be in the same directory as their <b>.src</b> files", 1)
info("Found " + pluralize(srcPaths.len, "file") + " to test")

// Run the tests
numFilesTested = 0
for srcPath in srcPaths[0:]
  i = srcPaths.indexOf(srcPath)
  info("[" + (i+1) + "/" + srcPaths.len + "] Preparing to test <b>" + srcPath + "</b>")
  numTestsRan = runTests(srcPath)
  numTests = numTests + numTestsRan
  if numTestsRan then numFilesTested = numFilesTested + 1 // Update numFiles count below
end for

// Done
if not hadError then
  print("Done. Ran <u>" + pluralize(numTests, "test") + "</u> covering <u>" + pluralize(numFilesTested, "file") + "</u> in <u>" + pluralize(str(time)[:4], "second"))
end if
