# Every function

Written from the comments in the source by `tools/gen_api.py`. `name = value` is what you get when you leave that argument out.
The [guide](GUIDE.md) shows how they work together.

Places and sizes are in points (72 are an inch, 28.35 a centimetre) from the upper left corner of the page. Pages count from 1.

A wrong call never stops the game: the function returns `false`, `undefined`, `""` or `[]`, and `pdf_error` says why.

## Errors

### `pdf_error()`

Why the last call didn't work, or "" when nothing went wrong yet. Calling it clears it.

Returns `String`

## The document

### `pdf_create(info = {})`

Starts a new document. Add a page with pdf_page, draw on it, and write it with pdf_save or pdf_to_buffer.

- `info`: What PDF readers show about it: { title, author, subject, keywords, creator, date }, all texts but date, which is a GameMaker date-time. All can be left out.

Returns `Struct`: the document

### `pdf_page(doc, size = "A4", landscape = false)`

Adds a page and draws on it from now on. Colours, font and all other settings start afresh.

- `doc`: The document.
- `size`: "A3", "A4", "A5", "A6", "Letter", "Legal", "Tabloid", or your own [width, height] in points. "A4" when left out.
- `landscape`: Lay it on its side?

Returns `Real`: the number of the page, from 1, or 0

### `pdf_page_select(doc, page)`

Goes back to a page that is there already, for example to write "page 1 of 5" once you know how many there are.

- `doc`: The document.
- `page`: Its number, from 1.

Returns `Bool`: is there such a page?

### `pdf_pages(doc)`

How many pages the document has so far.

- `doc`: The document.

Returns `Real`

### `pdf_page_width(doc)`

The width of the page that is drawn on, in points.

- `doc`: The document.

Returns `Real`

### `pdf_page_height(doc)`

The height of the page that is drawn on, in points.

- `doc`: The document.

Returns `Real`

### `pdf_save(doc, file)`

Writes the document into a file. You can go on with it afterwards and save it again.

- `doc`: The document.
- `file`: The name of the file, such as "sheet.pdf". In browsers it goes into the storage of the game; use pdf_to_buffer to send it elsewhere.

Returns `Bool`: did it work?

### `pdf_to_buffer(doc)`

Writes the document into a new buffer, which is yours: delete it with buffer_delete.

- `doc`: The document.

Returns `Id.Buffer`: the buffer, exactly as long as the file, or -1

### `pdf_free(doc)`

Gives back the memory of a document: its pages, pictures and fonts. Don't use it afterwards.

- `doc`: The document.

Returns `Bool`: was it a document?

## Colours and lines

### `pdf_fill(doc, colour, alpha = 1)`

The colour of everything that is filled from now on: shapes and letters. It is black at the start of a page.

- `doc`: The document.
- `colour`: A colour of GameMaker, or -1: shapes aren't filled, only their outline is drawn.
- `alpha`: From 0, invisible, to 1.

Returns `Bool`

### `pdf_gradient(doc, x1, y1, x2, y2, colours, round = false)`

Fills with a gradient from now on, shapes and letters, until pdf_fill.

- `doc`: The document.
- `x1`: Where the first colour is.
- `y1`: Where the first colour is.
- `x2`: Where the last colour is.
- `y2`: Where the last colour is.
- `colours`: Two or more colours, spread evenly.
- `round`: Circles around the first place instead of straight stripes?

Returns `Bool`

### `pdf_stroke(doc, colour, width = 1, alpha = 1, dash = [])`

The line around shapes from now on. There is none at the start of a page.

- `doc`: The document.
- `colour`: A colour of GameMaker, or -1 for no line.
- `width`: How thick it is, in points.
- `alpha`: From 0, invisible, to 1.
- `dash`: Lengths of strokes and gaps, such as [6, 3]. Leave it out for a whole line.

Returns `Bool`

## Shapes

### `pdf_line(doc, x1, y1, x2, y2)`

Draws a line with the colour of pdf_stroke, or with the one of pdf_fill when there is no stroke.

- `doc`: The document.
- `x1`: The start.
- `y1`: The start.
- `x2`: The end.
- `y2`: The end.

Returns `Bool`

### `pdf_rectangle(doc, x, y, width, height, radius = 0)`

Draws a rectangle, with round corners if you like.

