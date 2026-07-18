"""Insert screenshots into Technical-documentation.docx at 【图X-X】 markers."""
import os, re, sys
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH

BASE = os.path.dirname(os.path.abspath(__file__))
DOCX_PATH = os.path.join(BASE, "MD", "Technical-documentation.docx")
IMG_DIR = os.path.join(BASE, "images")
OUT_PATH = os.path.join(BASE, "MD", "Technical-documentation-with-images.docx")

IMG_MAP = {}
for fname in os.listdir(IMG_DIR):
    if fname.endswith(".png"):
        m = re.match(r"(\d+-\d+)-(.+)\.png", fname)
        if m:
            IMG_MAP[m.group(1)] = os.path.join(IMG_DIR, fname)
print(f"Found {len(IMG_MAP)} images: {sorted(IMG_MAP.keys())}")

doc = Document(DOCX_PATH)

# Walk all paragraphs to find image markers
marker_re = re.compile(r'【图(\d+-\d+)：(.+?)截图】')
inserted = {}

for i, para in enumerate(doc.paragraphs):
    text = para.text
    m = marker_re.search(text)
    if not m:
        continue
    fig_id = m.group(1)
    fig_desc = m.group(2)
    print(f"  Found marker at para {i}: 图{fig_id} {fig_desc}")

    if fig_id not in IMG_MAP:
        print(f"    WARNING: No image for {fig_id}, skipping")
        continue

    img_path = IMG_MAP[fig_id]

    # Clear the paragraph
    for run in para.runs:
        run.text = ""

    # Insert image
    try:
        run = para.add_run()
        run.add_picture(img_path, width=Inches(5.5))
        # Add caption below
        caption_para = doc.paragraphs[i]
        # Actually we need to insert a new paragraph after this one for the caption
        # Let's use the paragraph itself for the image
        para.alignment = WD_ALIGN_PARAGRAPH.CENTER

        # Add caption as the text in the same paragraph (under image)
        # python-docx puts image inline, so add text after
        cap_run = para.add_run()
        cap_run.text = f"\n图{fig_id}：{fig_desc}界面截图"
        cap_run.font.size = Pt(10)
        cap_run.font.italic = True
        cap_run.font.color.rgb = RGBColor(0x66, 0x66, 0x66)

        inserted[fig_id] = True
        print(f"    Inserted {fig_id}")
    except Exception as e:
        print(f"    ERROR inserting {fig_id}: {e}")

# Report missing
missing = [k for k in IMG_MAP if k not in inserted]
if missing:
    print(f"WARNING: Images not inserted: {missing}")

doc.save(OUT_PATH)
print(f"\nSaved: {OUT_PATH}")
print(f"Inserted {len(inserted)} images")
