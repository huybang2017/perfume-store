"""Ghép các chương Markdown thành BaoCao-DoAn.docx (cần python-docx).

    python build_docx.py <thư mục ảnh sơ đồ do render-mermaid.js tạo>

Chỉ hỗ trợ phần Markdown mà các chương trong thư mục này sử dụng.
"""
import hashlib
import json
import re
import struct
import sys
from pathlib import Path

from docx import Document
from docx.enum.section import WD_ORIENT, WD_SECTION
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

DOCS = Path(__file__).resolve().parent.parent
DIAGRAMS = Path(sys.argv[1])
META = json.loads((DIAGRAMS / 'meta.json').read_text(encoding='utf-8'))
OUT = DOCS / 'BaoCao-DoAn.docx'
FONT = 'Times New Roman'
DOTS = '.' * 60

# (rộng, cao) cm, rồi lề (trái, phải, trên, dưới) cm
PAGES = {
    'A4p': ((21.0, 29.7), (3.0, 2.0, 2.0, 2.0)),
    'A4l': ((29.7, 21.0), (2.0, 2.0, 2.2, 1.6)),
    'A3l': ((42.0, 29.7), (2.0, 2.0, 2.2, 1.6)),
    'A3p': ((29.7, 42.0), (2.0, 2.0, 2.0, 2.0)),
}


# ---------------------------------------------------------------- Word helpers
def el(tag, **attrs):
    node = OxmlElement(tag)
    for key, value in attrs.items():
        node.set(qn('w:' + key), str(value))
    return node


def set_font(style_or_run, size=None, bold=None, italic=None, name=FONT):
    font = style_or_run.font
    font.name = name
    rpr = style_or_run._element.get_or_add_rPr()
    fonts = rpr.find(qn('w:rFonts'))
    if fonts is None:
        fonts = el('w:rFonts')
        rpr.insert(0, fonts)
    for attr in ('ascii', 'hAnsi', 'cs', 'eastAsia'):
        fonts.set(qn('w:' + attr), name)
    for attr in ('asciiTheme', 'hAnsiTheme', 'cstheme', 'eastAsiaTheme'):
        fonts.attrib.pop(qn('w:' + attr), None)
    if size:
        font.size = Pt(size)
    if bold is not None:
        font.bold = bold
    if italic is not None:
        font.italic = italic


def add_field(paragraph, instruction, cached='1'):
    def run_with(child):
        run = paragraph.add_run()
        run._r.append(child)
        return run

    run_with(el('w:fldChar', fldCharType='begin'))
    text = el('w:instrText')
    text.set(qn('xml:space'), 'preserve')
    text.text = f' {instruction} '
    run_with(text)
    run_with(el('w:fldChar', fldCharType='separate'))
    paragraph.add_run(cached)
    run_with(el('w:fldChar', fldCharType='end'))


INLINE = re.compile(r'(\*\*.+?\*\*|`[^`]+`|(?<![\w*])\*[^*\n]+?\*(?![\w*])|\[[^\]]+\]\([^)]+\))')


def add_inline(paragraph, text, size=None, bold=False, italic=False):
    text = text.replace('<br/>', '\n').replace('&lt;', '<').replace('&gt;', '>')
    text = re.sub(r'<(https?://[^>]+)>', r'\1', text)
    for part in INLINE.split(text):
        if not part:
            continue
        if part.startswith('**') and part.endswith('**'):
            add_inline(paragraph, part[2:-2], size, True, italic)
            continue
        link = re.fullmatch(r'\[([^\]]+)\]\([^)]+\)', part)
        if link:
            add_inline(paragraph, link.group(1), size, bold, italic)
            continue
        code = part.startswith('`') and part.endswith('`') and len(part) > 1
        slanted = not code and len(part) > 2 and part[0] == part[-1] == '*'
        run = paragraph.add_run(part[1:-1] if code or slanted else part)
        run.bold = bold or None
        run.italic = (italic or slanted) or None
        if size:
            run.font.size = Pt(size)
        if code:
            set_font(run, size=(size or 13) - 1.5, name='Consolas')


