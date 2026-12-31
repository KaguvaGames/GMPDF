"""Prints the table of GMPDF_metrics.gml from Adobe's font metrics of the 14 fonts (.afm files):  python make_metrics.py <folder>
Each font is one text: 3 hexadecimal digits for each of the codes 32 to 255 of Windows-1252 (Symbol and ZapfDingbats: of their own order)."""
import re, sys
from pathlib import Path
def width_of(folder, font):
    by_name, by_code = {}, {}
    for line in (Path(folder) / (font + '.afm')).read_text(encoding='latin-1').splitlines():
        m = re.match(r'C (-?\d+) ; WX (\d+) ; N (\S+)', line)
        if m: by_name[m[3]] = int(m[2]); by_code[int(m[1])] = int(m[2])
    return by_name, by_code
def glyph_name(c):
    """The name Adobe gives to a letter of Windows-1252"""
    import unicodedata
    special = {0x20: 'space', 0xa0: 'space', 0x27: 'quotesingle', 0x60: 'grave', 0xad: 'hyphen', 0x20ac: 'Euro', 0x201a: 'quotesinglbase', 0x192: 'florin', 0x201e: 'quotedblbase', 0x2026: 'ellipsis',
        0x2020: 'dagger', 0x2021: 'daggerdbl', 0x2c6: 'circumflex', 0x2030: 'perthousand', 0x2039: 'guilsinglleft', 0x152: 'OE', 0x2018: 'quoteleft', 0x2019: 'quoteright', 0x201c: 'quotedblleft', 0x201d: 'quotedblright',
        0x2022: 'bullet', 0x2013: 'endash', 0x2014: 'emdash', 0x2dc: 'tilde', 0x2122: 'trademark', 0x203a: 'guilsinglright', 0x153: 'oe', 0xa1: 'exclamdown', 0xa2: 'cent', 0xa3: 'sterling', 0xa4: 'currency', 0xa5: 'yen',
        0xa6: 'brokenbar', 0xa7: 'section', 0xa8: 'dieresis', 0xa9: 'copyright', 0xaa: 'ordfeminine', 0xab: 'guillemotleft', 0xac: 'logicalnot', 0xae: 'registered', 0xaf: 'macron', 0xb0: 'degree', 0xb1: 'plusminus',
        0xb2: 'twosuperior', 0xb3: 'threesuperior', 0xb4: 'acute', 0xb5: 'mu', 0xb6: 'paragraph', 0xb7: 'periodcentered', 0xb8: 'cedilla', 0xb9: 'onesuperior', 0xba: 'ordmasculine', 0xbb: 'guillemotright', 0xbc: 'onequarter',
        0xbd: 'onehalf', 0xbe: 'threequarters', 0xbf: 'questiondown', 0xc6: 'AE', 0xd0: 'Eth', 0xd7: 'multiply', 0xd8: 'Oslash', 0xde: 'Thorn', 0xdf: 'germandbls', 0xe6: 'ae', 0xf0: 'eth', 0xf7: 'divide', 0xf8: 'oslash', 0xfe: 'thorn',
        0x24: 'dollar', 0x2d: 'hyphen'}
    ascii_names = dict(zip('!"#%&()*+,./0123456789:;<=>?@[\\]^_{|}~', 'exclam quotedbl numbersign percent ampersand parenleft parenright asterisk plus comma period slash zero one two three four five six seven eight nine colon semicolon less equal greater question at bracketleft backslash bracketright asciicircum underscore braceleft bar braceright asciitilde'.split()))
    if ord(c) in special: return special[ord(c)]
    if c in ascii_names: return ascii_names[c]
    d = unicodedata.normalize('NFD', c)
    return d[0] + {'': '', '\u0300': 'grave', '\u0301': 'acute', '\u0302': 'circumflex', '\u0303': 'tilde', '\u0308': 'dieresis', '\u030a': 'ring', '\u0327': 'cedilla', '\u030c': 'caron'}[d[1:]]
def table(folder, font):
    by_name, by_code = width_of(folder, font); out = ''
    for i in range(32, 256):
        if font in ('Symbol', 'ZapfDingbats'): w = by_code.get(i, 0)
        else:
            c = bytes([i]).decode('cp1252', 'ignore'); w = by_name.get(glyph_name(c), 0) if c and i != 127 else by_name['bullet'] # codes without a letter show as a bullet
        out += '%03x' % w
    return out
if __name__ == '__main__':
    for f in ('Helvetica', 'Helvetica-Bold', 'Times-Roman', 'Times-Bold', 'Times-Italic', 'Times-BoldItalic', 'Symbol', 'ZapfDingbats'): print('\t\t"%s": "%s",' % (f, table(sys.argv[1], f)))
