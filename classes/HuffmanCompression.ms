// https://www.techiedelight.com/huffman-coding/

Node = { "ch": "", "freq": 0 }
Node.left = null
Node.right = null
Node.init = function(ch, freq, left = null, right = null)
  self.ch = ch
  self.freq = freq
  if left or right then
    self.left = left
    self.right = right
  end if
end function

isLeaf = function(root)
  return root.left == null and root.right == null
end function

encode = function(root, str, huffmanCode)
  if root == null then return

  if isLeaf(root) then
    _str = "1"
    if str.len then _str = str
    huffmanCode[root.ch] = _str
  end if

  encode(root.left, str + "0", huffmanCode)
  encode(root.right, str + "1", huffmanCode)
end function

decode = function(root, index, sb)
  if root == null then return index

  if isLeaf(root) then
    return [index, root.ch]
  end if

  index = index + 1

  if sb[index] == "0" then
    root = root.left
  else
    root = root.right
  end if

  return decode(root, index, sb)
end function

buildHuffmanTree = function(text)
  if not text or not text.len then return

  // Count frequency of appearance of each character and store it in a map
  freq = {}
  for c in text.values
    current = 0
    if freq.hasIndex(c) then current = freq[c]
    freq[c] = current + 1
  end for

  // Create priority queue of Nodes, lowest frequency == highest priority
  // * Actually just sort Node[] based on `freq` key
  pq = []
  for kv in freq
    _node = new Node()
    _node.init(kv.key, kv.value)
    pq.push(_node)
  end for
  pq.sort("freq")

  while pq.len != 1
    left = pq.pull
    right = pq.pull

    // Create new internal node with these 2 nodes as children,
    // and with frequency equal to the sum of the two nodes'
    // frequencies. Add the new node to the priority queue.
    sum = left.freq + right.freq
    _node = new Node
    _node.init(null, sum, left, right)
    pq.push(_node)
    pq.sort("freq")
  end while

  root = pq[0]

  huffmanCode = {}
  encode(root, "", huffmanCode)

  print("Huffman codes are: " + huffmanCode)
  print("Original string is: " + text)

  sb = ""
  for c in text.values
    sb = sb + huffmanCode[c]
  end for

  print("Encoded string is: " + sb)

  print("Decoded string is:")
  chars = []
  if isLeaf(root) then
    while root.freq - 1 > 0
      // Special case for input like a, aa, aaa
      root.freq = root.freq - 1
      chars.push(root.ch)
    end while
  else
    // Traverse tree again to decode
    index = -1
    while index < sb.len - 1
      res = decode(root, index, sb)
      index = res[0]
      if res.len > 1 then chars.push(res[1])
    end while
  end if
  print(chars.join(""))
end function

text = "Huffman coding is a data compression algorithm."
buildHuffmanTree(text)
