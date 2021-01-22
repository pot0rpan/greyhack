import numpy
from PIL import Image

image = Image.open('earth.jpg') # Can be many different formats.
pix = image.load()

########### my code starts here

bg = (255,255,255)  #background color to ignore
f = open("soutput.txt", "w")

# Put all styles that apply to _every_ pixel here
shared_styles = "<style>div { position: absolute; width: 1px; height: 1px; }</style>\n"
f.write(shared_styles)

i = 0
offset_y = 0
total_y = 0

while i < image.size[1]-1:  #rows (y)
    j = 0
    offset_x = 0
    total_x = 0
    offset_y = total_y
    while j < image.size[0]-1: #columns (x)
        offset_x = total_x
        #if pix[j,i] != bg:  #uncomment this line and tab the next line to ignore background
        html_line = "<div style=\"top:"+str(offset_y)+";left:"+str(offset_x)+";background:rgb("+str(pix[j,i][0])+","+str(pix[j,i][1])+","+str(pix[j,i][2])+");\"></div>\n"
        f.write(html_line)
        total_x += 1
        j += 1
    total_y += 1
    i += 1

f.close()