// Рамка и основная надпись для чертежей. Разметка перенесена из studing-practice.
#let _border = 0.5mm
#let _thin = 0.3mm
#let _left = 20mm
#let _right = 5mm
#let _top = 5mm
#let _bottom = 5mm
#let _stamp-height = 55mm
#let _stamp-width = 185mm
#let _code-width = 70mm
#let _code-height = 14mm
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
  width: _code-width, height: _code-height, stroke: _border,
  align(center + horizon, text(font: _font, size: 16pt, doc-code)),
))

// Draw a grid inside the frame, leaving the two inscription areas clear.
#let _draw-grid(width, height, step, stroke) = {
  let (step-x, step-y) = step
  let frame-right = width - _right
  let frame-bottom = height - _bottom
  let stamp-left = frame-right - _stamp-width
  let stamp-top = frame-bottom - _stamp-height
  let columns = int(calc.ceil((frame-right - _left) / step-x))
  let rows = int(calc.ceil((frame-bottom - _top) / step-y))

  assert(columns + rows <= 5000, message: "Слишком мелкий шаг сетки")

  for i in range(1, columns) {
    let x = _left + i * step-x
    let y1 = if x <= _left + _code-width { _top + _code-height } else { _top }
    let y2 = if x >= stamp-left { stamp-top } else { frame-bottom }
    if y1 < y2 {
      place(top + left, line(start: (x, y1), end: (x, y2), stroke: stroke))
    }
  }

  for i in range(1, rows) {
    let y = _top + i * step-y
    let x1 = if y <= _top + _code-height { _left + _code-width } else { _left }
    let x2 = if y >= stamp-top { stamp-left } else { frame-right }
    if x1 < x2 {
      place(top + left, line(start: (x1, y), end: (x2, y), stroke: stroke))
    }
  }
}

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
  grid: false,
  grid-step: 10mm,
  grid-stroke: 0.25mm,
  body,
) = {
  assert(paper in ("a0", "a1", "a2", "a3", "a4"), message: "Формат чертежа: a0–a4")
  assert(
    paper != "a4" or not flipped,
    message: "По СТП формат A4 располагают только вертикально",
  )
  assert(
    type(sheet) == int and type(sheets) == int and sheet >= 1 and sheet <= sheets,
    message: "Номера листа и комплекта должны быть целыми, 1 ≤ sheet ≤ sheets",
  )
  assert(type(grid) == bool, message: "grid должен быть true или false")
  let step = if type(grid-step) == length { (grid-step, grid-step) } else { grid-step }
  assert(
    type(step) == array and step.len() == 2
      and type(step.at(0)) == length and type(step.at(1)) == length
      and step.at(0) > 0mm and step.at(1) > 0mm,
    message: "grid-step: положительная длина или пара положительных длин",
  )
  assert(
    type(grid-stroke) == length and grid-stroke > 0mm,
    message: "grid-stroke: положительная толщина линии",
  )

  let background = context {
    let (width, height) = if page.flipped {
      (page.height, page.width)
    } else {
      (page.width, page.height)
    }
    if grid {
      _draw-grid(width, height, step, grid-stroke)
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
