# Guide

GMPDF has two halves. **Making** a PDF is GML only and works everywhere. **Reading** one, to show its pages in the game, uses PDFium, the
reader inside Chrome, and can be left out.

## Your first PDF

```gml
var _pdf = pdf_create({ title: "Character sheet", author: "My game" });
pdf_page(_pdf, "A5");
pdf_font(_pdf, "Times-Bold", 32);
pdf_text(_pdf, 40, 40, "Fennel");
pdf_save(_pdf, "sheet.pdf");
pdf_free(_pdf);
```

Places and sizes are in **points**: 72 are an inch, 28.35 are a centimetre. An A4 page is 595 x 842 points. The point 0, 0 is the upper
left corner and y grows downwards, as in GameMaker.

`pdf_save` writes into the save folder of the game. `pdf_to_buffer` gives you the same file as a buffer, to send it, or to offer it as a
download in a browser.

## Colours and shapes

What you set stays until you change it, on this page:

```gml
pdf_fill(_pdf, #35508f);                  // what is filled: shapes and letters. -1: nothing
pdf_stroke(_pdf, c_black, 2);             // the line around shapes, 2 points thick. -1: none
pdf_rectangle(_pdf, 40, 90, 200, 60, 8);  // with round corners
pdf_gradient(_pdf, 40, 0, 240, 0, [ #ffd479, #b8651b ]);
pdf_circle(_pdf, 140, 220, 40);
```

`pdf_path` takes a path as it stands in SVG files, so a drawing from a drawing program comes over by copying its `d="..."`:

```gml
pdf_path(_pdf, "M0 -5L5 0L0 5L-5 0Z", 210, 90, 3);   // at 210, 90, three times as large
```

`pdf_push` remembers all settings, `pdf_pop` brings them back. Between them you can move, turn, scale and cut:

```gml
pdf_push(_pdf);
pdf_move(_pdf, 300, 300);
pdf_turn(_pdf, 15);
pdf_clip(_pdf, -50, -50, 100, 100, 50);   // only what is inside this circle
// ... draw around 0, 0 ...
pdf_pop(_pdf);
```

## Texts

There are 14 fonts that every PDF reader has: `"Helvetica"`, `"Times-Roman"`, `"Courier"` and their bold and italic forms, `"Symbol"` and
`"ZapfDingbats"`. They need no file, but know only the letters of Western Europe.

For everything else give a font file, `.ttf` or `.otf` with TrueType curves. Only the letters you use go into the PDF:

```gml
var _lora = pdf_font_add(_pdf, "fonts/lora.ttf");
pdf_font(_pdf, _lora, 14);
pdf_align(_pdf, PDF_JUSTIFY, 1.4);
var _r = pdf_text_box(_pdf, 40, 60, 160, _story, 400);
if (_r.rest != "") pdf_text_box(_pdf, 220, 60, 160, _r.rest, 400);   // goes on in the second column
```

`pdf_text_width` and `pdf_text_height` measure before you write.

GMPDF sets letters one after another from left to right. Scripts that join or reorder their letters, such as Arabic, Hebrew or Hindi, don't
come out right. Look at the licence of a font before you put it into files that players get.

## Pictures

```gml
var _photo = pdf_image_surface(_pdf, application_surface, true);
pdf_image_draw(_pdf, _photo, 40, 40, 300);          // 300 points wide, as high as it has to be
var _icon = pdf_image_sprite(_pdf, spr_sword);
var _map  = pdf_image(_pdf, "map.jpg");             // JPEG and PNG files
```

A picture is in the file once, however often you draw it. JPEG files go in as they are. Sprites, surfaces and PNG files are packed without
loss, with their transparency. Sprites and surfaces need the graphics card, so call these functions in Draw or Create, not in a thread.

## Links and bookmarks

```gml
pdf_link(_pdf, 40, 500, 200, 20, "https://example.com");
pdf_link(_pdf, 40, 520, 200, 20, 3);                // page 3 of this file, also if it comes later
pdf_bookmark(_pdf, "The map");                      // the list at the side of a reader
```

## Showing a PDF

```gml
book = pdf_open("sheet.pdf");                       // or a buffer; a password if it needs one
page = pdf_book_sprite(book, 1, 900);               // page 1, 900 pixels wide
```

Ask for as many pixels as you show: draw the page again when the player zooms in, and it stays sharp. `pdf_book_surface` can use the same
surface again and again.

```gml
var _hits = pdf_book_search(book, "dragon");
for (var i = 0; i < array_length(_hits); i++) {
    // _hits[i].page, and _hits[i].boxes with [x, y, width, height] in points of that page
}
```

To draw a box over the page multiply it by `width of your picture / pdf_book_width(book, page)`.

`pdf_book_text`, `pdf_book_links` and `pdf_book_bookmarks` give the rest. Close the book with `pdf_close`.

### In browsers

PDFium is 5.6 MB there, about 2.5 MB packed as a server sends it. It isn't part of the start of the game: it is fetched when you call
`pdf_reader_start`. Until `pdf_reader_state()` says `"ready"`, `pdf_open` gives `undefined`.

```gml
pdf_reader_start();                                 // for example when the library of the game opens
// Step:
if (book == undefined && pdf_reader_state() == "ready") book = pdf_open("sheet.pdf");
```

On all other platforms the state is `"ready"` at once, so the same code works everywhere.

## Without the reader

If your game only makes PDFs, delete these from your project:

- the extension `GMPDF` (and `ExtensionCore`, if no other extension needs it),
- the scripts `GMPDF_reader`, `GMPDF_API` and `ExtensionCore_api`,
- the included files `pdfium/pdfium.js` and `pdfium/pdfium.wasm`.

That saves 4.5 to 16 MB per platform. To keep the reader but not in browsers, delete only the two included files: the state is then
`"missing"` there.

## Mistakes

Nothing here stops the game. A wrong call gives `false`, `-1`, `""`, `[]` or `undefined`, and `pdf_error()` says what was wrong, in words.
Files from outside may be damaged: `pdf_open` then gives `undefined`.
