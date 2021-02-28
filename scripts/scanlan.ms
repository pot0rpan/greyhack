// import ../classes/data-structures/Graph.gs

Graph = { "isDirected": 0, "adjList": 0 }

Graph._new = function(isDirected = false)
  g = new Graph
  g.isDirected = isDirected
  g.adjList = {}
  return g
end function

Graph.addVertex = function(v)
  if not self.adjList.hasIndex(v) then self.adjList[v] = []
end function

Graph.addEdge = function(v, w)
  if self.adjList[v].indexOf(w) == null then self.adjList[v].push(w)
  if not self.isDirected and self.adjList[w].indexOf(v) == null then self.adjList[w].push(v)
end function

Graph.printGraph = function()
  for key in self.adjList.indexes
    values = self.adjList[key]
    print(key + " -> " + values.join(", "))
  end for
end function

Graph.bfs = function(goal, root)
  adj = self.adjList
  if not adj.hasIndex(goal) then return false
  if goal == root then return { "distance": 0, "path": [goal] }

  queue = []
  queue.push(root)

  discovered = {} // was []
  discovered[root] = true

  edges = {} // was []
  edges[root] = 0

  predecessors = {} // was []
  predecessors[root] = null

  buildPath = function(goal, root, predecessors)
    stack = []
    stack.push(goal)

    u = predecessors[goal]

    while u != root
      stack.push(u)
      u = predecessors[u]
    end while

    stack.push(root)
    stack.reverse
    return stack
  end function

  while queue.len
    v = queue.pull

    if v == goal then
      return { "distance": edges[goal], "path": buildPath(goal, root, predecessors) }
    end if

    i = 0
    while i < adj[v].len
      if not discovered.hasIndex(adj[v][i]) then
        discovered[adj[v][i]] = true
        queue.push(adj[v][i])
        edges[adj[v][i]] = edges[v] + 1
        predecessors[adj[v][i]] = v
      end if
      i = i + 1
    end while
  end while

  return false
end function

Graph.dfs = function(startingVertex)
  _dfs = function(vertex, visited)
    results = []
    visited[vertex] = true
    results.push(vertex)

    for neighbor in self.adjList[vertex]
      if not visited.hasIndex(neighbor) then results = results + _dfs(neighbor, visited)
    end for

    return results
  end function
  
  return _dfs(startingVertex, {})
end function

Graph.size = function(params)
  return self.adjList.len
end function


// Utils ----------------------------------
_white = function(text)
  return "<color=white>" + text + "</color>"
end function

_blue = function(text)
  return "<color=#4488ff>" + text + "</color>"
end function

_red = function(text)
  return "<color=#ff4488>" + text + "</color>"
end function

_grey = function(text)
  return "<color=#aaaaaa>" + text + "</color>"
end function

colorLines = function(string, colorFunc, headingColorFunc = null)
  if not @headingColorFunc then headingColorFunc = @colorFunc
  lines = []
  for line in string.split("\n")
    if string.split("\n").indexOf(line) == 0 then
      lines.push(headingColorFunc(line))
    else
      lines.push(colorFunc(line))
    end if
  end for
  return lines.join("\n")
end function

// o
//  \
//   o —— o ———— o
//   |\   |`—— o
//   o o  o

printBanner = function()
  pad = "<b></b>" + (" " * 3)
  lines = []
  lines.push("     o      o-o  o-o  o o   o   o     o o   o     o  ")
  lines.push("     |     |    /    / \|\  |   |    / \|\  |      \ ")
  lines.push("  o--o      o--o    o---o \ |   |   o---o \ |       o")
  lines.push(" /|            |\   |   |  \|   |   |   |  \|      /|")
  lines.push("o o        o--o  o--o   o   o   o---o   o   o     o o")
  print(pad)
  for line in lines
    print(pad + _blue(line.replace("o", _white("o"))))
  end for
  print(pad + _white("                          v1.0"))
  print(pad)
end function

isSameSubnet = function(lanA, lanB)
  subA = lanA.split(".")[:-1].join(".")
  subB = lanB.split(".")[:-1].join(".")
  return subA == subB
end function

printHeading = function(text)
  printMid = function(text, lightenText = true)
    padLen = (bar.len - text.len - 2) / 2
    if lightenText then text = _white(text)
    print(_grey("|" + (" "*floor(padLen)) + text + (" "*ceil(padLen)) + "|"))
  end function
  
  bar = "=" * SCREEN_WIDTH
  print(_grey(bar))
  printMid(text)
  printMid(get_router.public_ip + " — " + get_shell.host_computer.local_ip, false)
  print(_grey(bar))
end function

removeDuplicateStrs = function(strs)
  filtered = []
  for s in strs
    if filtered.indexOf(s) == null then
      filtered.push(s)
    end if
  end for
  return filtered
end function

buildPortStr = function(hub, port)
  num = port.port_number
  status = "X"
  if port.is_closed then status = "-"
  lan = port.get_lan_ip

  _info = hub.port_info(port) // CRASH if split is not separate???
  if not _info then info = ["unknown","unknown"]
  info = _info.split(" ")

  service = info[0]
  version = info[1]
  forwarded = "X"
  forwardedPort = hub.ping_port(port.port_number)
  if not forwardedPort or forwardedPort.is_closed then
    forwarded = "-"
  end if
  return num + " " + forwarded + " " + status + " " + service + " " + version + " " + lan
end function

