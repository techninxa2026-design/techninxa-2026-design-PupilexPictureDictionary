"""Original answer-free educational calendars, rendered from exact day patterns.

This is a new artwork generator; it consumes no private source vocabulary,
book layouts or previous image pixels. Output is candidate-only.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import argparse

PATTERNS = {
    "workdays": (0, 1, 2, 3, 4),
    "weekend": (5, 6),
    "once": (2,),
    "twice": (1, 4),
    "three": (0, 2, 4),
    "daily": tuple(range(7)),
}
DAYS = ("M", "Tu", "W", "Th", "F", "Sa", "Su")


def render(pattern, font_path):
    scale = 3
    im = Image.new("RGB", (320*scale, 320*scale), "#f6f3eb")
    draw = ImageDraw.Draw(im)
    def rect(box, fill, radius=0, outline=None, width=1):
        coords=tuple(round(x*scale) for x in box)
        if radius: draw.rounded_rectangle(coords, radius*scale, fill=fill, outline=outline, width=width*scale)
        else: draw.rectangle(coords, fill=fill, outline=outline, width=width*scale)
    def font(size):
        return ImageFont.truetype(font_path, size*scale)
    def label(x,y,t,size,color):
        draw.text((x*scale,y*scale), t, font=font(size), fill=color, anchor="mm")
    def line(points, fill, width):
        draw.line([(round(x*scale),round(y*scale)) for x,y in points],
                  fill=fill, width=width*scale, joint="curve")
    rect((13,48,307,272),"#ffffff",18,"#d5ddd8",2)
    rect((13,48,307,91),"#08788f",18)
    rect((13,70,307,91),"#08788f")
    for x in (79,241):
        rect((x-5,36,x+5,67),"#b5c9c7",5)
    for i,day in enumerate(DAYS):
        x=34+i*42
        label(x,111,day,15,"#143746")
    # Two repeated weeks, so frequency is visible instead of relying on a name.
    for week in range(2):
        for i in range(7):
            x=34+i*42;y=154+week*66
            selected=i in pattern
            rect((x-17,y-22,x+17,y+22), "#147c69" if selected else "#e9f1f2",7)
            if selected:
                line([(x-9,y),(x-2,y+7),(x+10,y-7)],"#ffffff",4)
            else:
                draw.ellipse(((x-1.4)*scale,(y-1.4)*scale,(x+1.4)*scale,(y+1.4)*scale),fill="#95adb2")
    return im.resize((320,320),Image.Resampling.LANCZOS)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--output",type=Path,required=True)
    p.add_argument("--font",type=Path,required=True)
    a=p.parse_args()
    a.output.mkdir(parents=True,exist_ok=True)
    for name,pattern in PATTERNS.items():
        target=a.output/(name+".png")
        with target.open("xb") as f:
            render(pattern,str(a.font)).save(f,format="PNG",optimize=True)

if __name__=="__main__":
    main()
