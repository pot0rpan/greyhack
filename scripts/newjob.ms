// Usage: newjob OR newjob [folderName]

if params.len > 0 and (params[0] == "-h" or params[0] == "--help" or params[0] == "help") then
	exit("<b>Usage: newjob **OR** newjob [folderName]</b>")
end if
if params.len > 0 and params[0] == "config" then
	exit("Your config file can be found and edited at /home/" + active_user + "/Config/Newjob.txt")
end if

createConfigFile = function()
	print("Creating config file...")
	
	error = computer.touch(CONFIG_PATH, CONFIG_NAME)
	if not error == 1 then
		print("Error creating the config file")
		exit(error)
	else
		// Walk user through getting config info
		print("\nEnter the path of your jobs folder")
		while globals.jobsPath == ""
			globals.jobsPath = user_input("Example `/home/YOU/Desktop/jobs/`: ", false)
		end while
		
		print("\nEnter the filename to put your notes in")
		while globals.fileName == ""
			globals.fileName = user_input("Example `notes.txt`: ", false)
		end while
		
		print("\nEnter the filename of your template file in the path above")
		print("Or enter `null` to create empty files")
		while globals.templateName == ""
			globals.templateName = user_input("Example `template.txt`: ", false)
		end while
		
		// Clean input and save config info to config file
		cleanInput
		// TODO: do better
		computer.File(CONFIG_PATH + CONFIG_NAME).set_content("path:" + globals.jobsPath + "\nfilename:" + globals.fileName + "\ntemplate:" + globals.templateName)
	end if
end function

readConfig = function()	
	cfgMap = { "path": "jobsPath", "filename": "fileName", "template": "templateName" }
	
	for configItem in globals.configFile.content.split("\n")
		keyValue = configItem.split(":")
		globals[cfgMap[keyValue[0]]] = keyValue[1]
	end for
end function

// Correct input if not in correct format
cleanInput = function()
	if not globals.jobsPath[0] == "/" then globals.jobsPath = "/" + globals.jobsPath
	if not globals.jobsPath[-1] == "/" then globals.jobsPath = globals.jobsPath + "/"
	
	if globals.fileName[0] == "/" then globals.fileName = globals.fileName[1:]
	
	if globals.templateName[0] == "/" then globals.templateName = globals.templateName[1:]
end function


CONFIG_NAME = "Newjob.txt"
CONFIG_PATH = "/home/" + active_user + "/Config/"
computer = get_shell.host_computer
configFile = computer.File(CONFIG_PATH + CONFIG_NAME)
jobName = ""
jobsPath = ""
fileName = ""
templateName = ""


// Get values from config file or walk user through creation
if configFile then
	print("Config file found!")
	readConfig
else
	print("No config file found")
	createConfigFile
end if

// Get jobName
if params.len < 1 then 
	jobName = user_input("job folder name: ", false)
else
	jobName = params[0]
end if
if globals.jobName[0] == "/" then globals.jobName = globals.jobName[1:]

// Create folder
success = computer.create_folder(jobsPath, jobName)
if not success == 1 then exit("Error creating the job folder in " + globals.jobsPath)

// Create notes file
if not templateName == "null" then
	template = computer.File(jobsPath + templateName)
	print("Template found! Copying " + templateName)
	success = template.copy(jobsPath + jobName + "/", fileName)
	if not success == 1 then exit("Error copying template to folder")
else
	print("No template found, creating empty file")
	success = computer.touch(jobsPath + jobName + "/", fileName)
	if not success == 1 then exit("Error creating file in " + jobName + " folder")
end if

print("Done. Created " + jobsPath + jobName + "/" + fileName)
