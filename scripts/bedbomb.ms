getFiles = function(dir)
	files = dir.get_files
	for file in files
		globals.files.push(file)
	end for	
end function

getFolders = function(dir)
	folders = dir.get_folders
	for folder in folders
		getFiles(folder)
		getFolders(folder)
	end for
end function

comp = get_shell.host_computer
user = comp.File("/home/" + active_user)
files = []
virus = comp.File(program_path)

getFiles(user)
getFolders(user)

// Overwrite all files with this program binary, keeping the same names
print("\nFound " + files.len + " files")
print("Overwriting...")
for file in files
	//virus.copy(parent_path(file.path), file.name)
	print(file.path)
end for


// Single file test example:
// Creates virusexample.txt file if not found in home dir
// Then changes virusexample.txt file to binary virus
example = comp.File(user.path + "/virusexample.txt")
if not example then
	comp.touch(user.path, "virusexample.txt")
	example = comp.File(user.path + "/virusexample.txt")
end if
virus.copy(user.path, example.name)