- `doc`: The document.
- `x`: Its left edge.
- `y`: Its upper edge.
- `width`: Its width.
- `height`: Its height.
- `radius`: How round the corners are.

Returns `Bool`

### `pdf_circle(doc, x, y, radius)`

Draws a circle.

- `doc`: The document.
- `x`: Its middle.
- `y`: Its middle.
- `radius`: Its radius.

Returns `Bool`

### `pdf_ellipse(doc, x, y, rx, ry)`

Draws an ellipse.

- `doc`: The document.
- `x`: Its middle.
- `y`: Its middle.
- `radius_x`: Half its width.
- `radius_y`: Half its height.

Returns `Bool`

### `pdf_polygon(doc, points, open = false)`

Draws a shape with corners.

- `doc`: The document.
- `points`: The corners, [x1, y1, x2, y2, ...].
- `open`: Leave the way back from the last corner to the first open? For lines with bends.

Returns `Bool`

### `pdf_path(doc, path, x = 0, y = 0, scale = 1)`

Draws any shape with curves, written as in SVG files: "M 0 0 C 10 0 20 10 20 20 Z". All commands of SVG work, so you can copy a drawing out of an SVG file.

- `doc`: The document.
- `path`: The path.
- `x`: Where its point 0, 0 goes.
- `y`: Where its point 0, 0 goes.
- `scale`: How many times larger.

Returns `Bool`

## Moving, turning, cutting

### `pdf_push(doc)`

Remembers the colours, the font, the place, the turn and the cut, until pdf_pop. As many times inside each other as you like.

- `doc`: The document.

Returns `Bool`

### `pdf_pop(doc)`

Goes back to what the last pdf_push remembered.

- `doc`: The document.

Returns `Bool`: was there one?

### `pdf_move(doc, x, y)`

Moves the point 0, 0: everything afterwards is drawn from there. Undo it with pdf_push and pdf_pop.

- `doc`: The document.
- `x`: How far to the right.
- `y`: How far down.

Returns `Bool`

### `pdf_turn(doc, angle)`

Turns everything that is drawn afterwards around the point 0, 0, against the clock, as GameMaker's angles.

- `doc`: The document.
- `angle`: In degrees.

Returns `Bool`

### `pdf_scale(doc, x, y = x)`

Makes everything that is drawn afterwards larger or smaller, seen from the point 0, 0.

- `doc`: The document.
- `x`: How many times wider.
- `y`: How many times higher. The same as x when left out.

Returns `Bool`

### `pdf_clip(doc, x, y, width, height, radius = 0)`

Shows only what is inside this rectangle, from now on. Undo it with pdf_push and pdf_pop. For a circle give half the width as radius.

- `doc`: The document.
- `x`: Its left edge.
- `y`: Its upper edge.
- `width`: Its width.
- `height`: Its height.
- `radius`: How round its corners are.

Returns `Bool`

### `pdf_clip_path(doc, path, x = 0, y = 0, scale = 1)`

Like pdf_clip, for any shape that pdf_path can draw.

- `doc`: The document.
- `path`: The path, as in SVG files.
- `x`: Where its point 0, 0 goes.
- `y`: Where its point 0, 0 goes.
- `scale`: How many times larger.

Returns `Bool`

## Texts

### `pdf_font_add(doc, font)`

Makes a font ready for pdf_font. Letters of a font file are put into the PDF, only the ones you use, so it looks the same everywhere.

- `doc`: The document.
- `font`: A .ttf or .otf file, a buffer with one, or one of the 14 fonts that every PDF reader has: "Helvetica", "Times-Roman", "Courier" (each also with "-Bold" and so on), "Symbol", "ZapfDingbats". Those need no file, but only know Western European letters.

Returns `Real`: the number of the font, or -1

### `pdf_font(doc, font, size)`

The font and the size of the texts from now on. It is Helvetica in size 12 at the start of a page.

- `doc`: The document.
- `font`: A number of pdf_font_add, or directly the name of one of the 14 fonts, such as "Times-Bold".
- `size`: The size in points.

Returns `Bool`

### `pdf_align(doc, align, line = 1.25, spacing = 0)`

How texts stand from now on.

- `doc`: The document.
- `align`: fa_left, fa_center, fa_right, or PDF_JUSTIFY for texts in a box with both edges straight.
- `line`: The distance of the lines, as a multiple of the size of the font. 1.25 when left out.
- `spacing`: More room between the letters, in points.

