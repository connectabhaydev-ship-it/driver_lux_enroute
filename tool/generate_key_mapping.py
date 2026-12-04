#!/usr/bin/env python3
"""Build the Appium key mapping docs from every widget-keys class:
  lib/core/widget_keys/common_widget_keys.dart    (CommonWidgetKeys, shared widgets)
  lib/core/widget_keys/<feature>_widget_keys.dart (<Feature>WidgetKeys, one per feature)

Ported from the Zippiee driver app (same format and rules).

Writes:
  docs/appium_keys_mapping.md    (Feature > Screen > widgets tables)
  docs/appium_keys_mapping.xlsx  (one row per key, Screen > Widget order,
                                 plus a "New keys" sheet)

Run from the project root:  python3 tool/generate_key_mapping.py
Standard library only (no openpyxl needed).

Source format in each keys file:
  // ══ Feature: <name>
  // ── Screen: <name> | <file path>
  /// <element> | <widget> | <action>
  /// <element> | <widget> | <action> | added YYYY-MM-DD            (new key)
  /// <element> | <widget> | <action> | added YYYY-MM-DD, <note>    (e.g. renamed from old_key)
  static const name = ValueKey<String>('value');
  static ValueKey<String> name(String id) => ValueKey<String>('prefix_$id');
  // removed YYYY-MM-DD: <key value> (<reason>)                        (key taken out)

Keys with an `added` date, and `// removed` lines, are listed in the
"New keys" section of the md and the "New keys" sheet of the xlsx, newest
first. Keys from the first rollout (2026-12-01) have no date.
"""
import datetime
import re
import sys
import zipfile
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent.parent
def discover_sources():
    """CommonWidgetKeys first, then each feature's file (alphabetical)."""
    folder = ROOT / 'lib/core/widget_keys'
    common = folder / 'common_widget_keys.dart'
    files = [common] + sorted(p for p in folder.glob('*_widget_keys.dart') if p != common)
    sources = []
    for path in files:
        if not path.exists():
            continue
        m = re.search(r'abstract final class (\w+WidgetKeys)\b', path.read_text())
        if m:
            sources.append((path, m.group(1)))
    return sources


SOURCES = discover_sources()
MD = ROOT / 'docs/appium_keys_mapping.md'
XLSX = ROOT / 'docs/appium_keys_mapping.xlsx'
FIRST_ROLLOUT = '2026-12-01'
ADDED_RE = re.compile(r'added (\d{4}-\d{2}-\d{2})(?:\s*,\s*(.+))?$')
REMOVED_RE = re.compile(r'// removed (\d{4}-\d{2}-\d{2}):\s*(\S+)(?:\s*\((.*)\))?')


def parse():
    rows = []
    removed = []
    for src, cls in SOURCES:
        file_rows, file_removed = parse_file(src, cls)
        rows += file_rows
        removed += file_removed
    # Keep each feature together, in the order it first appears in the keys file.
    order = []
    for r in rows:
        if r['feature'] not in order:
            order.append(r['feature'])
    return sorted(rows, key=lambda r: order.index(r['feature'])), removed


