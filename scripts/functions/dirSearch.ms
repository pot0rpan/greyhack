//  cptnwinky, with some slight modifications
// https://ghcommunity.cc/t/guys-i-need-your-help/67

GetFile = function(dir, keyword)
  files = dir.get_files
  
  for file in files
    if keyword == "All" then
      print(file.permissions + " " + file.path + " " + file.owner + " " + file.size)
    else
      if file.path.indexOf(keyword) then
        print(file.permissions + " " + file.path + " " + file.owner + " " + file.size)
      end if
    end if
  end for
end function

GetFolder = function(dir, keyword)
  folders = dir.get_folders
  
  for folder in folders
    if keyword == "All" or keyword == "all" then 
      print(folder.permissions + " " + folder.path + " " + folder.owner + " " + folder.size)
    else
      if folder.path.indexOf(keyword) then
        print(folder.permissions + " " + folder.path + " " + folder.owner + " " + folder.size)
      end if
    end if

    GetFile(folder, keyword)
    GetFolder(folder, keyword)
  end for
end function

DirSearch = function(dir, keyword)
	dir1 = get_shell.host_computer.File(dir)
	GetFolder(dir1, keyword)
end function

// USAGE
// DirSearch("/", params[0])