ScanLan = function(graph, ip = null, hubLans = [])
  if not ip then
    ip = get_router.public_ip
  else
    print(_blue("Scanning subnet at " + ip))
  end if

  hub = get_router(ip)
  type = "router"
  if not hub then
    hub = get_switch(ip)
    type = "switch"
  end if
  if not hub then return print(_red("Could not connect to " + ip))

  isTop = false
  if not hubLans then
    hubLans = [hub.local_ip]
    graph.addVertex(hub.local_ip)
    isTop = true
  end if

  nmapStrs = ["0 x x " + type + " " + hub.kernel_version + " " + hub.local_ip]
  for port in hub.used_ports
    if not port then continue
    if isTop or isSameSubnet(hub.local_ip, port.get_lan_ip) then nmapStrs.push(buildPortStr(hub, port))
  end for

  for lanIp in hub.devices_lan_ip
    if lanIp == hub.local_ip then continue
    graph.addVertex(lanIp)
    graph.addEdge(hub.local_ip, lanIp)
    ports = hub.device_ports(lanIp)
    if ports and typeof(ports) == "list" then
      for port in ports
        if isTop or isSameSubnet(hub.local_ip, port.get_lan_ip) then nmapStrs.push(buildPortStr(hub, port))        
        if port.port_number == 8080 and hubLans.indexOf(lanIp) == null then
          hubLans.push(lanIp)
          subTree = ScanLan(graph, lanIp, hubLans)
        end if
      end for
    else
      nmapStrs.push("- - - - - " + lanIp)
    end if
  end for

  print(_grey("=" * SCREEN_WIDTH))
  if ip == hub.local_ip then
    print(_blue("Subnet at " + ip))
  else
    print(_blue("Router at " + hub.local_ip + " (" + _white(ip) + ")"))
  end if

  if hub.firewall_rules.len then
    print("\n" + _red("Firewall Detected:"))
    heading = "ACTION PORT SOURCE DEST\n"
    print(colorLines(format_columns(heading + hub.firewall_rules.join("\n")), @_grey, @_white))
  end if

  print("<b> </b>")
  heading = "PORT FORWARDED OPEN SERVICE VERSION LAN\n"
  print(colorLines(format_columns(heading + removeDuplicateStrs(nmapStrs).join("\n")), @_grey, @_white))
end function

findRoute = function(graph)
  start = user_input(_white("Source LAN, Enter for current > "))
  if start == "" then start = get_shell.host_computer.local_ip
  if not is_lan_ip(start) then return print("\n" + _red("Invalid LAN"))
  target = user_input(_white("Destination LAN > "))
  if not is_lan_ip(target) then return print("\n" + _red("Invalid LAN"))
  route = graph.bfs(target, start)

  if not route then return print("\n" + _red("Target unreachable or invalid"))

  arrow = _grey("'—— ")
  pathGraph = []
  for lan in route.path
    if not pathGraph then
      pathGraph.push(_white(lan))
    else if pathGraph.len == 1 then
      pathGraph.push(_white(arrow + lan))
    else
      pathGraph.push(_white(("    " * (pathGraph.len - 1)) + arrow + lan))
    end if
  end for

  s = "s"
  if route.distance == 1 then s = ""
  print("\n" + _blue("Target is " + route.distance + " node" + s + " away"))
  print("\n" + pathGraph.join("\n"))
end function

initScan = function()
  graph = Graph._new
  start = time
  printHeading("NETWORK SCAN")
  print(_white("Scan initiated at " + current_date.split(" ")[1]))
  print(_white("Starting network scan of " + get_router.public_ip))
  print(_white("Scan initiated from " + get_shell.host_computer.local_ip))
  print(_grey("=" * SCREEN_WIDTH))

  ScanLan(graph)

  print(_grey("=" * SCREEN_WIDTH))
  print(_blue("Scan completed in " + round(time - start, 1) + " seconds"))
  print(_blue(graph.size + " nodes found"))

  return graph
end function

printLanTree = function(graph)
  // heading = []
  // heading.push("o              ")
  // heading.push(" \             ")
  // heading.push("  o —— o ———— o")
  // heading.push("  |\   |`—— o  ")
  // heading.push("  o o  o       ")
  // heading.push(" ")
  // for line in heading
  //   print(_blue(line.replace("o", _white("o"))))
  // end for

  nodes = graph.dfs(get_router.local_ip)
  pad1 = "'—— "
  pad2 = (" " * pad1.len) + pad1
  i = 0
  while i < nodes.len
    node = nodes[i]
    if i == 0 then
      print(_white(node))
    else if isSameSubnet(node, nodes[0]) then
      print(_white(pad1 + node)) // 192.168.0.2
    else if isSameSubnet(node, nodes[i-1]) then
      print(_white(pad2 + node))
    else
      print(_white(pad1 + node))
    end if      
    i = i + 1
  end while
end function


printBanner
wait(0.5)
SCREEN_WIDTH = 62
graph = initScan

while true
  printHeading("MAIN MENU")
  options = ["[1] Show LAN tree", "[2] Find route to target", "[3] Rescan network", "[4] Clear screen", "[5] Exit"]
  for opt in options
    print(_white(opt))
  end for
  opt = user_input(_white("> ")).to_int
  if opt == 1 then
    printHeading("LAN TREE")
    printLanTree(graph)
  else if opt == 2 then
    printHeading("TRACE ROUTE")
    findRoute(graph)
  else if opt == 3 then
    globals.graph = initScan
  else if opt == 4 then
    clear_screen
  else if opt == 5 then
    exit
  end if
end while
