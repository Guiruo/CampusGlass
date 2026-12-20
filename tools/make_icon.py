#!/usr/bin/env python3
"""Generate CampusGlass 1024 app icon: light glass tile + campus building lines."""
from PIL import Image, ImageDraw, ImageFilter

S = 1024
img = Image.new("RGB", (S, S), (232, 243, 252))
d = ImageDraw.Draw(img, "RGBA")

# soft vertical wash (light blue -> near white), no neon glow
for y in range(S):
    t = y / S
    r = int(214 + (246 - 214) * t)
    g = int(233 + (250 - 233) * t)
    b = int(250 + (253 - 250) * t)
    d.line([(0, y), (S, y)], fill=(r, g, b))

# glass disc behind building
disc = Image.new("RGBA", (S, S), (0, 0, 0, 0))
dd = ImageDraw.Draw(disc)
dd.ellipse([172, 150, 852, 830], fill=(255, 255, 255, 150))
dd.ellipse([172, 150, 852, 830], outline=(255, 255, 255, 230), width=6)
disc = disc.filter(ImageFilter.GaussianBlur(2))
img.paste(Image.alpha_composite(img.convert("RGBA"), disc).convert("RGB"), (0, 0))
d = ImageDraw.Draw(img, "RGBA")

ink = (24, 78, 140, 255)      # deep campus blue
accent = (0, 122, 255, 255)   # system blue
soft = (90, 160, 220, 255)
W = 26

# roof pediment
d.line([(262, 400), (512, 262), (762, 400)], fill=ink, width=W, joint="curve")
d.line([(300, 438), (724, 438)], fill=ink, width=W)
# clock circle in pediment
d.ellipse([472, 330, 552, 410], outline=accent, width=18)
d.line([(512, 370), (512, 344)], fill=accent, width=14)
d.line([(512, 370), (534, 382)], fill=accent, width=14)

# columns
for x in (338, 452, 572, 686):
    d.line([(x, 486), (x, 690)], fill=ink, width=W)
# base steps
d.line([(292, 726), (732, 726)], fill=ink, width=W)
d.line([(252, 782), (772, 782)], fill=soft, width=W)

# open book hint under steps
d.arc([332, 796, 512, 900], start=200, end=340, fill=accent, width=18)
d.arc([512, 796, 692, 900], start=200, end=340, fill=accent, width=18)
d.line([(512, 838), (512, 884)], fill=accent, width=14)

# glass highlight streak
hl = Image.new("RGBA", (S, S), (0, 0, 0, 0))
hd = ImageDraw.Draw(hl)
hd.polygon([(120, 0), (430, 0), (180, 1024), (0, 1024), (0, 420)], fill=(255, 255, 255, 46))
hl = hl.filter(ImageFilter.GaussianBlur(30))
img = Image.alpha_composite(img.convert("RGBA"), hl).convert("RGB")

img.save("CampusGlass/Assets.xcassets/AppIcon.appiconset/AppIcon1024.png")
print("icon written")
