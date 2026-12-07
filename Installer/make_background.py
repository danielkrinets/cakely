"""Draws the DMG window background (660x420 pt, rendered @1x and @2x)."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter

def font(size, bold=False):
    for path in ["/System/Library/Fonts/SFNS.ttf", "/System/Library/Fonts/Helvetica.ttc"]:
        try:
            f = ImageFont.truetype(path, size)
            if bold:
                try: f.set_variation_by_name("Semibold")
                except Exception: pass
            return f
        except Exception:
            continue
    return ImageFont.load_default()

def draw(scale):
    W, H = 660 * scale, 420 * scale
    im = Image.new("RGB", (W, H), (19, 19, 20))
    # soft blue glow under the app icon and a warm one under Applications
    glow = Image.new("RGB", (W, H), (0, 0, 0))
    g = ImageDraw.Draw(glow)
    g.ellipse([60*scale, 90*scale, 300*scale, 330*scale], fill=(40, 62, 110))
    g.ellipse([360*scale, 90*scale, 600*scale, 330*scale], fill=(46, 48, 54))
    glow = glow.filter(ImageFilter.GaussianBlur(60 * scale))
    im = Image.blend(im, glow, 0.55)
    d = ImageDraw.Draw(im)
    # title
    d.text((W/2, 46*scale), "Cakely", font=font(26*scale, True), fill=(227, 227, 227), anchor="mm")
    d.text((W/2, 76*scale), "Перетащите Cakely в папку «Программы»", font=font(14*scale), fill=(160, 163, 170), anchor="mm")
    # dashed arrow between the icons (icons are centred at x=170 and x=490, y=215)
    y = 215*scale
    x0, x1 = 262*scale, 398*scale
    x = x0
    while x < x1 - 18*scale:
        d.rounded_rectangle([x, y-2*scale, x+12*scale, y+2*scale], radius=2*scale, fill=(138, 180, 248))
        x += 20*scale
    d.polygon([(x1, y), (x1-16*scale, y-10*scale), (x1-16*scale, y+10*scale)], fill=(138, 180, 248))
    # footer
    d.text((W/2, 380*scale), "Apple Silicon и Intel  ·  macOS 14 и новее", font=font(12*scale), fill=(110, 113, 120), anchor="mm")
    return im

draw(1).save("background.png")
draw(2).save("background@2x.png")
