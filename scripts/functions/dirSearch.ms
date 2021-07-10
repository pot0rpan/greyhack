//  cptnwinky, with some slight modifications
// https://ghcommunity.cc/t/guys-i-need-your-help/67

getFiles = function(dir, keyword = false)
  files = dir.get_files
	res = []
  for file in files
    if not keyword or file.path.indexOf(keyword) != null then
      type = "txt"
      if file.is_binary then type = "bin"
      description = file.permissions + " " + file.path + " " + file.owner + " " + file.group + " " + file.size + " " + type
      res.push({ "obj": file, "desc": description })
    end if
  end for
	return res
end function

getFolders = function(dir, keyword = false)
  folders = dir.get_folders
	res = []
  for folder in folders
    if not keyword or folder.path.indexOf(keyword) != null then
      description = folder.permissions + " " + folder.path + " " + folder.owner + " " + folder.group + " " + folder.size + " dir"
      res.push({ "obj": folder, "desc": description }) 
    end if
    res = res + getFiles(folder, keyword)
    res = res + getFolders(folder, keyword)
  end for
	return res
end function

dirSearch = function(rootDir, keyword = false)
	return getFolders(rootDir, keyword)
end function

// USAGE
// dirSearch("/", "passwd")