Returns `Bool`

### `pdf_text(doc, x, y, text, angle = 0)`

Writes a text. A new line starts at every "\n".

- `doc`: The document.
- `x`: The left edge of the text, its middle or its right edge, as pdf_align says.
- `y`: The upper edge of the first line.
- `text`: The text.
- `angle`: Turned around x, y by this many degrees, against the clock.

Returns `Bool`

### `pdf_text_box(doc, x, y, width, text, height = infinity)`

Writes a text into a column: lines are broken between words.

- `doc`: The document.
- `x`: The left edge of the column.
- `y`: Its upper edge.
- `width`: Its width.
- `text`: The text. "\n" starts a new paragraph.
- `height`: How high it may get. What doesn't fit comes back as "rest", for the next column or page.

Returns `Struct`: { height, lines, rest }: the height that was used, how many lines, and the text that is left, or undefined

### `pdf_text_width(doc, text)`

How wide a text is in the font of now. Of several lines the widest counts.

- `doc`: The document.
- `text`: The text.

Returns `Real`: in points

### `pdf_text_height(doc, width, text)`

How high pdf_text_box would be, without writing anything.

- `doc`: The document.
- `width`: The width of the column.
- `text`: The text.

Returns `Real`: in points

## Pictures

### `pdf_image(doc, file)`

Makes a picture ready for pdf_image_draw. JPEG files go into the PDF as they are, without any loss.

- `doc`: The document.
- `file`: A .jpg or .png file, or a buffer with one.

Returns `Real`: the number of the picture, or -1

### `pdf_image_sprite(doc, sprite, subimage = 0)`

Makes a picture of a sprite, with its transparency. Call it where drawing is allowed, such as the Draw event or Create.

- `doc`: The document.
- `sprite`: The sprite.
- `subimage`: Which picture of it.

Returns `Real`: the number of the picture, or -1

### `pdf_image_surface(doc, surface, opaque = false)`

Makes a picture of a surface, with its transparency: a drawn map, a portrait, or application_surface for a screenshot.

- `doc`: The document.
- `surface`: The surface.
- `opaque`: Leave the transparency out? Good for application_surface.

Returns `Real`: the number of the picture, or -1

### `pdf_image_draw(doc, image, x, y, width = 0, height = 0, angle = 0, alpha = 1)`

Draws a picture. The same picture can be drawn many times and is in the file only once.

- `doc`: The document.
- `image`: A number of pdf_image, pdf_image_sprite or pdf_image_surface.
- `x`: Its left edge.
- `y`: Its upper edge.
- `width`: Its width in points. Left out or 0: as the height asks for, or one point for each pixel.
- `height`: Its height in points. Left out or 0: as the width asks for.
- `angle`: Turned around its middle, in degrees, against the clock.
- `alpha`: From 0, invisible, to 1.

Returns `Bool`

### `pdf_image_width(doc, image)`

The width of a picture in pixels.

- `doc`: The document.
- `image`: Its number.

Returns `Real`

### `pdf_image_height(doc, image)`

The height of a picture in pixels.

- `doc`: The document.
- `image`: Its number.

Returns `Real`

## Links and bookmarks

### `pdf_link(doc, x, y, width, height, target)`

Makes a place of the page clickable. It draws nothing.

- `doc`: The document.
- `x`: Its left edge.
- `y`: Its upper edge.
- `width`: Its width.
- `height`: Its height.
- `target`: A web address, such as "https://...", or the number of a page of this document, also of one that comes later.

Returns `Bool`

### `pdf_bookmark(doc, title, level = 0, y = 0)`

Adds a line to the table of contents that PDF readers show at the side. It leads to the page of now.

- `doc`: The document.
- `title`: The words.
- `level`: 0 for a chapter, 1 for a part of the chapter before, and so on.
- `y`: How far down the page.

Returns `Bool`

## Opening a PDF

### `pdf_reader_start(folder = "pdfium")`

Gets the reader ready. Only browsers need a moment for it: they fetch PDFium (2.7 MB packed), so call this when a book may soon be opened. Everywhere else it is ready at once.

- `folder`: The folder of the included files with pdfium.js and pdfium.wasm, or its address on the web. "pdfium" when left out.

