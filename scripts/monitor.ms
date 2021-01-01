getProcs = function()
  procs = []
  for p in get_shell.host_computer.show_procs.split("\n")
    if p.indexOf("USER") == 0 then continue
    split = p.split(" ")
    procs.push({ "pid": split[1].to_int, "user": split[0], "program": split[-1] })
  end for
  return procs
end function

killNewProcs = function(allowedProcs)
  for proc in getProcs
    isAllowed = false
    for allowed in allowedProcs
      if proc.pid == allowed.pid then isAllowed = true
      if [].indexOf(proc.program) != null then isAllowed = true
    end for
    if isAllowed then continue
    get_shell.host_computer.close_program(proc.pid)
    print("<color=red>Killed: " + proc.pid + " " + proc.user + " " + proc.program)
  end for
end function


print("Monitor: watching...")
allowedProcs = getProcs

while 1
  killNewProcs(allowedProcs)
  wait
end while
