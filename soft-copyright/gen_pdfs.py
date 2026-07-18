"""Generate PDFs from markdown/text using weasyprint."""
import os, re, html as html_mod
from weasyprint import HTML

BASE = os.path.dirname(os.path.abspath(__file__))
MD_DIR = os.path.join(BASE, "MD")

CSS = """
@page { size: A4; margin: 2cm 2.5cm; @top-center { content: "庙签移动应用软件 V1.0"; font-size: 9pt; font-family: 'SimSun', 'Noto Sans CJK SC', sans-serif; } @top-right { content: counter(page); font-size: 9pt; } }
body { font-family: 'SimSun', 'Noto Sans CJK SC', 'Source Han Sans SC', 'Microsoft YaHei', sans-serif; font-size: 12pt; color: #333; line-height: 1.8; }
h1 { font-family: 'SimHei', 'Noto Sans CJK SC', sans-serif; font-size: 18pt; text-align: center; margin-top: 1.5em; page-break-before: always; }
h1:first-child { page-break-before: avoid; }
h2 { font-family: 'SimHei', sans-serif; font-size: 14pt; margin-top: 1.2em; }
table { border-collapse: collapse; width: 100%; margin: 0.5em 0; }
td, th { border: 1px solid #999; padding: 4px 8px; font-size: 10pt; }
.cover { text-align: center; padding-top: 30%; }
.cover h1 { font-size: 26pt; margin-bottom: 2em; }
pre, code { font-family: 'Courier New', 'Noto Sans Mono CJK SC', monospace; font-size: 8pt; line-height: 1.3; white-space: pre-wrap; word-break: break-all; }
.src-page { page-break-before: avoid; }
"""

def md_to_html(text):
    """Simple markdown to HTML conversion."""
    lines = text.split('\n')
    result = []
    in_code = False
    in_table = False
    table_rows = []

    for line in lines:
        if line.startswith('```'):
            if in_code:
                result.append('</pre>')
                in_code = False
            else:
                result.append('<pre>')
                in_code = True
            continue

        if in_code:
            result.append(html_mod.escape(line))
            continue

        if not line.strip():
            if in_table:
                result.append(build_table(table_rows))
                table_rows = []
                in_table = False
            continue

        if line.startswith('|') and '|' in line[1:]:
            if re.match(r'^\|[\s\-:|]+\|$', line):
                continue
            cells = [c.strip() for c in line.strip('|').split('|')]
            table_rows.append(cells)
            in_table = True
            continue

        if in_table:
            result.append(build_table(table_rows))
            table_rows = []
            in_table = False

        if line.startswith('# '):
            result.append(f'<h1>{html_mod.escape(line[2:])}</h1>')
        elif line.startswith('## '):
            result.append(f'<h2>{html_mod.escape(line[3:])}</h2>')
        elif line.startswith('### '):
            result.append(f'<h3>{html_mod.escape(line[4:])}</h3>')
        elif re.match(r'^[\-\*]\s+', line):
            text = re.sub(r'^[\-\*]\s+', '', line)
            result.append(f'<li>{html_mod.escape(text)}</li>')
        elif re.match(r'^\d+[\.\)、]\s*', line):
            text = re.sub(r'^\d+[\.\)、]\s*', '', line)
            result.append(f'<p style="padding-left:2em">{html_mod.escape(text)}</p>')
        else:
            # Handle image markers - keep as text
            processed = re.sub(r'【(图\d+-\d+：.+?)】', r'[\1]', line)
            result.append(f'<p>{html_mod.escape(processed)}</p>')

    if in_table:
        result.append(build_table(table_rows))

    return '\n'.join(result)

def build_table(rows):
    if not rows:
        return ''
    html = '<table>'
    for i, row in enumerate(rows):
        tag = 'th' if i == 0 else 'td'
        html += '<tr>' + ''.join(f'<{tag}>{html_mod.escape(c)}</{tag}>' for c in row) + '</tr>'
    html += '</table>'
    return html

# ==================== Generate Technical-documentation PDF ====================
tech_md_path = os.path.join(MD_DIR, "Technical-documentation.md")
with open(tech_md_path, 'r', encoding='utf-8') as f:
    tech_content = f.read()

tech_body = md_to_html(tech_content)

tech_html = f"""<!DOCTYPE html>
<html lang="zh-CN">
<head><meta charset="UTF-8"><title>庙签移动应用软件使用说明书</title><style>{CSS}</style></head>
<body>
<div class="cover"><h1>《庙签移动应用软件》<br>V1.0</h1><p style="font-size:14pt">使用说明书</p></div>
{tech_body}
</body></html>"""

tech_pdf = os.path.join(MD_DIR, "Technical-documentation.pdf")
HTML(string=tech_html).write_pdf(tech_pdf)
print(f"Generated: {tech_pdf}")

# ==================== Generate source-code PDF ====================
src_txt = os.path.join(MD_DIR, "source-code.txt")
with open(src_txt, 'r', encoding='utf-8') as f:
    src_content = f.read()

src_lines = html_mod.escape(src_content)
# Split into pages of ~55 lines each for readability
src_lines_list = src_content.split('\n')
chunks = []
chunk_size = 55
for i in range(0, len(src_lines_list), chunk_size):
    chunk = '\n'.join(src_lines_list[i:i+chunk_size])
    chunks.append(f'<div class="src-page"><pre>{html_mod.escape(chunk)}</pre></div>')

src_body = '\n'.join(chunks)
src_html = f"""<!DOCTYPE html>
<html lang="zh-CN">
<head><meta charset="UTF-8"><title>庙签移动应用软件源代码</title><style>{CSS}</style></head>
<body>
<h1>庙签移动应用软件 V1.0 源代码</h1>
{src_body}
</body></html>"""

src_pdf = os.path.join(MD_DIR, "source-code.pdf")
HTML(string=src_html).write_pdf(src_pdf)
print(f"Generated: {src_pdf}")

print("PDF generation complete!")