Returns `String`: what pdf_reader_state gives

### `pdf_reader_state()`

Can PDF files be opened now? "ready": yes. "off": call pdf_reader_start first (browsers only). "loading": wait. "missing": this game has no reader, for example because its library was left out.

Returns `String`

### `pdf_open(file, password = "")`

Opens a PDF file to show it. Close it with pdf_close when you are done.

- `file`: The name of the file, or a buffer with it.
- `password`: For files that need one.

Returns `Struct`: the book, or undefined: see pdf_error

### `pdf_close(book)`

Closes a file that pdf_open opened, and frees its memory. Sprites made from it stay.

- `book`: The book.

Returns `Bool`: was it open?

### `pdf_book_pages(book)`

How many pages the book has.

- `book`: The book.

Returns `Real`

### `pdf_book_width(book, page)`

The width of a page in points, as it is seen (pages can be turned).

- `book`: The book.
- `page`: Its number, from 1.

Returns `Real`

### `pdf_book_height(book, page)`

The height of a page in points, as it is seen.

- `book`: The book.
- `page`: Its number, from 1.

Returns `Real`

### `pdf_book_info(book)`

What the file says about itself.

- `book`: The book.

Returns `Struct`: { title, author, subject, keywords, creator, producer }, all texts; "" for what isn't there

## Pages as pictures

### `pdf_book_buffer(book, page, width, height = 0, paper = c_white)`

Draws a page into a new buffer: 4 bytes for each pixel (red, green, blue, 255), row by row. For work without a screen; pdf_book_sprite and pdf_book_surface are easier.

- `book`: The book.
- `page`: Its number, from 1.
- `width`: The width in pixels. 0: from the height.
- `height`: The height in pixels. 0 or left out: from the width, so that nothing is stretched.
- `paper`: The colour behind the page, white when left out.

Returns `Id.Buffer`: a buffer that you delete, or -1

### `pdf_book_surface(book, page, width, height = 0, paper = c_white, surface = -1)`

Draws a page onto a surface. As sharp as you ask for: a page 2000 pixels wide shows letters that a page 600 pixels wide can't.

- `book`: The book.
- `page`: Its number, from 1.
- `width`: The width in pixels. 0: from the height.
- `height`: The height in pixels. 0 or left out: from the width.
- `paper`: The colour behind the page, white when left out.
- `surface`: A surface to use again. It is made new when it is gone or has another size.

Returns `Id.Surface`: a surface that you free, or -1

### `pdf_book_sprite(book, page, width, height = 0, paper = c_white, xorigin = 0, yorigin = 0)`

Draws a page into a new sprite, which stays when a surface would be lost.

- `book`: The book.
- `page`: Its number, from 1.
- `width`: The width in pixels. 0: from the height.
- `height`: The height in pixels. 0 or left out: from the width.
- `paper`: The colour behind the page, white when left out.
- `xorigin`: The origin of the sprite.
- `yorigin`: The origin of the sprite.

Returns `Asset.GMSprite`: a sprite that you delete, or -1

## Texts, search and links of a page

### `pdf_book_text(book, page)`

The text of a page, with line breaks, in the order of the file. "" for pages that are only a picture.

- `book`: The book.
- `page`: Its number, from 1.

Returns `String`

### `pdf_book_search(book, words, from = 1, to = undefined, exact = false, whole = false)`

Finds words. Search page by page in a long book, so that the game doesn't stop.

- `book`: The book.
- `words`: What to look for.
- `from`: The first page, 1 when left out.
- `to`: The last page, the last one of the book when left out.
- `exact`: Do capital letters count?
- `whole`: Whole words only?

Returns `Array<Struct>`: for each hit { page, x, y, width, height, boxes }: the place of its first box in points, and all boxes as [x, y, width, height] (more than one when it goes over a line's end)

### `pdf_book_links(book, page)`

The places of a page that lead somewhere.

- `book`: The book.
- `page`: Its number, from 1.

Returns `Array<Struct>`: { x, y, width, height, page, url }: page is 0 for a link to the web, url is "" for a link inside the book

### `pdf_book_bookmarks(book)`

The table of contents that readers show beside the pages.

- `book`: The book.

Returns `Array<Struct>`: { title, page, level } in order; level 0 is a chapter, 1 a part of it, and so on; page is 0 when it leads nowhere