def parse_file(src, cls):
    text = src.read_text()
    rows = []
    removed = []
    feature = screen = path = ''
    doc = None
    # Join multi-line declarations: collapse each `static ... ;` onto one line.
    lines = text.split('\n')
    i = 0
    while i < len(lines):
        line = lines[i].strip()
        m = re.match(r'// ══ Feature: (.+)', line)
        if m:
            feature = m.group(1).strip()
        m = re.match(r'// ── Screen: ([^|]+)\|\s*(.+)', line)
        if m:
            screen, path = m.group(1).strip(), m.group(2).strip()
        m = REMOVED_RE.match(line)
        if m:
            removed.append({
                'date': m.group(1), 'key': m.group(2), 'note': m.group(3) or '',
                'feature': feature, 'screen': screen, 'path': path,
            })
        if line.startswith('///') and '|' in line:
            doc = [p.strip() for p in line[3:].split('|')]
        if line.startswith('static ') and 'ValueKey<String>' in line and doc:
            decl = line
            while not decl.rstrip().endswith(';'):
                i += 1
                decl += ' ' + lines[i].strip()
            name_m = re.match(r'static (?:const (\w+)|ValueKey<String> (\w+)\(([^)]*)\))', decl)
            value_m = re.search(r"ValueKey<String>\(\s*'([^']*)'", decl.split('=', 1)[-1] if 'const' in decl else decl.split('=>', 1)[-1])
            const_name = name_m.group(1) or name_m.group(2)
            params = name_m.group(3)
            value = value_m.group(1)
            dynamic = params is not None
            display = re.sub(r'\$\{_two\([^}]*\)\}|\$\{date\.year\}', '…', value)
            display = re.sub(r'\$\{([^}]*)\}', lambda mm: '<' + mm.group(1).split('.')[-1] + '>', display)
            display = re.sub(r'\$(\w+)', r'<\1>', display)
            if 'calendar_day' in value:
                display = 'common_calendar_day_<yyyy-MM-dd>'
            element, widget, action = (doc + ['', '', ''])[:3]
            added = note = ''
            if len(doc) > 3:
                am = ADDED_RE.match(' | '.join(doc[3:]))
                if am:
                    added, note = am.group(1), am.group(2) or ''
                else:
                    # Not an `added` tag: the extra `|` belongs to the action text.
                    action = ' | '.join(doc[2:])
            rows.append({
                'feature': feature,
                'screen': screen,
                'path': path,
                'element': element,
                'widget': widget,
                'action': action,
                'key': display,
                'dart': f'{cls}.{const_name}' + (f'({params})' if dynamic else ''),
                'dynamic': 'Yes' if dynamic else 'No',
                'added': added,
                'note': note,
            })
            doc = None
        i += 1
    return rows, removed


def new_key_rows(rows, removed):
    """Dated keys and removed keys, newest first."""
    out = [dict(r, change='added' if not r['note'] else r['note']) for r in rows if r['added']]
    out += [
        {
            'added': r['date'], 'change': 'removed' + (f" ({r['note']})" if r['note'] else ''),
            'key': r['key'], 'feature': r['feature'], 'screen': r['screen'], 'element': '',
            'widget': '', 'action': '', 'dart': '', 'path': r['path'],
        }
        for r in removed
    ]
    return sorted(out, key=lambda r: r['added'], reverse=True)


