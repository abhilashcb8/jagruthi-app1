"""Draws the Jagruthi app icon (1024 px) into assets/images/app_icon.png."""
import os
from PIL import Image, ImageDraw, ImageFont
S = 1024
g = Image.new('RGBA', (S, S)); gd = ImageDraw.Draw(g)
for y in range(S):
    t = y / S * 0.6
    gd.line([(0, y), (S, y)], fill=(int(91 + (11 - 91) * t), int(179 + (53 - 179) * t), int(234 + (88 - 234) * t), 255))
im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
mask = Image.new('L', (S, S), 0); ImageDraw.Draw(mask).rounded_rectangle([0, 0, S, S], radius=220, fill=255)
im.paste(g, (0, 0), mask); d = ImageDraw.Draw(im)
w, navy = (255, 255, 255, 255), (11, 53, 88, 255)
d.ellipse([312, 330, 712, 790], fill=w)
d.polygon([(330, 420), (170, 300), (210, 270), (380, 370)], fill=w)
d.polygon([(694, 420), (854, 300), (814, 270), (644, 370)], fill=w)
d.ellipse([200, 430, 350, 520], fill=w); d.ellipse([674, 430, 824, 520], fill=w)
d.ellipse([402, 520, 452, 570], fill=navy); d.ellipse([572, 520, 622, 570], fill=navy)
d.rounded_rectangle([392, 650, 632, 780], radius=60, fill=(207, 231, 248, 255))
d.ellipse([450, 690, 490, 730], fill=navy); d.ellipse([534, 690, 574, 730], fill=navy)
d.ellipse([760, 700, 900, 840], fill=(245, 158, 11, 255))
fp = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
f = ImageFont.truetype(fp, 70) if os.path.exists(fp) else ImageFont.load_default()
d.text((830, 770), 'AI', font=f, fill=navy, anchor='mm')
os.makedirs('assets/images', exist_ok=True)
im.save('assets/images/app_icon.png')
for n, s in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    p = f'android/app/src/main/res/mipmap-{n}'
    if os.path.isdir(p):
        im.resize((s, s), Image.LANCZOS).save(f'{p}/ic_launcher.png')
print('icon done')
