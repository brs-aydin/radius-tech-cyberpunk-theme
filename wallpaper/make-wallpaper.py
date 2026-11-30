# Generates the static HUD-style wallpaper. Usage: python3 make-wallpaper.py "TITLE" out.png
import random, os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
TITLE = sys.argv[1] if len(sys.argv) > 1 else "RADIUS TECH"
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.expanduser('~/.local/share/wallpapers/radius-tech.png')
random.seed(2077)
W,H=2732,1536
Y=(252,238,10); R=(255,0,60); C=(94,246,255); CR=(255,96,86); BG=(8,8,12)
F=os.path.expanduser('~/.local/share/fonts/cp2077/')
fB=lambda s: ImageFont.truetype(F+'Rajdhani-Bold.ttf',s)
fM=lambda s: ImageFont.truetype(F+'ShareTechMono-Regular.ttf',s)
im=Image.new('RGB',(W,H),BG); d=ImageDraw.Draw(im)
for x in range(0,W,64): d.line([(x,0),(x,H)],fill=(18,16,22))
for y in range(0,H,64): d.line([(0,y),(W,y)],fill=(18,16,22))
d.polygon([(0,300),(1180,300),(1260,380),(1260,1000),(1180,1080),(0,1080)],fill=Y)
d.polygon([(0,1000),(320,1000),(380,1080),(0,1080)],fill=BG)
for i in range(8): d.rectangle([90+i*34,1020,108+i*34,1060],fill=Y)
size=230
while fB(size).getlength(TITLE) > 1080: size -= 4
d.text((90,360+(230-size)//2),TITLE,font=fB(size),fill=BG)
d.text((96,620),"RD-OS  //  v2.077",font=fB(96),fill=BG)
d.rectangle([96,760,1100,772],fill=BG)
d.text((96,800),"SUBNET LINK ESTABLISHED  ::  ACCESS LEVEL 07",font=fM(42),fill=BG)
d.text((96,860),"WAKE UP. THE CITY NEVER SLEEPS.",font=fM(42),fill=BG)
for _ in range(9):
    y=random.randint(300,1080); h=random.randint(4,22); dx=random.randint(-40,40)
    box=im.crop((0,y,1300,y+h)); im.paste(box,(dx,y))
    d.rectangle([max(0,dx+random.randint(200,1100)),y,dx+random.randint(1150,1400),y+h//2],fill=random.choice([R,C]))
d.line([(1400,200),(2600,200),(2650,250),(2650,1300)],fill=R,width=5)
d.line([(1400,1340),(2560,1340)],fill=R,width=3)
for i,y in enumerate(range(280,1260,44)):
    hexs=" ".join(f"{random.randint(0,255):02X}" for _ in range(8))
    d.text((1460,y),f"0x{0xA2077+i*16:06X}",font=fM(30),fill=(150,72,68)); d.text((1660,y),hexs,font=fM(30),fill=C if random.random()<.12 else CR)
for i in range(12):
    v=random.randint(60,320); d.rectangle([2200+i*30,1200-v,2218+i*30,1200],fill=C if i%4 else Y)
d.text((2200,1220),"NET.TRAFFIC",font=fM(28),fill=C)
for (cx,cy,sx,sy) in [(60,60,1,1),(W-60,60,-1,1),(60,H-60,1,-1),(W-60,H-60,-1,-1)]:
    d.line([(cx,cy),(cx+120*sx,cy)],fill=Y,width=6); d.line([(cx,cy),(cx,cy+120*sy)],fill=Y,width=6)
d.text((W-560,90),"// SYS.STATUS: ONLINE",font=fM(34),fill=Y)
d.text((90,H-130),"ID 2077-RD  ::  NO FUTURE IS SET",font=fM(30),fill=(150,72,68))
glow=im.filter(ImageFilter.GaussianBlur(14)); im=Image.blend(im,glow,0.18)
d=ImageDraw.Draw(im)
for y in range(0,H,4): d.line([(0,y),(W,y)],fill=(0,0,0),width=1)
im.save(OUT); print(OUT)
