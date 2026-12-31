# GMPDF

PDF files for GameMaker: your game makes them, and shows them. Every function starts with `pdf_`.

![The demo: a wizard's press prints the book of its hero](docs/demo.jpg)

[Watch the film](docs/gmpdf.mp4): a game takes a photo of its hero, prints a book about him, opens it, turns the pages and searches in it. Every page in the picture is a page of a real PDF.

- **Make:** pages of any size, texts in your own fonts, columns with straight edges, shapes, colour gradients, drawings from SVG files, sprites, surfaces, screenshots, links and bookmarks.
- **Show:** any PDF as sprites or surfaces, page by page, as sharp as you want. Search for words, read the text, follow links and bookmarks. Files with a password too.
- **Small files.** Only the letters that you use go into the file, and a picture only once.
- **Making is GML only.** No extension, no size to pay for. If you don't show PDFs, leave the reader out.
- **The same pages on every platform:** what stands on a page is the same, byte for byte, in Windows, on a phone and in a browser. Only the packing differs: a file made in a browser is about 3% larger.

```gml
// a diploma for the player
var _pdf = pdf_create({ title: "Diploma" });
pdf_page(_pdf, "A4", true);
pdf_align(_pdf, fa_center);
pdf_font(_pdf, "Times-Bold", 48);
pdf_text(_pdf, 421, 200, player_name);
pdf_image_draw(_pdf, pdf_image_sprite(_pdf, spr_medal), 371, 300, 100);
pdf_save(_pdf, "diploma.pdf");
pdf_free(_pdf);

// and on the screen
book = pdf_open("diploma.pdf");
page = pdf_book_sprite(book, 1, 1200);
```

**Start here:** [the guide](docs/GUIDE.md). All functions: [docs/API.md](docs/API.md).

## Before and now

| | Without | With GMPDF |
|---|---|---|
| A character sheet or certificate to print | `screen_save`: a picture, blurred on paper, no text to select | a real page with sharp letters. The certificate of the demo has 9.4 KB |
| The manual or a rule book in the game | each page as a picture in the game, made again after each change | the PDF itself, with search and links |
| A long report or a story of the player | a text file | columns, titles, pictures and a list of chapters |

**Better with something else:** to hand over a picture, `screen_save` is enough. For a PDF of thousands of pages, make it on a server.

## Platforms

| | Making | Showing | Adds to your game when you show PDFs |
|---|---|---|---|
| Windows | yes | yes | 7.9 MB |
| macOS | yes | yes | 15.7 MB, for both kinds of Mac |
| Linux | yes | yes | 8.3 MB |
| HTML5 | yes | yes | 5.6 MB, about 2.5 MB packed; fetched only when you ask for it |
| Android | yes | yes | 4.5 to 8.3 MB for each kind of processor |
| iOS | yes | yes, from iOS 17 | 7.2 MB |

GameMaker LTS 2026 (tested with runtime 2024.14.4). GX.games and consoles: not tried; the reader isn't there.

## What it can't do

- Change an existing PDF, fill in its forms, or sign it.
- Arabic, Hebrew, Hindi and other scripts that join or turn their letters: they don't come out right in PDFs that you make. In PDFs that you show they do.
- Fonts with PostScript curves (most `.otf` files). Fonts with TrueType curves work.
- Print. The file opens in the system's own reader, and that one prints.

## Tested

The self-test makes files and opens them again with PDFium, which knows nothing of the writer: colours, places, texts and links have to be right. It also opens files from two other programs, damaged ones and one with a password.

| Platform | Passed | Failed |
|---|---|---|
| Windows | 261 | 0 |
| macOS (Apple M1) | 261 | 0 |
| Linux (Ubuntu, in a virtual machine) | 261 | 0 |
| HTML5 (Edge, no window) | 262 | 0 |
| Android 15 (emulator, 64-bit ARM) | 261 | 0 |
| iOS (simulator) | 261 | 0 |
| A real iPhone 13 | 261 | 0 |
| A real Pixel 9 | 261 | 0 |

## Never tried

- The demo by hand on a real phone: on the iPhone 13 and the Pixel 9 only the self-test ran, once on each.
- Files made here in every reader there is. They were opened with PDFium (the one in Chrome and Edge) only, not with Adobe's reader or on real paper.
- Opera GX, Firefox, Safari, consoles.

## Speed

A document with 20 pages full of text, straight at both edges, in a font from a file. Measured once with other programs running, so only a rough idea. All without GameMaker's compiler (YYC), which wasn't measured.

| | Windows PC | Mac mini M1 | Edge on the same PC | iPhone 13 | Pixel 9 |
|---|---|---|---|---|---|
| Open a font file | 0.7 ms | 0.3 ms | 10 ms | 0.4 ms | 7 ms |
| Set one full page | 34 ms | 17 ms | 18 ms | 16 ms | 21 ms |
| Make the file of 20 pages (36 KB) | 13 ms | 5 ms | 83 ms | 6 ms | 8 ms |
| Open it | 0.1 ms | 0.1 ms | 0.1 ms | 0.1 ms | 0.7 ms |
| Show a page, 1000 pixels wide | 12 ms | 4 ms | 21 ms | 5 ms | 7 ms |
| Search all 20 pages (800 hits) | 105 ms | 36 ms | 136 ms | 37 ms | 54 ms |

Setting a full page of text takes one to two frames. For long documents make one page in each step.

## What else there is

Checked in December 2026.

- YoYo Games has nothing for PDF files among its public repositories.
- On phones and in browsers you can also open a PDF outside the game, with `url_open`. That needs none of this.

## Support

GMPDF is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

Free for any purpose, also in games you sell, with one line in the credits:

> Uses GMPDF by Kaguva

See [LICENSE](LICENSE). The reader is [PDFium](https://pdfium.googlesource.com/pdfium/) (BSD and Apache licences), in the builds of [pdfium-binaries](https://github.com/bblanchon/pdfium-binaries), which are not Google's own. Give the notices in [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) with your game as well, and [licenses/rust-library.txt](licenses/rust-library.txt) with the reader.
