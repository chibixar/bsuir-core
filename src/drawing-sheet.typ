// Рамка и основная надпись для чертежей. Разметка перенесена из studing-practice.
#let _border = 0.5mm
#let _thin = 0.3mm
#let _left = 20mm
#let _right = 5mm
#let _top = 5mm
#let _bottom = 10mm
#let _stamp-height = 55mm
#let _font = "GOST type A"

#let _title-block(title, doc-code, author, reviewer, group, sheet, sheets) = {
  set text(font: _font, size: 11pt, hyphenate: false)
  set par(first-line-indent: 0pt, justify: false, leading: 0.25em)
  table(
    columns: (7mm, 10mm, 23mm, 15mm, 10mm, 70mm, 5mm, 5mm, 5mm, 5mm, 12mm, 18mm),
    rows: (5mm,) * 11,
    align: center + horizon,
    inset: (x: 0.6mm, y: 0mm),
    stroke: _border,
    table.cell(x: 5, y: 0, colspan: 7, rowspan: 3, text(size: 16pt, doc-code)),
    table.cell(x: 5, y: 3, rowspan: 5, text(size: 12pt, title)),
    table.cell(x: 5, y: 8, rowspan: 3)[],
    table.cell(x: 6, y: 3, colspan: 3)[Лит.],
    ..range(6, 9).map(x => table.cell(x: x, y: 4, rowspan: 3)[]),
    table.cell(x: 9, y: 3, colspan: 2)[Масса],
    table.cell(x: 9, y: 4, colspan: 2, rowspan: 3)[],
    table.cell(x: 11, y: 3)[Масштаб],
    table.cell(x: 11, y: 4, rowspan: 3)[],
    table.cell(x: 6, y: 7, colspan: 4)[Лист #sheet],
    table.cell(x: 10, y: 7, colspan: 2)[Листов #sheets],
    table.cell(x: 6, y: 8, colspan: 6, rowspan: 3, text(size: 14pt, group)),
    table.cell(x: 0, y: 4)[#text(size: 9pt)[Изм.]],
    table.cell(x: 1, y: 4)[#text(size: 9pt)[Лист]],
    table.cell(x: 2, y: 4)[#text(size: 9pt)[№ докум.]],
    table.cell(x: 3, y: 4)[#text(size: 9pt)[Подпись]],
    table.cell(x: 4, y: 4)[#text(size: 9pt)[Дата]],
    table.cell(x: 0, y: 5, colspan: 2)[Разраб.],
    table.cell(x: 0, y: 6, colspan: 2)[Пров.],
    table.cell(x: 2, y: 5, author),
    table.cell(x: 2, y: 6, reviewer),
    ..range(7, 11).map(y => table.cell(x: 0, y: y, colspan: 2)[]),
    ..range(1, 4).map(y => table.hline(y: y, end: 5, stroke: _thin)),
    ..range(6, 11).map(y => table.hline(y: y, end: 5, stroke: _thin)),
  )
}

#let _code-block(doc-code) = rotate(180deg, block(
  width: 70mm, height: 14mm, stroke: _border,
  align(center + horizon, text(font: _font, size: 16pt, doc-code)),
))

// Для листов A0–A4. Поля содержимого учитывают обе надписи.
#let drawing-sheet(
  paper: "a4",
  flipped: false,
  title: [],
  doc-code: [],
  author: [],
  reviewer: [],
  group: [],
  sheet: 1,
  sheets: 1,
  body,
) = {
  assert(paper in ("a0", "a1", "a2", "a3", "a4"), message: "Формат чертежа: a0–a4")
  assert(sheet >= 1 and sheet <= sheets, message: "Номер листа вне диапазона")
  let background = context {
    let (width, height) = if page.flipped {
      (page.height, page.width)
    } else {
      (page.width, page.height)
    }
    place(top + left, dx: _left, dy: _top, rect(
      width: width - _left - _right,
      height: height - _top - _bottom,
      stroke: _border,
    ))
    place(top + left, dx: _left, dy: _top, _code-block(doc-code))
    place(bottom + right, dx: -_right, dy: -_bottom,
      _title-block(title, doc-code, author, reviewer, group, sheet, sheets))
  }
  set page(
    paper: paper, flipped: flipped,
    margin: (left: _left + 5mm, right: _right + 5mm, top: _top + 20mm, bottom: _bottom + _stamp-height + 5mm),
    background: background,
    header: none, footer: none, numbering: none,
  )
  body
}