def para(doc_or_cell, text='', size=None, bold=False, italic=False, align=None,
         before=None, after=None, indent=None, keep=False, style=None, single=False):
    p = doc_or_cell.add_paragraph(style=style)
    if text:
        add_inline(p, text, size, bold, italic)
    fmt = p.paragraph_format
    if align is not None:
        p.alignment = align
    if before is not None:
        fmt.space_before = Pt(before)
    if after is not None:
        fmt.space_after = Pt(after)
    if indent is not None:
        fmt.first_line_indent = Cm(indent)
    if keep:
        fmt.keep_with_next = True
    if single:
        fmt.line_spacing = 1.0
    return p


CENTER, JUSTIFY, LEFT = (WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.JUSTIFY,
                         WD_ALIGN_PARAGRAPH.LEFT)


def shade(cell, fill):
    cell._tc.get_or_add_tcPr().append(el('w:shd', val='clear', color='auto', fill=fill))


def text_width_cm(section):
    return (section.page_width - section.left_margin - section.right_margin) / 360000


def make_table(doc, rows, widths=None, size=11.5, header=True, borders=True):
    cols = max(len(r) for r in rows)
    table = doc.add_table(rows=len(rows), cols=cols)
    if borders:
        table.style = 'Table Grid'
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    total = text_width_cm(doc.sections[-1])
    if widths is None:
        # Mỗi cột đủ rộng cho từ dài nhất (để không ngắt giữa từ), phần còn lại chia theo
        # lượng chữ
        per_char = size * 0.0200
        need, weights = [], []
        for c in range(cols):
            texts = [re.sub(r'\]\([^)]*\)|[`*\[]', '', r[c]) for r in rows if c < len(r)]
            longest = max((len(w) for t in texts for w in t.replace('<br/>', ' ').split()),
                          default=1)
            need.append(min(longest * per_char + 0.55, total * 0.45))
            weights.append(min(sum(map(len, texts)) / len(texts), 70) ** 0.8 + 1)
        if sum(need) >= total:
            widths = [n / sum(need) * total for n in need]
        else:
            widths = [total * w / sum(weights) for w in weights]
            for _ in range(cols):
                short = [c for c in range(cols) if widths[c] < need[c] - 1e-6]
                if not short:
                    break
                for c in short:
                    widths[c] = need[c]
                fixed = [c for c in range(cols) if widths[c] <= need[c] + 1e-6]
                free = [c for c in range(cols) if c not in fixed]
                rest = total - sum(widths[c] for c in fixed)
                for c in free:
                    widths[c] = rest * weights[c] / sum(weights[k] for k in free)
    else:
        widths = [w / sum(widths) * total for w in widths]
    grid = table._tbl.tblGrid.findall(qn('w:gridCol'))
    for column, width in zip(grid, widths):
        column.set(qn('w:w'), str(int(width * 567)))
    table.autofit = False
    for i, row in enumerate(rows):
        for c in range(cols):
            cell = table.cell(i, c)
            cell.width = Cm(widths[c])
            p = cell.paragraphs[0]
            fmt = p.paragraph_format
            fmt.space_after = Pt(1)
            fmt.space_before = Pt(1)
            fmt.line_spacing = 1.0
            fmt.first_line_indent = Cm(0)
            p.alignment = LEFT
            add_inline(p, row[c] if c < len(row) else '', size, bold=header and i == 0)
            if header and i == 0:
                shade(cell, 'D9E2F3')
                p.alignment = CENTER
        tr_pr = table.rows[i]._tr.get_or_add_trPr()
        tr_pr.append(el('w:cantSplit'))
        if header and i == 0:
            tr_pr.append(el('w:tblHeader'))
    return table


def apply_page(section, kind):
    (width, height), (left, right, top, bottom) = PAGES[kind]
    section.orientation = WD_ORIENT.LANDSCAPE if width > height else WD_ORIENT.PORTRAIT
    section.page_width, section.page_height = Cm(width), Cm(height)
    section.left_margin, section.right_margin = Cm(left), Cm(right)
    section.top_margin, section.bottom_margin = Cm(top), Cm(bottom)
    section.footer_distance = Cm(1.0)


