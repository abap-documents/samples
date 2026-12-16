"""pdf-check - every PDF of a folder opened, drawn and read by a second program.

    python -I .github/validate/pdf-check.py <folder> <barcodes.json> [<pictures>]

Each <name>.pdf is opened with pdfium (pypdfium2) and on every page

  - every character of the text has to lie on the page: text that leaves
    the page fails;
  - the page is drawn at 300 dpi and every barcode on it read with
    zxing-cpp.

barcodes.json names, per file, the barcodes that have to be read and their
content as the scanner hands it over (a GS1-128 in the notation with
parentheses) and, where it is given, the symbology identifier (]C1 for
GS1-128, ]C0 for a plain Code 128); a file without an entry may have none. With <pictures> the
first page of every file is written there as <name>.png at 100 dpi - the
pictures of the README.

The exit code is 1 when a file fails, 2 for a call without a folder. Both
tools are pinned by their hashes in .github/validate/requirements.txt.
"""
import json
import pathlib
import sys

import pypdfium2 as pdfium
import zxingcpp

# a character may stand this far (points) beyond the edge - the box of a
# glyph reaches a little further than the glyph
TOLERANCE = 0.5


def check(path, expected, pictures):
    errors = []
    try:
        doc = pdfium.PdfDocument(str(path))
    except pdfium.PdfiumError as error:
        return [f'pdfium cannot open it: {error}']
    found = []
    for index in range(len(doc)):
        page = doc[index]
        width, height = page.get_size()
        textpage = page.get_textpage()
        outside = ''
        for char in range(textpage.count_chars()):
            left, bottom, right, top = textpage.get_charbox(char)
            if left < -TOLERANCE or bottom < -TOLERANCE or right > width + TOLERANCE or top > height + TOLERANCE:
                outside += textpage.get_text_range(char, 1)
        if outside.strip():
            errors.append(f'page {index + 1}: text leaves the page: {outside.strip()[:60]!r}')
        image = page.render(scale=300 / 72).to_pil()
        for code in zxingcpp.read_barcodes(image):
            found.append({'page': index + 1, 'format': code.format.name, 'text': code.text,
                          'symbology': code.symbology_identifier})
            print(f'  page {index + 1}: {code.format.name} {code.symbology_identifier} {code.text!r}')
        if index == 0 and pictures:
            page.render(scale=100 / 72).to_pil().save(pictures / f'{path.stem}.png')
    for code in expected:
        if not any(f['format'] == code['format'] and f['text'] == code['text']
                   and code.get('symbology', f['symbology']) == f['symbology'] for f in found):
            errors.append(f"barcode {code['format']} {code.get('symbology', '')} {code['text']!r} not read")
    print(f'  {len(doc)} pages, {len(found)} barcodes')
    return errors


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    folder = pathlib.Path(sys.argv[1])
    barcodes = json.loads(pathlib.Path(sys.argv[2]).read_text(encoding='utf-8'))
    pictures = pathlib.Path(sys.argv[3]) if len(sys.argv) > 3 else None
    if pictures:
        pictures.mkdir(parents=True, exist_ok=True)
    files = sorted(folder.glob('*.pdf'))
    if not files:
        print(f'pdf-check: no PDF in {folder}')
        return 1
    failed = 0
    for path in files:
        print(f'{path.name}')
        errors = check(path, barcodes.get(path.name, []), pictures)
        for error in errors:
            print(f'FAIL {path.name}: {error}')
        failed += 1 if errors else 0
    print(f'pdf-check: {len(files) - failed} of {len(files)} files opened, drawn and read as expected')
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
