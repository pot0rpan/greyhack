if params.len < 1 then exit("Usage <b>stringify [/path/to/file]")

// Change `NEWLINE` to something that does not exist anywhere in the source file
// Then copy output to a real text editor to find and replace with actual `\n`
NEWLINE = "@_@"
srcPath = params[0]

srcFile = get_shell.host_computer.File(srcPath)
if not srcFile then exit("Source file not found")
destDir = srcFile.parent

outFilename = "min." + srcPath.split("/")[-1]
get_shell.host_computer.touch(destDir.path, outFilename)
destFile = get_shell.host_computer.File(destDir.path + "/" + outFilename)

lines = srcFile.content.split("\n")
cleanLines = []
for line in lines
  cleanLines.push(line.trim.replace("""", """""").replace("\n", NEWLINE))
end for
output =  "stringified = """ + cleanLines.join(NEWLINE) + """"

if destFile and destFile.set_content(output) == 1 then
  print("Saved output to " + destFile.path)
else
  print("Could not write to destination file")
end if
