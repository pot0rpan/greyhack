colors = {}
colors.DANGER = "#ff0000"
colors.SUCCESS = "#00ff66"
colors.INFO = "#ffcc00"

// <color> does not like newlines, only works for a single line
color = function(hex, text)
	if not hex[0] == "#" then hex = "#" + hex
	if not hex.len == 7 then return text
	
	return "<color=" + hex + ">" + text + "</color>"
end function