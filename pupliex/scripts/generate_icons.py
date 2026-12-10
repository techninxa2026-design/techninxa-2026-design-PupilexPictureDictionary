#!/usr/bin/env python3
"""Generate original Pupilex icon exports using Pillow. No book artwork is used."""
from pathlib import Path
from PIL import Image, ImageDraw
import argparse


def render(foreground=False):
    s = 2048 / 108
    img = Image.new('RGBA', (2048, 2048), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if not foreground:
        d.rounded_rectangle((0, 0, 2047, 2047), radius=round(24*s), fill='#6755D8')
    scale = .90 if foreground else 1.25
    def pt(x, y):
        return (round((54+(x-54)*scale)*s), round((54+(y-54)*scale)*s))
    def poly(points, color):
        d.polygon([pt(*p) for p in points], fill=color)
    def quad(a,b,c):
        return [((1-t)**2*a[0]+2*t*(1-t)*b[0]+t*t*c[0], (1-t)**2*a[1]+2*t*(1-t)*b[1]+t*t*c[1]) for t in (i/32 for i in range(33))]
    poly(quad((24,35),(39,28),(54,42))+quad((54,42),(69,28),(84,35))+[(84,72)]+quad((84,72),(69,66),(54,79))+quad((54,79),(39,66),(24,72)), '#F7F6FC')
    poly([(52,42),(56,42),(56,77),(54,79),(52,77)], '#B5A7F7')
    for x in (39,69):
        d.ellipse([pt(x-7,42),pt(x+7,56)], fill='#6755D8')
        d.ellipse([pt(x-4,45),pt(x,49)], fill='white')
    poly(quad((43,60),(54,73),(65,60))+[(62,59)]+quad((62,59),(54,67),(46,59)), '#6755D8')
    poly([(73,23),(76,30),(83,33),(76,36),(73,43),(70,36),(63,33),(70,30)], '#FFD56A')
    return img.resize((1024,1024),Image.Resampling.LANCZOS)


if __name__ == '__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--out', type=Path, default=Path(__file__).resolve().parents[1]/'branding/generated')
    args=parser.parse_args();args.out.mkdir(parents=True,exist_ok=True)
    render().save(args.out/'pupilex-icon-1024.png')
    render(True).save(args.out/'pupilex-adaptive-foreground-1024.png')
