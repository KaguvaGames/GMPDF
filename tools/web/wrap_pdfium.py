"""Puts PDFium's web build into the project: wrap_pdfium.py <folder with pdfium.js and pdfium.wasm>

The script is put inside one function, so that its thousands of names don't mix with the game's. Nothing else is changed."""
import shutil, sys
from pathlib import Path

src, out = Path(sys.argv[1]), Path(__file__).resolve().parents[2] / 'source/GMPDF_gml/datafiles/pdfium'
out.mkdir(parents=True, exist_ok=True)
code = (src / 'pdfium.js').read_text(encoding='utf-8')
head = "// PDFium for the web (BSD-3-Clause and Apache-2.0, see LICENSE-THIRD-PARTY), wrapped in one function for GMPDF\n"
(out / 'pdfium.js').write_text(head + 'window.GMPDF_pdfium=function(Module){' + code + '\n};\n', encoding='utf-8', newline='\n')
shutil.copyfile(src / 'pdfium.wasm', out / 'pdfium.wasm')
print('done:', out)
