StylesInit = function(registerGlobally = false)
  globals.Styles = { "_print": @print }

  Styles.decToHex = function(dec)
    hexVals = "0123456789abcdef"
    parts = []
    wholes = dec
    remainder = 420
    while remainder > 0
      remainder = wholes % 16
      wholes = floor(wholes / 16)
      parts.push(hexVals[remainder])
    end while
    parts.reverse
    // Format to 2 digits
    if parts.len == 1 then parts = ["0"] + parts
    if parts.len > 2 then parts = parts[-2:]
    return parts.join("")
  end function

  Styles.rgbToHex = function(rgb)
    hexes = []
    for i in range(0, rgb.len - 1)
      dec = rgb[i]
      if i == 3 then dec = floor(dec * 255) // Turn 0-1 into 0-255
      hexes.push(Styles.decToHex(dec))
    end for
    return hexes.join("")
  end function

  Styles.style = function(style, text, format = true)
    tags = {}
    tags.bold = "b"
    tags.escape = "noparse"
    tags.italic = "i"
    tags.lower = "lowercase"
    tags.smallcaps = "smallcaps"
    tags.strike = "s"
    tags.sub = "sub"
    tags.sup = "sup"
    tags.underline = "u"
    tags.upper = "uppercase"
    // These need values
    tags.align = "align"
    tags.indent = "indent"
    tags.kerning = "cspace"
    tags.mark = "mark"
    tags.size = "size"
    tags.width = "width"
    tags.pos = "pos"
    tagVal = null

    if not format then return "<color=" + style + ">" + text + "</color>"

    if typeof(style) == "list" then
      if style.len == 2 then
        // Handle [tag,value]
        tagVal = style[1]
        style = style[0]
        if style == "mark" then
          // Convert rgb(a) and hex to hexa for mark to work
          if typeof(tagVal) == "list" then tagVal = Styles.rgbToHex(tagVal)
          if tagVal.len == 6 then tagVal = tagVal + "ff"
          tagVal = "#" + tagVal
        end if
      else
        // Handle [r,g,b,a?]
        style = Styles.rgbToHex(style)
      end if
    end if

    if tags.hasIndex(style) then
      tag = tags[style]
      openingTag = tag
      if tagVal then openingTag = openingTag + "=" + tagVal
      return "<" + openingTag + ">" + text + "</" + tag + ">"
    end if

    if [6,8].indexOf(style.len) != null then return "<color=#" + style + ">" + text + "</color>"

    return text
  end function

  Styles.print = function(style, text, format = true)
    if not text then return Styles._print(style) // Allow normal print usage if only 1 arg
    Styles._print(Styles.style(style, text, format))
  end function

  if registerGlobally then
    globals.print = @Styles.print
    globals.style = @Styles.style
  end if
end function

// Basic usage
StylesInit
s = new Styles

// Full line colors
s.print("red", "This is built in `red`", 0)
s.print([255, 255, 255], "This is RGB white [255,255,255]")
s.print([255,255,255,0.5], "This is RGBA white [255,255,255,0.5]")
s.print("ffffff", "This is HEX white ffffff")
s.print("ffffff7f", "This is HEXA white ffffff7f")

// Only apply a style to part of a line
print("The next word is " + s.style("ff0000", "red"))

// Non-color tags
s.print("bold", "This is bold")
s.print("escape", "This <b> tag should be escaped")
s.print("italic", "This is italic")
s.print("lower", "This is lower case")
s.print("smallcaps", "This is smallcaps case")
s.print("strike", "This is strike through")
print("This is " + s.style("sub", "subscript"))
print("This is " + s.style("sup", "superscript"))
s.print("underline", "This is underlined")
s.print("upper", "This is upper case")

// Non-color tags with a required value
s.print(["align","left"], "This is left aligned")
s.print(["align","center"], "This is centered")
s.print(["align","right"], "This is right aligned")
s.print(["indent","1rem"], "This is indented 1rem")
s.print(["kerning","1rem"], "This is spaced out 1rem")
s.print(["mark", "ffffff"], "This has a mark of ffffff")
s.print(["mark", "ffffff88"], "This has a mark of ffffff88")
s.print(["mark", [255,0,0]], "This has a mark of [255,0,0]")
s.print(["mark", [255,0,0,0.2]], "This has a mark of [255,0,0,0.2]")
s.print(["size","80%"], "This is size 80%")
s.print(["size","110%"], "This is size 110%")
s.print(["width", "50%"], "This long line is locked to 50% width and will wrap to the next line")

// Global usage
StylesInit(true)
print("Normal print")
print([255,0,0], "red print")
print("Last word is " + style("red","red",0))