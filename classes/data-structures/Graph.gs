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



// Usage
//      B
//     / \
//   /     \
// A         C
// | \     / |
// |  \   /  |
// |   \ /   |
// D----E----F

// g = Graph._new
// vertices = ["A", "B", "C", "D", "E", "F"]
// for v in vertices
//   g.addVertex(v)
// end for

// g.addEdge("A", "B")
// g.addEdge("A", "D")
// g.addEdge("A", "E")
// g.addEdge("B", "C")
// g.addEdge("D", "E")
// g.addEdge("E", "F")
// g.addEdge("E", "C")
// g.addEdge("C", "F")

// g.printGraph()
// print(g.bfs("F", "A"))
// print(g.dfs("A"))