#!/usr/bin/env python3
"""md2html.py — 把 markdown 转成自包含 HTML（零依赖，build.sh 调用）

用法：python3 md2html.py input.md output.html [title]
  不给 title 则取第一个 # 标题
"""

import re, sys, html as html_mod


def parse_table_line(line: str) -> list[str]:
    """解析 | col | col | 行，返回 cell 列表"""
    line = line.strip()
    if line.startswith('|'):
        line = line[1:]
    if line.endswith('|'):
        line = line[:-1]
    return [c.strip() for c in line.split('|')]


def is_separator_row(cells: list[str]) -> bool:
    """判断是否是 |---|---| 分隔行"""
    return all(re.fullmatch(r':?-{2,}:?', c) for c in cells if c.strip())


def md2html(text: str) -> str:
    """逐行转换 markdown → HTML body 内容"""
    lines = text.split('\n')
    out: list[str] = []
    i = 0

    in_code_block = False
    code_lines: list[str] = []
    code_lang = ''
    in_table = False
    table_rows: list[list[str]] = []
    in_list = False  # unordered
    in_olist = False  # ordered
    pending_blank = False  # 延迟输出空行，避免连续空行

    def flush_paragraph():
        nonlocal pending_blank
        if pending_blank:
            out.append('</p>')
            pending_blank = False

    def flush_list():
        nonlocal in_list
        if in_list:
            out.append('</ul>')
            in_list = False

    def flush_olist():
        nonlocal in_olist
        if in_olist:
            out.append('</ol>')
            in_olist = False

    def flush_table():
        nonlocal in_table, table_rows
        if in_table and len(table_rows) >= 2:
            # 补全缺少的列数
            max_cols = max(len(r) for r in table_rows)
            out.append('<table>')
            # header
            out.append('<thead><tr>')
            for c in table_rows[0]:
                out.append(f'<th>{process_inline(c)}</th>')
            if len(table_rows[0]) < max_cols:
                for _ in range(max_cols - len(table_rows[0])):
                    out.append('<th></th>')
            out.append('</tr></thead>')
            # body (skip separator row at index 1)
            out.append('<tbody>')
            for row in table_rows[2:]:
                out.append('<tr>')
                for j in range(max_cols):
                    cell = row[j] if j < len(row) else ''
                    out.append(f'<td>{process_inline(cell)}</td>')
                out.append('</tr>')
            out.append('</tbody>')
            out.append('</table>')
        in_table = False
        table_rows = []

    def process_inline(text: str) -> str:
        """处理行内格式：链接、粗体、斜体、行内代码、删除线"""
        # 转义 HTML（除了我们生成的标签）
        text = html_mod.escape(text, quote=False)
        # 行内代码（先处理，避免内部格式被二次处理）
        text = re.sub(r'`([^`]+)`', r'<code>\1</code>', text)
        # 粗体+斜体
        text = re.sub(r'\*\*\*(.+?)\*\*\*', r'<strong><em>\1</em></strong>', text)
        # 粗体
        text = re.sub(r'\*\*(.+?)\*\*', r'<strong>\1</strong>', text)
        # 斜体
        text = re.sub(r'\*(.+?)\*', r'<em>\1</em>', text)
        # 链接 [text](url)
        text = re.sub(r'\[([^\]]+)\]\(([^)]+)\)', r'<a href="\2">\1</a>', text)
        # 删除线
        text = re.sub(r'~~(.+?)~~', r'<del>\1</del>', text)
        # 三个以上星号的分隔线（在非列表上下文中）
        text = re.sub(r'^\*{3,}$', '<hr>', text)
        return text

    while i < len(lines):
        line = lines[i]

        # 代码块
        if line.strip().startswith('```'):
            flush_paragraph()
            flush_list()
            flush_olist()
            flush_table()
            if in_code_block:
                code_text = '\n'.join(code_lines)
                code_text = html_mod.escape(code_text)
                cls = f' class="language-{code_lang}"' if code_lang else ''
                out.append(f'<pre><code{cls}>{code_text}</code></pre>')
                code_lines = []
                code_lang = ''
                in_code_block = False
            else:
                code_lang = line.strip()[3:].strip()
                in_code_block = True
            i += 1
            continue

        if in_code_block:
            code_lines.append(line)
            i += 1
            continue

        stripped = line.strip()

        # 空白行
        if not stripped:
            if in_table:
                flush_table()
            elif not in_list and not in_olist:
                flush_paragraph()
            i += 1
            continue

        # 水平线
        if re.fullmatch(r'[-*_]{3,}', stripped):
            flush_paragraph()
            flush_list()
            flush_olist()
            flush_table()
            out.append('<hr>')
            i += 1
            continue

        # 标题
        m = re.match(r'^(#{1,6})\s+(.+)$', stripped)
        if m:
            flush_paragraph()
            flush_list()
            flush_olist()
            flush_table()
            level = len(m.group(1))
            content = process_inline(m.group(2))
            out.append(f'<h{level}>{content}</h{level}>')
            i += 1
            continue

        # 无序列表
        m = re.match(r'^[-*+]\s+(.+)$', stripped)
        if m:
            flush_paragraph()
            flush_olist()
            flush_table()
            if not in_list:
                out.append('<ul>')
                in_list = True
            out.append(f'<li>{process_inline(m.group(1))}</li>')
            i += 1
            continue

        # 有序列表
        m = re.match(r'^(\d+)\.\s+(.+)$', stripped)
        if m:
            flush_paragraph()
            flush_list()
            flush_table()
            if not in_olist:
                out.append('<ol>')
                in_olist = True
            out.append(f'<li>{process_inline(m.group(2))}</li>')
            i += 1
            continue

        # 表格（需要连续的多行）
        if '|' in stripped and not stripped.startswith('>'):
            flush_list()
            flush_olist()
            flush_paragraph()
            if not in_table:
                in_table = True
                table_rows = []
            cells = parse_table_line(stripped)
            table_rows.append(cells)
            i += 1
            continue

        # 引用块
        if stripped.startswith('>'):
            flush_list()
            flush_olist()
            flush_table()
            # 收集连续引用行
            quote_lines = []
            while i < len(lines) and lines[i].strip().startswith('>'):
                q = lines[i].strip()
                q = re.sub(r'^>\s?', '', q)
                quote_lines.append(q)
                i += 1
            quote_text = '<br>'.join(process_inline(q) for q in quote_lines)
            out.append(f'<blockquote>{quote_text}</blockquote>')
            continue

        # 普通段落
        flush_list()
        flush_olist()
        flush_table()
        if not pending_blank:
            out.append('<p>')
            pending_blank = True
        else:
            # 段落内换行
            out.append('<br>')
        out.append(process_inline(stripped))
        i += 1

    # 收尾
    flush_paragraph()
    flush_list()
    flush_olist()
    flush_table()

    return '\n'.join(out)


