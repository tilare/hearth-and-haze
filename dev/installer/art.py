# art.py <out folder>: pictures and icon of the installer, from the launcher's own
import sys, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
out = sys.argv[1]; here = os.path.dirname(os.path.abspath(__file__)); top = os.path.join(here, '..', '..'); os.makedirs(out, exist_ok=True)
icon = Image.open(os.path.join(top, 'launcher', 'icon.png')).convert('RGBA')
icon.save(os.path.join(out, 'icon.ico'), sizes=[(n, n) for n in (16, 24, 32, 48, 64, 128, 256)]); icon.resize((174, 174), Image.LANCZOS).save(os.path.join(out, 'small.png'))
W, H = 656, 1256; p = Image.open(os.path.join(top, 'launcher', 'pictures', 'sunset.jpg')).convert('RGB'); w, h = p.size; cw = round(h * W / H); x = round(w * .5 - cw * .5)
p = p.crop((x, 0, x + cw, h)).resize((W, H), Image.LANCZOS).convert('RGBA')
font = ImageFont.truetype(os.path.join(top, 'assets', 'fonts', 'im_fell_english', 'IMFellEnglishSC-Regular.ttf'), 150)
shade = Image.new('RGBA', p.size, (0, 0, 0, 0)); text = Image.new('RGBA', p.size, (0, 0, 0, 0)); a, b = ImageDraw.Draw(shade), ImageDraw.Draw(text)
for y, line in ((130, 'Hearth'), (245, '&'), (360, 'Haze')):
    a.text((W / 2, y + 5), line, font=font, fill=(25, 10, 35, 255), anchor='mm', stroke_width=8, stroke_fill=(25, 10, 35, 255)); b.text((W / 2, y), line, font=font, fill=(255, 224, 168, 255), anchor='mm')
Image.alpha_composite(Image.alpha_composite(p, shade.filter(ImageFilter.GaussianBlur(7))), text).convert('RGB').save(os.path.join(out, 'side.png'))