def write_md(rows, removed):
    today = datetime.date.today().isoformat()
    out = [
        '# Appium Key Mapping',
        '',
        f'Generated {today} from the widget-keys classes in `lib/core/widget_keys/` by '
        '`tool/generate_key_mapping.py`. **Do not edit by hand**: change the keys '
        'file and re-run the script. Spreadsheet version: `docs/appium_keys_mapping.xlsx`.',
        '',
        f'**{len(rows)} keys** · {sum(r["dynamic"] == "Yes" for r in rows)} of them are '
        'key builders that end with an id (shown as `<id>`).',
        '',
        '## How to use',
        '',
        '- Naming: `<feature>_<screen>_<element>` in lowerCamelCase parts, e.g. '
        '`auth_signIn_phoneField`.',
        '- Find by key with the Appium Flutter integration driver: '
        '`{ using: \'key\', value: \'auth_signIn_phoneField\' }` '
        '(e.g. `driver.execute(\'flutter: waitForVisible\', { locator: { using: \'key\', '
        'value: \'…\' }, timeout: 10000 })`), or `find.byValueKey(\'…\')` in Flutter tests.',
        '- Dynamic keys end with an id from the data: a booking id, a vehicle id, a '
        'server field key, a date (`yyyy-MM-dd`) or a position (`0`, `1`, …).',
        '- Shared keys (`common_*`) appear on many screens. When one may be on screen more '
        'than once (media ⋮ button, document “change” link, item rows), find it as a '
        'descendant of the keyed card or page.',

        '',
    ]
    cell = lambda s: s.replace('|', '\\|')
    news = new_key_rows(rows, removed)
    out += [
        '## New keys',
        '',
        f'Keys added, renamed or removed after the first rollout ({FIRST_ROLLOUT}), newest '
        'first. New keys also appear in their normal screen table below.',
        '',
    ]
    if news:
        out += [
            '| Date | Change | Key | Feature | Screen | Widget (element) | Type | Action | Dart | File |',
            '|---|---|---|---|---|---|---|---|---|---|',
        ]
        for r in news:
            out.append(
                f'| {r["added"]} | {cell(r["change"])} | `{r["key"]}` | {r["feature"]} | {r["screen"]} '
                f'| {cell(r["element"])} | {"`" + r["widget"] + "`" if r["widget"] else ""} '
                f'| {r["action"]} | {"`" + r["dart"] + "`" if r["dart"] else ""} | `{r["path"]}` |'
            )
        out.append('')
    else:
        out += ['No new keys yet.', '']
    feature = screen = None
    for r in rows:
        if r['feature'] != feature:
            feature = r['feature']
            out += [f'## {feature}', '']
            screen = None
        if r['screen'] != screen:
            screen = r['screen']
            out += [
                f'### {screen}',
                '',
                f'`{r["path"]}`',
                '',
                '| Widget (element) | Type | Action | Key | Dart |',
                '|---|---|---|---|---|',
            ]
        out.append(
            f'| {cell(r["element"])} | `{r["widget"]}` | {r["action"]} | `{r["key"]}` | `{r["dart"]}` |'
        )
        nxt = rows.index(r) + 1
        if nxt == len(rows) or rows[nxt]['screen'] != screen or rows[nxt]['feature'] != feature:
            out.append('')
    MD.write_text('\n'.join(out).rstrip() + '\n')


def col(n):
    s = ''
    while n:
        n, r = divmod(n - 1, 26)
        s = chr(65 + r) + s
    return s


def sheet_xml(header, data, widths):
    rows_xml = []
    all_rows = [header] + data
    for ri, row in enumerate(all_rows, start=1):
        cells = []
        for ci, val in enumerate(row, start=1):
            style = ' s="1"' if ri == 1 else ''
            cells.append(
                f'<c r="{col(ci)}{ri}" t="inlineStr"{style}><is><t xml:space="preserve">'
                f'{escape(str(val))}</t></is></c>'
            )
        rows_xml.append(f'<row r="{ri}">{"".join(cells)}</row>')
    cols = ''.join(
        f'<col min="{i}" max="{i}" width="{w}" customWidth="1"/>' for i, w in enumerate(widths, start=1)
    )
    last = f'{col(len(header))}{len(all_rows)}'
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" '
        'activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>'
        f'<cols>{cols}</cols><sheetData>{"".join(rows_xml)}</sheetData>'
        f'<autoFilter ref="A1:{last}"/></worksheet>'
    )