CSS = '''\
body {
    max-width: 720px;
    margin: 40px auto;
    padding: 0 20px;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC",
                 "Microsoft YaHei", "Noto Sans SC", sans-serif;
    font-size: 16px;
    line-height: 1.8;
    color: #1a1a1a;
}
h1 { font-size: 1.8em; margin-top: 1.2em; margin-bottom: 0.4em; border-bottom: 2px solid #e8e8e8; padding-bottom: 0.3em; }
h2 { font-size: 1.4em; margin-top: 1.4em; margin-bottom: 0.3em; }
h3 { font-size: 1.15em; margin-top: 1.2em; margin-bottom: 0.2em; }
h4, h5, h6 { font-size: 1.05em; margin-top: 1em; margin-bottom: 0.2em; }
p { margin: 0.8em 0; }
ul, ol { margin: 0.6em 0; padding-left: 1.8em; }
li { margin: 0.3em 0; }
blockquote {
    margin: 1em 0; padding: 0.6em 1em;
    border-left: 4px solid #4a90d9;
    background: #f5f7fa; color: #333;
}
blockquote p { margin: 0; }
pre {
    background: #f0f2f5; padding: 1em 1.2em; border-radius: 6px;
    overflow-x: auto; font-size: 0.9em; line-height: 1.6;
}
code { background: #f0f2f5; padding: 2px 6px; border-radius: 3px; font-size: 0.92em; }
pre code { background: none; padding: 0; }
table { border-collapse: collapse; width: 100%; margin: 1em 0; }
th, td { border: 1px solid #ddd; padding: 8px 12px; text-align: left; }
th { background: #f5f7fa; font-weight: 600; }
tr:nth-child(even) td { background: #fafbfc; }
hr { border: none; border-top: 1px solid #e8e8e8; margin: 2em 0; }
a { color: #4a90d9; text-decoration: none; }
a:hover { text-decoration: underline; }
strong { color: #1a1a1a; }
em { color: #555; }
'''


def main():
    if len(sys.argv) < 3:
        print(f'用法: {sys.argv[0]} input.md output.html [title]', file=sys.stderr)
        sys.exit(1)

    input_path = sys.argv[1]
    output_path = sys.argv[2]
    title = sys.argv[3] if len(sys.argv) > 3 else None

    with open(input_path, 'r', encoding='utf-8') as f:
        md_text = f.read()

    body = md2html(md_text)

    # 自动取标题（从第一个 # 行）
    if not title:
        m = re.search(r'^#\s+(.+)$', md_text, re.MULTILINE)
        title = m.group(1) if m else '文档'

    html = f'''<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>{html_mod.escape(title)}</title>
<style>
{CSS}
</style>
</head>
<body>
{body}
</body>
</html>'''

    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(html)

    print(f'  {input_path} → {output_path}  ({len(html):,} bytes)')


if __name__ == '__main__':
    main()
