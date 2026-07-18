import os, sys
from PIL import Image, ImageDraw, ImageFont

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "images")
os.makedirs(OUT, exist_ok=True)

W, H = 800, 600

BG = "#F7F2E9"
BG_DARK = "#EBE0CC"
CARD = "#FFFBF5"
GOLD = "#B8860B"
GOLD_LIGHT = "#C9A04B"
TEXT = "#4A3F2E"
TEXT_SEC = "#8B7D72"
TEXT_MUTED = "#B8A99A"
RED_TOP = "#C0392B"
RED_MID = "#A93226"
RED_BOT = "#8B1A1A"
OVERLAY = (0, 0, 0, 130)

font_sizes = [44, 36, 28, 24, 20, 16, 14, 12, 11, 10, 9]

def get_font(size):
    paths = [
        "/usr/share/fonts/truetype/noto/NotoSansCJK-Regular.ttc",
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc",
        "/usr/share/fonts/truetype/droid/DroidSansFallbackFull.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ]
    for p in paths:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except:
                pass
    return ImageFont.load_default()

def new_img():
    return Image.new("RGBA", (W, H), BG)

def rect(draw, x, y, w, h, fill, radius=0):
    if radius > 0:
        draw.rounded_rectangle([x, y, x+w, y+h], radius, fill=fill)
    else:
        draw.rectangle([x, y, x+w, y+h], fill=fill)

def text(draw, xy, txt, size, color, anchor="lt", bold=False):
    f = get_font(size)
    # Pillow doesn't support bold for truetype easily, just use font
    draw.text(xy, txt, fill=color, font=f, anchor=anchor)

def center_text(draw, x, y, w, txt, size, color):
    f = get_font(size)
    bbox = draw.textbbox((0, 0), txt, font=f)
    tw = bbox[2] - bbox[0]
    draw.text((x + (w - tw) / 2, y), txt, fill=color, font=f)

def draw_bottom_nav(draw):
    rect(draw, 0, 560, W, 40, "#FFFBF5")
    rect(draw, 0, 559, W, 1, GOLD_LIGHT + "60")
    labels = [("抽签", 80), ("许愿", 300), ("我的", 530)]
    for lbl, cx in labels:
        text(draw, (cx, 570), lbl, 13, GOLD if lbl == "抽签" else TEXT_SEC, anchor="mt")

def save(img, name):
    rgb = Image.new("RGB", img.size, (255, 255, 255))
    rgb.paste(img, mask=img.split()[3] if img.mode == "RGBA" else None)
    path = os.path.join(OUT, name)
    rgb.save(path, "PNG")
    print(f"  {path}")

# ==================== 1-1: Privacy overlay ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, H, BG)
rect(d, 0, 0, W, H, (0,0,0,130))
card_x, card_y, cw, ch = 48, 80, 704, 440
rect(d, card_x, card_y, cw, ch, CARD, radius=14)
text(d, (card_x + cw//2, card_y + 24), "隐私政策与用户协议", 20, TEXT, anchor="mt")
rect(d, card_x + 270, card_y + 40, 40, 1, GOLD + "50")
rect(d, card_x + 320, card_y + 40, 12, 1, (0,0,0,0))
rect(d, card_x + 342, card_y + 40, 40, 1, GOLD + "50")
# Scroll content area
rect(d, card_x + 30, card_y + 60, cw - 60, 240, "#F5F0E8", radius=6)
privacy_lines = [
    "欢迎使用庙签！我们深知个人信息对您的重要性，",
    "并会尽全力保护您的个人信息安全。本应用是一款",
    "纯本地运行的应用程序，所有数据仅存储在您的设备本地。",
    "",
    "本应用不收集、不存储、不上传您的任何个人信息",
    "到远程服务器。传感器数据仅用于实时检测摇动动作",
    "以触发抽签动画，不会被存储或传输。",
    "",
    "应用所有数据均存储在您的设备本地数据库中。",
    "您可以随时在应用内删除您的数据。",
    "卸载应用将清除所有本地数据。",
]
for i, line in enumerate(privacy_lines):
    text(d, (card_x + 45, card_y + 75 + i * 18), line, 12, TEXT_SEC)
rect(d, card_x + 160, card_y + 356 - 18, cw - 320, 1, GOLD + "30")
bw = (cw - 80) // 2
rect(d, card_x + 30, card_y + 360, bw, 42, "#F5EDDF", radius=20)
text(d, (card_x + 30 + bw//2, card_y + 381), "不同意并退出", 14, TEXT_SEC, anchor="mm")
rect(d, card_x + 50 + bw, card_y + 360, bw, 42, RED_MID, radius=20)
text(d, (card_x + 50 + bw + bw//2, card_y + 381), "同意并继续", 14, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "1-1-privacy-overlay.png")

# ==================== 1-2: Main interface ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 0, 0, W, 560, (0,0,0,0))
# Top area
text(d, (W//2, 40), "庙  签", 30, GOLD, anchor="mt")
text(d, (W//2, 76), "心诚则灵", 13, GOLD_LIGHT, anchor="mt")
# Fortune tube area
rect(d, W//2 - 80, 120, 160, 200, "#8B5E34", radius=6)
rect(d, W//2 - 82, 115, 164, 10, "#B8964A", radius=3)
rect(d, W//2 - 78, 305, 156, 6, "#6B4A10", radius=3)
# Sticks
for i in range(10):
    sx = W//2 - 75 + i * 15
    sy = 135
    sh = 58 + (i % 5) * 2
    rect(d, sx, sy, 8, sh, "#F5E6C8" if i%2==0 else "#E8D5B0", radius=2)
# Hint text
text(d, (W//2, 370), "摇一摇手机或点击按钮抽签", 14, TEXT_MUTED, anchor="mt")
# Button
rect(d, W//2 - 80, 410, 160, 48, CARD, radius=24)
text(d, (W//2, 434), "抽    签", 16, TEXT, anchor="mm")
draw_bottom_nav(d)
save(img, "1-2-main-interface.png")

# ==================== 2-1: Shake animation ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
text(d, (W//2, 40), "庙  签", 30, GOLD, anchor="mt")
# Tube with shake offset
tx = 20
rect(d, W//2 - 80 + tx, 120, 160, 200, "#8B5E34", radius=6)
rect(d, W//2 - 82 + tx, 115, 164, 10, "#B8964A", radius=3)
for i in range(10):
    sx = W//2 - 75 + i * 15 + tx + (i%3-1)*3
    sy = 135 + (i%3-1)*2
    rect(d, sx, sy, 8, 58 + (i%5)*2, "#F5E6C8" if i%2==0 else "#E8D5B0", radius=2)
# Flying stick
rect(d, W//2 + 90, 70, 8, 110, "#FAEBD7", radius=4)
text(d, (W//2 + 94, 100), "签", 10, "#8B4513", anchor="mt")
text(d, (W//2, 420), "正在抽签...", 14, TEXT_MUTED, anchor="mt")
draw_bottom_nav(d)
save(img, "2-1-shake-animation.png")

# ==================== 2-2: Tube ready ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
text(d, (W//2, 40), "庙  签", 30, GOLD, anchor="mt")
text(d, (W//2, 76), "心诚则灵", 13, GOLD_LIGHT, anchor="mt")
rect(d, W//2 - 80, 120, 160, 200, "#8B5E34", radius=6)
rect(d, W//2 - 82, 115, 164, 10, "#B8964A", radius=3)
rect(d, W//2 - 78, 305, 156, 6, "#6B4A10", radius=3)
for i in range(10):
    sx = W//2 - 75 + i * 15
    rect(d, sx, 135 + (i%2)*1, 8, 58 + (i%5)*2, "#F5E6C8" if i%2==0 else "#E8D5B0", radius=2)
text(d, (W//2, 370), "摇一摇手机或点击按钮抽签", 14, TEXT_MUTED, anchor="mt")
rect(d, W//2 - 80, 410, 160, 48, CARD, radius=24)
text(d, (W//2, 434), "抽    签", 16, TEXT, anchor="mm")
draw_bottom_nav(d)
save(img, "2-2-tube-ready.png")

# ==================== 2-3: Result card ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
text(d, (W//2, 40), "庙  签", 30, GOLD, anchor="mt")
# Result card
cx, cy, cw2, ch2 = 80, 100, 640, 260
rect(d, cx, cy, cw2, ch2, CARD, radius=16)
# Level badge
rect(d, cx + 240, cy + 20, 160, 38, "#C59B3C", radius=10)
text(d, (cx + 320, cy + 39), "上 上 签", 18, "#FFFFFF", anchor="mm")
# Fortune text
fortune = ["鸿运当头，万事亨通。", "事业腾达，财源广进，诸事皆宜。"]
for i, line in enumerate(fortune):
    text(d, (cx + 320, cy + 80 + i * 28), line, 14, TEXT, anchor="mt")
# Blessing
text(d, (cx + 320, cy + 160), "大吉大利", 14, GOLD_LIGHT, anchor="mt")
# Retry button
rect(d, W//2 - 80, cy + ch2 + 30, 160, 46, CARD, radius=23)
text(d, (W//2, cy + ch2 + 53), "再求一签", 15, GOLD, anchor="mm")
draw_bottom_nav(d)
save(img, "2-3-result-card.png")

# ==================== 2-4: Empty tube error ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
text(d, (W//2, 40), "庙  签", 30, GOLD, anchor="mt")
rect(d, W//2 - 80, 140, 160, 200, "#8B5E34", radius=6)
text(d, (W//2, 280), "签筒已空，请前往「我的」添加签文", 14, "#E74C3C", anchor="mt")
rect(d, W//2 - 80, 410, 160, 48, CARD, radius=24)
text(d, (W//2, 434), "抽    签", 16, "#8B7D72", anchor="mm")
draw_bottom_nav(d)
save(img, "2-4-empty-tube.png")

# ==================== 3-1: Wish list ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
text(d, (W//2, 30), "许 愿 墙", 22, TEXT, anchor="mt")
text(d, (W//2, 56), "心之所愿，皆能如愿", 12, GOLD_LIGHT, anchor="mt")
# Tab switcher
rect(d, W//2 - 100, 72, 200, 34, "#F5EDDF", radius=17)
rect(d, W//2 - 98, 74, 98, 30, GOLD, radius=15)
text(d, (W//2 - 49, 89), "进行中", 13, "#FFFFFF", anchor="mm")
text(d, (W//2 + 49, 89), "已还愿", 13, TEXT_SEC, anchor="mm")
# Wish cards
for i in range(3):
    wy = 130 + i * 70
    rect(d, 20, wy, 760, 62, CARD, radius=8)
    text(d, (36, wy + 10), f"这是第{i+1}条愿望的内容示例...", 14, TEXT, anchor="lt")
    text(d, (36, wy + 38), f"2026-07-{10+i:02d}", 10, TEXT_MUTED, anchor="lt")
    # Action buttons on right
    rect(d, 540, wy + 34, 56, 22, GOLD_LIGHT, radius=10)
    text(d, (568, wy + 45), "还愿", 10, "#FFFFFF", anchor="mm")
    rect(d, 602, wy + 34, 44, 22, CARD, radius=10)
    text(d, (624, wy + 45), "编辑", 10, TEXT_SEC, anchor="mm")
    rect(d, 652, wy + 34, 44, 22, CARD, radius=10)
    text(d, (674, wy + 45), "删除", 10, "#E74C3C", anchor="mm")
# FAB
rect(d, 720, 480, 56, 56, RED_MID, radius=28)
text(d, (748, 508), "+", 30, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "3-1-wish-list.png")

# ==================== 3-2: Add wish modal ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 0, 0, W, 560, OVERLAY)
ctx = 100; cty = 140; ctw2 = 600; cth = 280
rect(d, ctx, cty, ctw2, cth, CARD, radius=14)
text(d, (ctx + 40, cty + 20), "许下心愿", 18, TEXT, anchor="lt")
rect(d, ctx + 500, cty + 28, 36, 2, GOLD + "80")
rect(d, ctx + 40, cty + 50, ctw2 - 80, 90, "#F5F0E8", radius=8)
text(d, (ctx + 55, cty + 60), "写下你的心愿...", 14, TEXT_MUTED, anchor="lt")
text(d, (ctx + ctw2 - 60, cty + 128), "0 / 200", 11, TEXT_MUTED, anchor="rt")
bw3 = (ctw2 - 100) // 2
rect(d, ctx + 40, cty + 155, bw3, 40, "#F5EDDF", radius=18)
text(d, (ctx + 40 + bw3//2, cty + 175), "取消", 14, TEXT_SEC, anchor="mm")
rect(d, ctx + 60 + bw3, cty + 155, bw3, 40, RED_MID, radius=18)
text(d, (ctx + 60 + bw3 + bw3//2, cty + 175), "提交", 14, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "3-2-add-wish-modal.png")

# ==================== 3-3: Edit wish modal ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 0, 0, W, 560, OVERLAY)
rect(d, ctx, cty, ctw2, cth, CARD, radius=14)
text(d, (ctx + 40, cty + 20), "修改心愿", 18, TEXT, anchor="lt")
rect(d, ctx + 500, cty + 28, 36, 2, GOLD + "80")
rect(d, ctx + 40, cty + 50, ctw2 - 80, 90, "#F5F0E8", radius=8)
text(d, (ctx + 55, cty + 60), "修改后的愿望内容...", 14, TEXT, anchor="lt")
text(d, (ctx + ctw2 - 60, cty + 128), "15 / 200", 11, TEXT_MUTED, anchor="rt")
rect(d, ctx + 40, cty + 155, bw3, 40, "#F5EDDF", radius=18)
text(d, (ctx + 40 + bw3//2, cty + 175), "取消", 14, TEXT_SEC, anchor="mm")
rect(d, ctx + 60 + bw3, cty + 155, bw3, 40, RED_MID, radius=18)
text(d, (ctx + 60 + bw3 + bw3//2, cty + 175), "提交", 14, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "3-3-edit-wish-modal.png")

# ==================== 3-4: Fulfill confirm ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 0, 0, W, 560, OVERLAY)
ctx4 = 100; cty4 = 200; ctw4 = 600; cth4 = 160
rect(d, ctx4, cty4, ctw4, cth4, CARD, radius=14)
rect(d, ctx4 + 140, cty4 + 24, 28, 1, GOLD + "50")
text(d, (ctx4 + 300, cty4 + 19), "确认还愿？", 15, TEXT, anchor="mt")
rect(d, ctx4 + 430, cty4 + 24, 28, 1, GOLD + "50")
bw4 = (ctw4 - 120) // 2
rect(d, ctx4 + 50, cty4 + 70, bw4, 42, "#F5EDDF", radius=20)
text(d, (ctx4 + 50 + bw4//2, cty4 + 91), "取消", 14, TEXT_SEC, anchor="mm")
rect(d, ctx4 + 70 + bw4, cty4 + 70, bw4, 42, RED_MID, radius=20)
text(d, (ctx4 + 70 + bw4 + bw4//2, cty4 + 91), "确认", 14, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "3-4-fulfill-confirm.png")

# ==================== 3-5: Delete confirm ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 0, 0, W, 560, OVERLAY)
rect(d, ctx4, cty4, ctw4, cth4, CARD, radius=14)
rect(d, ctx4 + 120, cty4 + 24, 28, 1, GOLD + "50")
text(d, (ctx4 + 300, cty4 + 19), "确认删除此愿望？", 15, TEXT, anchor="mt")
rect(d, ctx4 + 450, cty4 + 24, 28, 1, GOLD + "50")
rect(d, ctx4 + 50, cty4 + 70, bw4, 42, "#F5EDDF", radius=20)
text(d, (ctx4 + 50 + bw4//2, cty4 + 91), "取消", 14, TEXT_SEC, anchor="mm")
rect(d, ctx4 + 70 + bw4, cty4 + 70, bw4, 42, RED_MID, radius=20)
text(d, (ctx4 + 70 + bw4 + bw4//2, cty4 + 91), "确认", 14, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "3-5-delete-confirm.png")

# ==================== 3-6: Batch delete mode ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
text(d, (W//2, 30), "许 愿 墙", 22, TEXT, anchor="mt")
text(d, (W//2, 56), "心之所愿，皆能如愿", 12, GOLD_LIGHT, anchor="mt")
rect(d, W//2 - 100, 72, 200, 34, "#F5EDDF", radius=17)
rect(d, W//2 + 2, 74, 98, 30, GOLD, radius=15)
text(d, (W//2 - 49, 89), "进行中", 13, TEXT_SEC, anchor="mm")
text(d, (W//2 + 49, 89), "已还愿", 13, "#FFFFFF", anchor="mm")
for i in range(3):
    wy = 130 + i * 70
    # Checkbox
    rect(d, 30, wy + 18, 24, 24, CARD, radius=12)
    rect(d, 30, wy + 18, 24, 24, (0,0,0,0))
    if i < 2:
        rect(d, 31, wy + 19, 22, 22, GOLD, radius=11)
        text(d, (42, wy + 30), "✓", 14, "#FFFFFF", anchor="mm")
    rect(d, 68, wy, 700, 62, CARD, radius=8)
    text(d, (84, wy + 10), f"已还愿愿望 {i+1}", 14, TEXT, anchor="lt")
    text(d, (84, wy + 38), f"2026-07-{10+i:02d}", 10, TEXT_MUTED, anchor="lt")
# Bottom batch bar
rect(d, 20, 450, 760, 58, CARD, radius=12)
text(d, (50, 472), "已选 2 项", 13, TEXT_SEC, anchor="lt")
rect(d, 620, 465, 140, 34, "#E74C3C", radius=15)
text(d, (690, 482), "删除选中", 13, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "3-6-batch-delete.png")

# ==================== 3-7: Empty state ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
text(d, (W//2, 30), "许 愿 墙", 22, TEXT, anchor="mt")
rect(d, W//2 - 100, 72, 200, 34, "#F5EDDF", radius=17)
rect(d, W//2 - 98, 74, 98, 30, GOLD, radius=15)
text(d, (W//2 - 49, 89), "进行中", 13, "#FFFFFF", anchor="mm")
text(d, (W//2 + 49, 89), "已还愿", 13, TEXT_SEC, anchor="mm")
# Decorative rings
rect(d, W//2 - 40, 200, 80, 80, (0,0,0,0))
rect(d, W//2 - 42, 198, 84, 84, CARD, radius=42)
rect(d, W//2 - 40, 200, 80, 80, (0,0,0,0), radius=40)

rect(d, W//2 - 30, 210, 60, 60, (0,0,0,0))
rect(d, W//2 - 31, 209, 62, 62, CARD, radius=31)
rect(d, W//2 - 30, 210, 60, 60, (0,0,0,0), radius=30)

text(d, (W//2, 310), "暂无愿望", 16, TEXT_MUTED, anchor="mt")
text(d, (W//2, 338), "点击右下角加号按钮添加愿望", 13, TEXT_MUTED, anchor="mt")
rect(d, 720, 480, 56, 56, RED_MID, radius=28)
text(d, (748, 508), "+", 30, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "3-7-empty-state.png")

# ==================== 4-1: User card ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
# User card with gradient (approximated with solid colors)
grad_colors = ["#C49B6C", "#B8895A", "#A87848", "#966838"]
for i, gc in enumerate(grad_colors):
    rect(d, i * 200, 0, 200, 160, gc)
# Avatar circle
rect(d, 30, 30, 76, 76, "#FFFFFF30", radius=38)
text(d, (68, 68), "善", 28, "#FFFFFF", anchor="mm")
# Nickname + signature
text(d, (130, 60), "善信", 20, "#FFFFFF", anchor="lm")
text(d, (130, 92), "心诚则灵，有求必应", 13, "#FFF2DC", anchor="lm")
# Fortune pool section
rect(d, 16, 180, 768, 200, CARD, radius=14)
text(d, (32, 196), "签筒管理", 16, TEXT, anchor="lt")
text(d, (130, 198), "共 15 支签", 12, TEXT_MUTED, anchor="lt")
rect(d, 680, 192, 90, 32, GOLD, radius=16)
text(d, (725, 208), "添加签文", 11, "#FFFFFF", anchor="mm")
for i in range(3):
    fy = 240 + i * 42
    rect(d, 32, fy, 60, 22, "#C59B3C" if i==0 else "#D4A017" if i==1 else "#5B8C5A", radius=6)
    lvl = "上上签" if i==0 else "上吉签" if i==1 else "中吉签"
    text(d, (62, fy+11), lvl, 11, "#FFFFFF", anchor="mm")
    text(d, (108, fy+6), f"签文内容摘要第{i+1}行...", 12, TEXT, anchor="lt")
    text(d, (108, fy+24), f"权重 {[10,25,30][i]}", 10, TEXT_MUTED, anchor="lt")
    rect(d, 638, fy, 48, 24, CARD, radius=10)
    text(d, (662, fy+12), "编辑", 11, TEXT_SEC, anchor="mm")
    rect(d, 694, fy, 48, 24, CARD, radius=10)
    text(d, (718, fy+12), "删除", 11, "#E74C3C", anchor="mm")
draw_bottom_nav(d)
save(img, "4-1-user-card.png")

# ==================== 4-2: Avatar choice ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#C49B6C")
for i, gc in enumerate(grad_colors):
    rect(d, i * 200, 0, 200, 160, gc)
rect(d, 30, 30, 76, 76, "#FFFFFF30", radius=38)
text(d, (68, 68), "善", 28, "#FFFFFF", anchor="mm")
text(d, (130, 60), "善信", 20, "#FFFFFF", anchor="lm")
# Fortune pool
rect(d, 16, 180, 768, 200, CARD, radius=14)
text(d, (32, 196), "签筒管理", 16, TEXT, anchor="lt")
for i in range(3):
    fy = 240 + i * 42
    rect(d, 32, fy, 60, 22, "#C59B3C" if i==0 else "#D4A017" if i==1 else "#5B8C5A", radius=6)
    lvl = "上上签" if i==0 else "上吉签" if i==1 else "中吉签"
    text(d, (62, fy+11), lvl, 11, "#FFFFFF", anchor="mm")
    text(d, (108, fy+6), f"签文内容摘要第{i+1}行...", 12, TEXT, anchor="lt")
# Overlay and modal
rect(d, 0, 0, W, 560, OVERLAY)
mox, moy, mow, moh = 80, 150, 640, 260
rect(d, mox, moy, mow, moh, CARD, radius=14)
text(d, (W//2, moy + 24), "更换头像", 18, TEXT, anchor="mt")
rect(d, mox + 40, moy + 60, mow - 80, 48, RED_MID, radius=20)
text(d, (W//2, moy + 84), "从相册选择", 15, "#FFFFFF", anchor="mm")
rect(d, mox + 40, moy + 120, mow - 80, 48, CARD, radius=20)
text(d, (W//2, moy + 144), "选择配色", 15, TEXT_SEC, anchor="mm")
rect(d, mox + 40, moy + 185, mow - 80, 40, (0,0,0,0))
text(d, (W//2, moy + 205), "取消", 13, TEXT_MUTED, anchor="mm")
draw_bottom_nav(d)
save(img, "4-2-avatar-choice.png")

# ==================== 4-3: Fortune pool list ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 16, 20, 768, 380, CARD, radius=14)
text(d, (32, 38), "签筒管理", 16, TEXT, anchor="lt")
text(d, (130, 40), "共 15 支签", 12, TEXT_MUTED, anchor="lt")
rect(d, 680, 32, 90, 32, GOLD, radius=16)
text(d, (725, 48), "添加签文", 11, "#FFFFFF", anchor="mm")
levels = ["上上签","上吉签","中吉签","中平签","下下签"]*2
colors = ["#C59B3C","#D4A017","#5B8C5A","#8B7D72","#999999"]*2
for i in range(6):
    fy = 80 + i * 46
    rect(d, 32, fy, 60, 22, colors[i], radius=6)
    text(d, (62, fy+11), levels[i], 11, "#FFFFFF", anchor="mm")
    text(d, (108, fy+6), f"签文正文内容第{i+1}行摘要展示...", 12, TEXT, anchor="lt")
    text(d, (108, fy+24), f"权重 {[10,25,30,25,10,10][i]}", 10, TEXT_MUTED, anchor="lt")
    rect(d, 638, fy, 48, 24, CARD, radius=10)
    text(d, (662, fy+12), "编辑", 11, TEXT_SEC, anchor="mm")
    rect(d, 694, fy, 48, 24, CARD, radius=10)
    text(d, (718, fy+12), "删除", 11, "#E74C3C", anchor="mm")
draw_bottom_nav(d)
save(img, "4-3-fortune-list.png")

# ==================== 4-4: Add fortune form ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 0, 0, W, 560, OVERLAY)
fx, fy, fw, fh = 60, 80, 680, 420
rect(d, fx, fy, fw, fh, CARD, radius=14)
text(d, (fx + 30, fy + 18), "添加签文", 18, TEXT, anchor="lt")
rect(d, fx + 560, fy + 26, 36, 2, GOLD + "80")
text(d, (fx + 30, fy + 46), "签文等级", 12, TEXT_SEC, anchor="lt")
for i, (lvl, clr) in enumerate(zip(["上上签","上吉签","中吉签","中平签","下下签"],
    ["#C59B3C","#D4A017","#5B8C5A","#8B7D72","#999999"])):
    bx = fx + 30 + i * 128
    rect(d, bx, fy + 66, 118, 28, clr if i==0 else "#F5F0E8", radius=7)
    tc = "#FFFFFF" if i==0 else TEXT
    text(d, (bx + 59, fy + 80), lvl, 12, tc, anchor="mm")
text(d, (fx + 30, fy + 106), "权重", 12, TEXT_SEC, anchor="lt")
rect(d, fx + 30, fy + 126, 200, 34, "#F5F0E8", radius=8)
text(d, (fx + 45, fy + 140), "10", 14, TEXT, anchor="lt")
text(d, (fx + 30, fy + 170), "签文内容", 12, TEXT_SEC, anchor="lt")
rect(d, fx + 30, fy + 190, fw - 60, 70, "#F5F0E8", radius=8)
text(d, (fx + 45, fy + 200), "输入签文正文内容...", 14, TEXT_MUTED, anchor="lt")
text(d, (fx + 30, fy + 270), "祝福语", 12, TEXT_SEC, anchor="lt")
rect(d, fx + 30, fy + 290, fw - 60, 34, "#F5F0E8", radius=8)
text(d, (fx + 45, fy + 304), "大吉大利", 14, TEXT, anchor="lt")
bw5 = (fw - 100) // 2
rect(d, fx + 40, fy + 350, bw5, 42, "#F5EDDF", radius=18)
text(d, (fx + 40 + bw5//2, fy + 371), "取消", 14, TEXT_SEC, anchor="mm")
rect(d, fx + 60 + bw5, fy + 350, bw5, 42, RED_MID, radius=18)
text(d, (fx + 60 + bw5 + bw5//2, fy + 371), "保存", 14, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "4-4-add-fortune-form.png")

# ==================== 4-5: Edit fortune form ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 0, 0, W, 560, OVERLAY)
rect(d, fx, fy, fw, fh, CARD, radius=14)
text(d, (fx + 30, fy + 18), "编辑签文", 18, TEXT, anchor="lt")
rect(d, fx + 560, fy + 26, 36, 2, GOLD + "80")
for i, (lvl, clr) in enumerate(zip(["上上签","上吉签","中吉签","中平签","下下签"],
    ["#C59B3C","#D4A017","#5B8C5A","#8B7D72","#999999"])):
    bx = fx + 30 + i * 128
    rect(d, bx, fy + 66, 118, 28, clr if i==0 else "#F5F0E8", radius=7)
    tc = "#FFFFFF" if i==0 else TEXT
    text(d, (bx + 59, fy + 80), lvl, 12, tc, anchor="mm")
text(d, (fx + 30, fy + 106), "权重", 12, TEXT_SEC, anchor="lt")
rect(d, fx + 30, fy + 126, 200, 34, "#F5F0E8", radius=8)
text(d, (fx + 45, fy + 140), "10", 14, TEXT, anchor="lt")
text(d, (fx + 30, fy + 170), "签文内容", 12, TEXT_SEC, anchor="lt")
rect(d, fx + 30, fy + 190, fw - 60, 70, "#F5F0E8", radius=8)
text(d, (fx + 45, fy + 200), "鸿运当头，万事亨通。", 14, TEXT, anchor="lt")
text(d, (fx + 45, fy + 220), "事业腾达，财源广进，诸事皆宜。", 14, TEXT, anchor="lt")
text(d, (fx + 30, fy + 270), "祝福语", 12, TEXT_SEC, anchor="lt")
rect(d, fx + 30, fy + 290, fw - 60, 34, "#F5F0E8", radius=8)
text(d, (fx + 45, fy + 304), "大吉大利", 14, TEXT, anchor="lt")
rect(d, fx + 40, fy + 350, bw5, 42, "#F5EDDF", radius=18)
text(d, (fx + 40 + bw5//2, fy + 371), "取消", 14, TEXT_SEC, anchor="mm")
rect(d, fx + 60 + bw5, fy + 350, bw5, 42, RED_MID, radius=18)
text(d, (fx + 60 + bw5 + bw5//2, fy + 371), "保存", 14, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "4-5-edit-fortune-form.png")

# ==================== 4-6: History list ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 16, 20, 768, 420, CARD, radius=14)
text(d, (32, 38), "抽签历史", 16, TEXT, anchor="lt")
text(d, (130, 40), "共 8 条记录", 12, TEXT_MUTED, anchor="lt")
for i in range(5):
    hy = 80 + i * 68
    rect(d, 32, hy, 60, 22, ["#C59B3C","#D4A017","#5B8C5A","#8B7D72","#999999"][i], radius=6)
    text(d, (62, hy+11), ["上上签","上吉签","中吉签","中平签","下下签"][i], 11, "#FFFFFF", anchor="mm")
    text(d, (108, hy+4), f"2026-07-{14-i:02d} 14:30", 12, TEXT_MUTED, anchor="lt")
    text(d, (108, hy+22), f"签文正文内容第{i+1}行摘要", 12, TEXT, anchor="lt")
    rect(d, 580, hy+6, 64, 22, CARD, radius=10)
    text(d, (612, hy+17), "记感悟", 11, GOLD_LIGHT, anchor="mm")
    rect(d, 652, hy+6, 48, 22, CARD, radius=10)
    text(d, (676, hy+17), "删除", 11, "#E74C3C", anchor="mm")
# Note example on first item
rect(d, 108, 125, 620, 1, GOLD + "40")
draw_bottom_nav(d)
save(img, "4-6-history-list.png")

# ==================== 4-7: Note modal ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 0, 0, W, 560, OVERLAY)
nx, ny, nw, nh = 120, 140, 560, 260
rect(d, nx, ny, nw, nh, CARD, radius=14)
text(d, (nx + 30, ny + 20), "记录感悟", 18, TEXT, anchor="lt")
rect(d, nx + 460, ny + 28, 36, 2, GOLD + "80")
rect(d, nx + 30, ny + 50, nw - 60, 80, "#F5F0E8", radius=8)
text(d, (nx + 45, ny + 60), "记录此刻的感悟...", 14, TEXT_MUTED, anchor="lt")
bw6 = (nw - 100) // 2
rect(d, nx + 30, ny + 150, bw6, 42, "#F5EDDF", radius=18)
text(d, (nx + 30 + bw6//2, ny + 171), "取消", 14, TEXT_SEC, anchor="mm")
rect(d, nx + 50 + bw6, ny + 150, bw6, 42, RED_MID, radius=18)
text(d, (nx + 50 + bw6 + bw6//2, ny + 171), "保存", 14, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "4-7-note-modal.png")

# ==================== 4-8: Delete history confirm ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 0, 0, W, 560, OVERLAY)
ctx8 = 100; cty8 = 200; ctw8 = 600; cth8 = 160
rect(d, ctx8, cty8, ctw8, cth8, CARD, radius=14)
rect(d, ctx8 + 120, cty8 + 24, 28, 1, GOLD + "50")
text(d, (ctx8 + 300, cty8 + 19), "确认删除此历史记录？", 15, TEXT, anchor="mt")
rect(d, ctx8 + 450, cty8 + 24, 28, 1, GOLD + "50")
rect(d, ctx8 + 50, cty8 + 70, bw4, 42, "#F5EDDF", radius=20)
text(d, (ctx8 + 50 + bw4//2, cty8 + 91), "取消", 14, TEXT_SEC, anchor="mm")
rect(d, ctx8 + 70 + bw4, cty8 + 70, bw4, 42, RED_MID, radius=20)
text(d, (ctx8 + 70 + bw4 + bw4//2, cty8 + 91), "确认", 14, "#FFFFFF", anchor="mm")
draw_bottom_nav(d)
save(img, "4-8-delete-history.png")

# ==================== 4-9: Feedback area ====================
img = new_img()
d = ImageDraw.Draw(img)
rect(d, 0, 0, W, 560, "#FDF8F0")
rect(d, 16, 20, 768, 160, CARD, radius=14)
text(d, (32, 38), "BUG反馈", 16, TEXT, anchor="lt")
text(d, (32, 68), "如遇到应用问题，请发送邮件至：", 12, TEXT_MUTED, anchor="lt")
rect(d, 32, 100, 400, 44, "#F5F0E8", radius=8)
text(d, (48, 116), "liu2305814584@163.com", 13, GOLD_LIGHT, anchor="lt")
draw_bottom_nav(d)
save(img, "4-9-feedback.png")

print("All 22 screenshots generated!")