def page_numbering(section, start=None, fmt=None):
    sect = section._sectPr
    for old in sect.findall(qn('w:pgNumType')):
        sect.remove(old)
    attrs = {}
    if start is not None:
        attrs['start'] = start
    if fmt:
        attrs['fmt'] = fmt
    if attrs:
        node = el('w:pgNumType', **attrs)
        anchor = sect.find(qn('w:cols'))
        if anchor is not None:
            anchor.addprevious(node)
        else:
            sect.append(node)


def page_border(section, enabled):
    sect = section._sectPr
    for old in sect.findall(qn('w:pgBorders')):
        sect.remove(old)
    if not enabled:
        return
    borders = el('w:pgBorders', offsetFrom='text')
    for side in ('top', 'left', 'bottom', 'right'):
        borders.append(el('w:' + side, val='thinThickSmallGap', sz=24, space=12, color='1F3864'))
    sect.find(qn('w:pgMar')).addnext(borders)


# ------------------------------------------------------------- Markdown reader
def split_row(line):
    return [c.strip().replace('\\|', '|') for c in re.split(r'(?<!\\)\|', line.strip())[1:-1]]


def parse(text):
    lines = text.replace('\r\n', '\n').split('\n')
    blocks, i = [], 0
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
        elif line.startswith('```'):
            lang, body = line[3:].strip(), []
            i += 1
            while not lines[i].startswith('```'):
                body.append(lines[i])
                i += 1
            blocks.append(('mermaid' if lang == 'mermaid' else 'code', '\n'.join(body)))
            i += 1
        elif line.startswith('#'):
            level = len(line) - len(line.lstrip('#'))
            blocks.append(('heading', (level, line[level:].strip())))
            i += 1
        elif line.startswith('|'):
            rows = []
            while i < len(lines) and lines[i].startswith('|'):
                if not re.fullmatch(r'\|[\s:|-]+\|', lines[i].strip()):
                    rows.append(split_row(lines[i]))
                i += 1
            blocks.append(('table', rows))
        elif line.startswith('>'):
            body = []
            while i < len(lines) and lines[i].startswith('>'):
                body.append(lines[i][1:].strip())
                i += 1
            blocks.append(('quote', ' '.join(body)))
        elif re.match(r'!\[[^\]]*\]\([^)]+\)\s*$', line):
            alt, src = re.match(r'!\[([^\]]*)\]\(([^)]+)\)', line).groups()
            blocks.append(('image', (alt, src)))
            i += 1
        elif re.match(r'\s*([-*]|\d+\.)\s+', line):
            items = []
            while i < len(lines):
                m = re.match(r'(\s*)([-*]|\d+\.)\s+(.*)', lines[i])
                if m:
                    ordered = m.group(2)[0].isdigit()
                    mark = m.group(2) if ordered else None
                    items.append([len(m.group(1)) // 2, mark, m.group(3)])
                    i += 1
                elif lines[i].startswith('  ') and lines[i].strip():
                    items[-1][2] += ' ' + lines[i].strip()
                    i += 1
                else:
                    break
            blocks.append(('list', items))
        else:
            body = [line.strip()]
            i += 1
            while i < len(lines) and lines[i].strip() and not re.match(
                    r'(```|#|\||>|!\[|\s*[-*]\s|\s*\d+\.\s)', lines[i]):
                body.append(lines[i].strip())
                i += 1
            blocks.append(('paragraph', ' '.join(body)))
    return blocks


def compact_flows(rows):
    if rows[0] != ['STT', 'Nguồn', 'Đích', 'Dòng dữ liệu']:
        return rows
    groups = {}
    for number, source, target, name in rows[1:]:
        groups.setdefault((source, target), []).append((int(number), name))

    def ranges(numbers):
        parts, start = [], 0
        for i in range(1, len(numbers) + 1):
            if i == len(numbers) or numbers[i] != numbers[i - 1] + 1:
                first, last = numbers[start], numbers[i - 1]
                parts.append(str(first) if first == last else f'{first}–{last}')
                start = i
        return ', '.join(parts)

    return [rows[0]] + [[ranges([n for n, _ in v]), a, b, '; '.join(t for _, t in v)]
                        for (a, b), v in groups.items()]


def number_headings(blocks, chapter):
    """Giữ số đã có; mục chưa đánh số được đánh tiếp theo mục cha."""
    prefix = {1: chapter}
    count = {}
    out = []
    for kind, data in blocks:
        if kind == 'heading' and data[0] > 1:
            level, title = data
            parent = prefix.get(level - 1, chapter)
            found = re.match(r'(\d+(?:\.\d+)+)\.?\s+(.*)', title)
            if found:
                number, title = found.groups()
                count[parent] = int(number.split('.')[-1])
            else:
                count[parent] = count.get(parent, 0) + 1
                number = f'{parent}.{count[parent]}'
            prefix[level] = number
            data = (level, f'{number}. {title}')
        out.append((kind, data))
    return out


def plain(title):
    return re.sub(r'[`*]', '', re.sub(r'^[\dA-Z]+(\.\d+)*\.\s*', '', title))


def png_size(path):
    with open(path, 'rb') as handle:
        return struct.unpack('>II', handle.read(24)[16:24])


# -------------------------------------------------------------------- Document
doc = Document()
normal = doc.styles['Normal']
set_font(normal, 13)
normal.paragraph_format.line_spacing = 1.15
normal.paragraph_format.space_after = Pt(3)
for name, size, italic in (('Heading 1', 15, False), ('Heading 2', 14, False),
                           ('Heading 3', 13, False), ('Heading 4', 13, True)):
    style = doc.styles[name]
    set_font(style, size, True, italic)
    style.font.color.rgb = RGBColor(0, 0, 0)
    fmt = style.paragraph_format
    fmt.space_before, fmt.space_after = Pt(10), Pt(6)
    fmt.keep_with_next = True
    fmt.line_spacing = 1.2
    if name == 'Heading 1':
        fmt.alignment = CENTER
        fmt.space_before = Pt(0)
        fmt.space_after = Pt(14)
for name in ('List Bullet', 'List Bullet 2', 'List Number', 'Caption'):
    set_font(doc.styles[name], 12 if name == 'Caption' else 13)
caption_style = doc.styles['Caption']
caption_style.font.color.rgb = RGBColor(0, 0, 0)
caption_style.font.bold = False
caption_style.font.italic = True
caption_style.paragraph_format.alignment = CENTER
caption_style.paragraph_format.line_spacing = 1.0

from docx.enum.style import WD_STYLE_TYPE  # noqa: E402

for level, left, bold in ((1, 0, True), (2, 0.5, False), (3, 1.1, False)):
    style = doc.styles.add_style(f'toc {level}', WD_STYLE_TYPE.PARAGRAPH)
    style.base_style = normal
    set_font(style, 12.5 if level < 3 else 12, bold)
    style.paragraph_format.left_indent = Cm(left)
    style.paragraph_format.space_after = Pt(0)
    style.paragraph_format.line_spacing = 1.1
    style.paragraph_format.tab_stops.add_tab_stop(Cm(15.9), alignment=2, leader=1)
figures_style = doc.styles.add_style('table of figures', WD_STYLE_TYPE.PARAGRAPH)
figures_style.base_style = normal
set_font(figures_style, 12)
figures_style.paragraph_format.space_after = Pt(0)
figures_style.paragraph_format.line_spacing = 1.1
figures_style.paragraph_format.tab_stops.add_tab_stop(Cm(15.9), alignment=2, leader=1)

settings = doc.settings.element
zoom = settings.find(qn('w:zoom'))
if zoom is not None:
    zoom.set(qn('w:percent'), '100')

# ---------------------------------------------------------------- Trang bìa
first = doc.sections[0]
apply_page(first, 'A4p')
page_border(first, True)
para(doc, 'TRƯỜNG ĐẠI HỌC SÀI GÒN', 15, True, align=CENTER, after=0)
para(doc, 'KHOA CÔNG NGHỆ THÔNG TIN', 14, True, align=CENTER, after=0)
para(doc, '———o0o———', 13, align=CENTER)
para(doc, 'BÁO CÁO ĐỒ ÁN', 24, True, align=CENTER, before=48, after=8)
para(doc, 'Học phần: Phân tích thiết kế hệ thống thông tin', 15, True, align=CENTER)
para(doc, f'**Tên đề tài:** {DOTS}', 14, align=LEFT, before=30)
para(doc, DOTS + DOTS[:22], 14, align=LEFT)
para(doc, f'**Nhóm:** {DOTS[:30]} (do giảng viên quy định)', 14, align=LEFT, before=8)
para(doc, f'**Giảng viên:** {DOTS[:50]}', 14, align=LEFT, before=8, after=16)
para(doc, 'Thành viên nhóm:', 13, True, keep=True)
make_table(doc, [['STT', 'MSSV', 'Họ tên']] + [[str(i), '', ''] for i in range(1, 6)],
           widths=[1.5, 4, 10], size=13)
para(doc, 'TP. Hồ Chí Minh, ngày ...... tháng ...... năm 2026', 13, italic=True,
     align=CENTER, before=56)

# ---------------------------------------------------------- Biên bản đánh giá
sheet = doc.add_section(WD_SECTION.NEW_PAGE)
apply_page(sheet, 'A4p')
page_border(sheet, False)
head = make_table(doc, [['**Trường Đại học Sài Gòn**\n**Khoa Công Nghệ Thông Tin**',
                         '**Cộng Hoà Xã Hội Chủ Nghĩa Việt Nam**\n**Độc lập – Tự do – Hạnh phúc**']],
                  widths=[6.5, 9.5], size=11.5, header=False, borders=False)
for cell in head.rows[0].cells:
    cell.paragraphs[0].alignment = CENTER
para(doc, 'BIÊN BẢN ĐÁNH GIÁ ĐỒ ÁN GIỮA KỲ', 15, True, align=CENTER, before=14, after=2)
para(doc, 'Học phần: Phân tích thiết kế hệ thống thông tin — Sinh viên: CNTT & TUD', 12.5,
     align=CENTER)
score = make_table(doc, [['ĐIỂM SỐ', 'ĐIỂM CHỮ', 'GV CHẤM'], ['\n\n', '', '']], size=12)
para(doc, f'Nhóm: (do giảng viên quy định) {DOTS[:40]}', before=10)
para(doc, f'Tên đề tài: {DOTS}{DOTS[:15]}')
para(doc, DOTS + DOTS[:34])
para(doc, 'Ngày ....... tháng ....... năm 2026', italic=True, align=WD_ALIGN_PARAGRAPH.RIGHT)
para(doc, 'Thành viên nhóm:', bold=True, keep=True)
make_table(doc, [['STT', 'MSSV', 'Họ tên', 'Khối lượng công việc (%)', 'Điểm', 'Ký tên']]
           + [[str(i), '\n', '', '', '', ''] for i in range(1, 6)],
           widths=[1.4, 2.8, 4.5, 3.0, 1.6, 2.4], size=12)
para(doc, '**Yêu cầu:** Nhóm tối đa 5 sinh viên, tìm hiểu và xây dựng HTTT cho một doanh nghiệp '
          'thương mại (thiết kế một phần nhỏ của HTTT: viết phần mềm hoặc website bán hàng: admin, '
          'quản lý kho, người bán hàng).', 12, align=JUSTIFY, before=10)
para(doc, '**Lưu ý:** Điểm được chấm theo thang điểm yêu cầu của đồ án. Thành viên có tỷ lệ tham '
          'gia cao nhất được xem như 100% và có trọn số điểm đồ án; các thành viên còn lại dựa '
          'trên tỷ lệ % để tính điểm cá nhân.', 12, align=JUSTIFY)

title = para(doc, 'BẢNG YÊU CẦU', 14, True, align=CENTER, after=6, keep=True)
title.paragraph_format.page_break_before = True
make_table(doc, [
    ['STT', 'Yêu cầu', 'Điểm', 'ĐĐ'],
    ['', 'Báo cáo đồ án (in): bảng kế hoạch làm việc, tự đánh giá % của từng thành viên; đủ các '
         'phần theo yêu cầu; định dạng theo tiêu chuẩn; hướng dẫn cài đặt và sử dụng. Tệp nộp: '
         'readme.txt, source code, báo cáo, script SQL. Dữ liệu demo đầy đủ, tài khoản thử, một '
         'vài giao dịch.', '', ''],
    ['**I**', '**Phần trình bày báo cáo**', '', ''],
    ['1', 'Phần chung: giới thiệu HTTT (công việc, chức năng, mục tiêu, dữ liệu vào/ra, xử lý); sơ '
          'đồ chức năng, sơ đồ ngữ cảnh, luồng dữ liệu mức đỉnh, dưới đỉnh', 'Tối đa 10 điểm', ''],
    ['2', 'Thiết kế CSDL (5 đ): lược đồ dựa trên các kho dữ liệu; bảng mô tả bảng và thuộc tính. '
          'Thiết kế giao diện (5 đ): hình ảnh, giới thiệu chi tiết chức năng và hoạt động',
     'Tối đa 10 điểm', ''],
    ['4', 'Tổng kết: phương án cài đặt, tài liệu hướng dẫn sử dụng; ưu nhược điểm và hướng phát '
          'triển', '10 điểm', ''],
    ['', '**TỔNG CỘNG I**', '**30 điểm**', ''],
    ['**II**', '**Xây dựng phần mềm**', '', ''],
    ['1', 'Thiết kế và cài đặt CSDL: đầy đủ các bảng; các bảng có dữ liệu thử để demo',
     'Tối đa 20 đ', ''],
    ['2', 'Giao diện ADMIN tách biệt với giao diện người quản lý kho và người bán hàng; Admin quản '
          'lý user (thêm, xóa, sửa, phân quyền)', '10 điểm', ''],
    ['A3', 'Người mua hàng: xem thông tin hàng hóa, số lượng; tìm kiếm; lọc theo giá bán, tên sản '
           'phẩm; thực hiện chức năng mua hàng', '20 điểm', ''],
    ['A4', 'Nhân viên bán hàng: duyệt, hủy đơn; in và lưu trữ hóa đơn; xem hóa đơn trong thời điểm '
           'tùy chọn; thống kê, báo cáo bán hàng; thêm, xóa, sửa sản phẩm. Duyệt đơn thì số lượng '
           'trong kho giảm, hủy đơn thì được trả lại', '20 điểm', ''],
    ['', '**TỔNG CỘNG II**', '**70 điểm**', ''],
    ['', '**ĐIỂM ĐỒ ÁN = (TCI + TCII)**', '**100**', ''],
], widths=[1.2, 11.2, 2.4, 1.2], size=12)
para(doc, 'Đề tài thực hiện theo hướng A (Mua hàng).', 12, italic=True, before=6)

# --------------------------------------------------------------------- Mục lục
toc = doc.add_section(WD_SECTION.NEW_PAGE)
apply_page(toc, 'A4p')
toc.footer.is_linked_to_previous = False
footer = toc.footer.paragraphs[0]
footer.alignment = CENTER
add_field(footer, 'PAGE', 'i')
page_numbering(toc, start=1, fmt='lowerRoman')
# Trang bìa và biên bản không đánh số: phần đầu có chân trang rỗng
for section in (first, sheet):
    section.footer.is_linked_to_previous = False
    section.footer.paragraphs[0].text = ''


def listing(heading, instruction, new_page):
    p = para(doc, heading, 15, True, align=CENTER, after=10, keep=True)
    p.paragraph_format.page_break_before = new_page
    add_field(para(doc), instruction, 'Cập nhật trường (F9) để hiện danh mục.')


listing('MỤC LỤC', 'TOC \\o "1-2" \\h \\z \\u', False)
listing('DANH MỤC HÌNH', 'TOC \\h \\z \\c "Hình"', True)
listing('DANH MỤC BẢNG', 'TOC \\h \\z \\c "Bảng"', True)

# ------------------------------------------------------------------- Nội dung
current = {'kind': None}


def new_section(kind, restart=False):
    section = doc.add_section(WD_SECTION.NEW_PAGE)
    apply_page(section, kind)
    page_numbering(section, start=1 if restart else None, fmt='decimal' if restart else None)
    if restart:
        section.footer.is_linked_to_previous = False
        p = section.footer.paragraphs[0]
        for child in list(p._p):
            if child.tag != qn('w:pPr'):
                p._p.remove(child)
        p.alignment = CENTER
        add_field(p, 'PAGE', '1')
    else:
        section.footer.is_linked_to_previous = True
    current['kind'] = kind


def caption(label, chapter, number, text, above):
    p = doc.add_paragraph(style='Caption')
    p.add_run(f'{label} {chapter}.')
    add_field(p, f'SEQ {label} \\* ARABIC' + (' \\r 1' if number == 1 else ''), str(number))
    p.add_run('. ')
    add_inline(p, text)
    fmt = p.paragraph_format
    fmt.space_before, fmt.space_after = (Pt(6), Pt(4)) if above else (Pt(3), Pt(10))
    fmt.keep_with_next = above


def picture(path, width_cm, height_cm):
    w, h = png_size(path)
    width = min(width_cm, height_cm * w / h)
    p = para(doc, align=CENTER, after=0, indent=0, keep=True, single=True)
    p.add_run().add_picture(str(path), width=Cm(width))


files = sorted(f for f in DOCS.glob('[01]*.md') if not f.name.startswith(('00', '13')))
started = False
missing = []
for path in files:
    appendix = path.name.startswith('13')
    chapter = 'A' if appendix else str(int(path.name[:2]))
    blocks = number_headings(parse(path.read_text(encoding='utf-8')), chapter)
    blocks = [(k, compact_flows(d) if k == 'table' else d) for k, d in blocks]

    # Mỗi khối thuộc một khổ trang; đề mục và đoạn dẫn đi cùng sơ đồ khổ lớn
    layout = ['A4p'] * len(blocks)
    diagram_index = 0
    for i, (kind, data) in enumerate(blocks):
        if kind != 'mermaid':
            continue
        info = META[hashlib.md5(data.encode()).hexdigest()[:12]]
        if info['page'] == 'A4p':
            continue
        layout[i] = info['page']
        j = i - 1
        while j >= 0 and (blocks[j][0] == 'heading' and blocks[j][1][0] > 1
                          or blocks[j][0] == 'paragraph' and len(blocks[j][1]) < 420):
            layout[j] = info['page']
            j -= 1
        if j >= 0 and blocks[j][0] == 'heading' and blocks[j][1][0] == 1:
            layout[j] = info['page']

    heading_text, figure, table = '', 0, 0
    noted = set()
    used_captions = {}
    for i, (kind, data) in enumerate(blocks):
        wanted = layout[i]
        chapter_start = kind == 'heading' and data[0] == 1
        if wanted != current['kind']:
            new_section(wanted, restart=not started)
            started, broke = True, True
        else:
            broke = False

        if kind == 'heading':
            level, text = data
            heading_text = text
            if level == 1:
                if not appendix:
                    number, text = re.match(r'(\d+)\.\s*(.*)', text).groups()
                    text = f'CHƯƠNG {number}. {text.upper()}'
                else:
                    text = text.upper()
            p = doc.add_heading('', level=min(level, 4))
            add_inline(p, text)
            if level == 1 and not broke:
                p.paragraph_format.page_break_before = True
        elif kind == 'paragraph':
            lead_in = i + 1 < len(blocks) and blocks[i + 1][0] in ('table', 'list', 'code')
            para(doc, data, align=JUSTIFY, indent=0 if data.startswith('**') else 1.0,
                 keep=lead_in)
        elif kind == 'quote':
            p = para(doc, data, 12.5, align=JUSTIFY, before=4, after=8)
            p.paragraph_format.left_indent = Cm(0.4)
            p.paragraph_format.right_indent = Cm(0.4)
            ppr = p._p.get_or_add_pPr()
            border = el('w:pBdr')
            for side in ('top', 'left', 'bottom', 'right'):
                border.append(el('w:' + side, val='single', sz=6, space=4, color='7F6000'))
            ppr.insert_element_before(border, 'w:shd', 'w:tabs', 'w:spacing', 'w:ind', 'w:jc')
            ppr.insert_element_before(el('w:shd', val='clear', color='auto', fill='FFF2CC'),
                                      'w:tabs', 'w:spacing', 'w:ind', 'w:jc')
        elif kind == 'list':
            counters = {}
            for depth, mark, text in data:
                if mark:  # số được ghi thẳng để mỗi danh sách bắt đầu lại từ 1
                    p = para(doc, f'{mark} {text}', align=JUSTIFY, after=2)
                    p.paragraph_format.left_indent = Cm(1.2 + 0.6 * depth)
                    p.paragraph_format.first_line_indent = Cm(-0.6)
                else:
                    p = para(doc, text, align=JUSTIFY, after=2,
                             style='List Bullet 2' if depth else 'List Bullet')
        elif kind == 'code':
            for line in data.split('\n'):
                p = doc.add_paragraph()
                set_font(p.add_run(line or ' '), 9.5, name='Consolas')
                fmt = p.paragraph_format
                fmt.space_after, fmt.line_spacing, fmt.left_indent = Pt(0), 1.0, Cm(0.5)
                p._p.get_or_add_pPr().insert_element_before(
                    el('w:shd', val='clear', color='auto', fill='F2F2F2'),
                    'w:tabs', 'w:spacing', 'w:ind', 'w:jc')
        elif kind == 'table':
            table += 1
            base = plain(heading_text)
            if appendix:
                base = f'Kết quả kiểm thử – {base[0].lower()}{base[1:]}'
            used_captions[base] = used_captions.get(base, 0) + 1
            text = base if used_captions[base] == 1 else f'{base} ({used_captions[base]})'
            caption('Bảng', chapter, table, text, above=True)
            make_table(doc, data, size=10 if len(data[0]) > 3 else 10.5)
            para(doc, after=2, single=True)
        elif kind == 'image':
            alt, src = data
            source = DOCS / src
            if not source.exists():
                missing.append(src)
                continue
            figure += 1
            w, h = png_size(source)
            # ảnh chụp cả trang được cao hơn; ảnh thường để hai hình vừa một trang
            picture(source, text_width_cm(doc.sections[-1]), 14.0 if h > w else 7.2)
            caption('Hình', chapter, figure, alt, above=False)
        elif kind == 'mermaid':
            figure += 1
            key = hashlib.md5(data.encode()).hexdigest()[:12]
            info = META[key]
            diagram_index += 1
            section = doc.sections[-1]
            room = (section.page_height - section.top_margin - section.bottom_margin) / 360000 - (4.5 if info['numbered'] else 3.0)
            width = min(text_width_cm(section), info['wpt'] * 2.54 / 72)
            picture(DIAGRAMS / f'{key}.png', width, min(room, info['hpt'] * 2.54 / 72))
            text = plain(heading_text)
            if text == 'Sơ đồ tổng thể':
                text = 'DFD mức đỉnh – sơ đồ tổng thể'
            if text in ('Sơ đồ', 'Sơ đồ phân rã chức năng'):
                text = {'4': 'Sơ đồ ngữ cảnh'}.get(chapter, text)
            if re.match(r'(Nhóm chức năng|Phần [abc]|Tiến trình|Hàng hóa|Giỏ hàng|Tài khoản)', text):
                prefix = {'3': 'Sơ đồ phân rã chức năng – ', '5': 'DFD mức đỉnh – ',
                          '7': 'Lược đồ nhóm '}.get(chapter, '')
                text = prefix + text[0].lower() + text[1:]
            if text.startswith('Phân rã tiến trình'):
                text = 'DFD dưới đỉnh – ' + text[0].lower() + text[1:]
            caption('Hình', chapter, figure, text, above=False)
            if info['numbered'] and chapter not in noted:
                noted.add(chapter)
                para(doc, 'Để sơ đồ gọn, mỗi mũi tên trong các hình của chương này ghi **số thứ tự** '
                          'của dòng dữ liệu. Tên đầy đủ xem ở bảng dòng dữ liệu của chương.',
                     12, italic=True, align=JUSTIFY)

doc.core_properties.title = 'Báo cáo đồ án Phân tích thiết kế hệ thống thông tin'
doc.core_properties.author = ''
doc.core_properties.last_modified_by = ''
doc.core_properties.comments = ''
doc.save(OUT)
print('saved', OUT, 'missing images:', missing)
