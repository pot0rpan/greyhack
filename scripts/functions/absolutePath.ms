absolutePath = function(path)
  if path[0] == "/" then return path
  if path == "." then return current_path

  currentPath = current_path
  targetPath = path

  if targetPath[:2] == "./" then
    // Handle `./` at beginning to signify current dir
    targetPath = targetPath[2:]
  else
    // Handle `../` at beginning to go up out of dirs
    while targetPath.len >= 3 and targetPath[:3] == "../"
      if targetPath.len > 3 then
        targetPath = targetPath[3:]
      else
        targetPath = ""
      end if
      if not currentPath then return null
      currentPath = currentPath.split("/")[:-1].join("/")
    end while
  end if

  // Handle going down into dirs
  for nested in targetPath.split("/")
    if nested.len then currentPath = currentPath + "/" + nested
  end for

  if not currentPath.len or currentPath[0] != "/" then currentPath = "/" + currentPath
  if currentPath.len > 1 and currentPath[1] == "/" then currentPath = currentPath[1:]

  if currentPath.indexOf("./") != null then return null
  return currentPath
end function

// // Usage (current_path = `/bin`)
// print(absolutePath("/etc/passwd")) // /etc/passwd
// print(absolutePath(".")) // /bin
// print(absolutePath("./test")) // /bin/test
// print(absolutePath("../test")) // /test
// print(absolutePath("../test/")) // /test
// print(absolutePath("../test/test")) // /test/test
// print(absolutePath("../../test")) // null - backtrack too far
// print(absolutePath("../bin/../test")) // null - invalid path
// print(absolutePath("../bin/./test")) // null - invalid path