def write_xlsx(rows, removed):
    header = ['#', 'Feature', 'Screen', 'Widget (element)', 'Widget type', 'Action',
              'Key', 'Dynamic id?', 'Dart constant', 'Source file', 'Added']
    data = [
        [i, r['feature'], r['screen'], r['element'], r['widget'], r['action'],
         r['key'], r['dynamic'], r['dart'], r['path'], r['added']]
        for i, r in enumerate(rows, start=1)
    ]
    widths = [6, 16, 34, 52, 24, 12, 52, 12, 52, 70, 12]
    new_header = ['Date', 'Change', 'Key', 'Feature', 'Screen', 'Widget (element)',
                  'Widget type', 'Action', 'Dart constant', 'Source file']
    new_data = [
        [r['added'], r['change'], r['key'], r['feature'], r['screen'], r['element'],
         r['widget'], r['action'], r['dart'], r['path']]
        for r in new_key_rows(rows, removed)
    ]
    screens = []
    for r in rows:
        k = (r['feature'], r['screen'], r['path'])
        if not screens or screens[-1][0] != k:
            screens.append([k, 0])
        screens[-1][1] += 1
    sdata = [[f, s, n, p] for (f, s, p), n in screens]
    sheets = [
        ('Key mapping', sheet_xml(header, data, widths)),
        ('New keys', sheet_xml(new_header, new_data, [12, 30, 52, 16, 34, 52, 24, 12, 52, 70])),
        ('Screens', sheet_xml(['Feature', 'Screen', 'Keys', 'Source file'], sdata, [16, 40, 8, 70])),
    ]
    styles = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>'
        '<font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font></fonts>'
        '<fills count="3"><fill><patternFill patternType="none"/></fill>'
        '<fill><patternFill patternType="gray125"/></fill>'
        '<fill><patternFill patternType="solid"><fgColor rgb="FF5B2C8F"/></patternFill></fill></fills>'
        '<borders count="1"><border/></borders>'
        '<cellStyleXfs count="1"><xf/></cellStyleXfs>'
        '<cellXfs count="2"><xf/><xf fontId="1" fillId="2" applyFont="1" applyFill="1"/></cellXfs>'
        '</styleSheet>'
    )
    workbook = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>'
        + ''.join(f'<sheet name="{n}" sheetId="{i}" r:id="rId{i}"/>' for i, (n, _) in enumerate(sheets, 1))
        + '</sheets>'
        '<definedNames><definedName name="_xlnm._FilterDatabase" localSheetId="0" hidden="1">'
        f"'Key mapping'!$A$1:${col(len(header))}${len(data) + 1}</definedName></definedNames>"
        '</workbook>'
    )
    wb_rels = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        + ''.join(
            f'<Relationship Id="rId{i}" Type="http://schemas.openxmlformats.org/officeDocument/2006/'
            f'relationships/worksheet" Target="worksheets/sheet{i}.xml"/>'
            for i in range(1, len(sheets) + 1)
        )
        + f'<Relationship Id="rId{len(sheets) + 1}" Type="http://schemas.openxmlformats.org/'
        'officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>'
    )
    content_types = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-'
        'officedocument.spreadsheetml.sheet.main+xml"/>'
        + ''.join(
            f'<Override PartName="/xl/worksheets/sheet{i}.xml" ContentType="application/'
            'vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
            for i in range(1, len(sheets) + 1)
        )
        + '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-'
        'officedocument.spreadsheetml.styles+xml"/></Types>'
    )
    rels = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/'
        'relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'
    )
    with zipfile.ZipFile(XLSX, 'w', zipfile.ZIP_DEFLATED) as z:
        z.writestr('[Content_Types].xml', content_types)
        z.writestr('_rels/.rels', rels)
        z.writestr('xl/workbook.xml', workbook)
        z.writestr('xl/_rels/workbook.xml.rels', wb_rels)
        z.writestr('xl/styles.xml', styles)
        for i, (_, xml) in enumerate(sheets, 1):
            z.writestr(f'xl/worksheets/sheet{i}.xml', xml)


def main():
    rows, removed = parse()
    if not rows:
        sys.exit('No keys found')
    keys = [r['key'] for r in rows]
    dupes = {k for k in keys if keys.count(k) > 1}
    if dupes:
        sys.exit('Duplicate key values: ' + ', '.join(sorted(dupes)))
    write_md(rows, removed)
    write_xlsx(rows, removed)
    news = new_key_rows(rows, removed)
    print(f'{len(rows)} keys ({len(news)} new/changed) → {MD.relative_to(ROOT)}, {XLSX.relative_to(ROOT)}')


if __name__ == '__main__':
    main()
