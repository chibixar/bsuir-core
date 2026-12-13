// Рамка и основная надпись для чертежей. Разметка перенесена из studing-practice.
#import "common.typ": config
#import "i18n.typ": languages, tr-in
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
#let _font = "Arial"

// Подписи штампа берутся из словаря языка (`i18n.typ`).
#let _title-block(title, doc-code, author, reviewer, group, sheet, sheets, lit, font, lang) = {
  let t(key) = tr-in(lang, key)
  // Белорусские подписи длиннее русских: в узких графах их кегль уменьшен.
  let fit(body) = if lang == "ru" { body } else { text(size: 9pt, body) }
  set text(font: font, size: 11pt, hyphenate: false)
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
    table.cell(x: 6, y: 3, colspan: 3)[#t("stamp-lit")],
    table.cell(x: 6, y: 4, rowspan: 3)[#lit],
    ..range(7, 9).map(x => table.cell(x: x, y: 4, rowspan: 3)[]),
    table.cell(x: 9, y: 3, colspan: 2)[#t("stamp-mass")],
    table.cell(x: 9, y: 4, colspan: 2, rowspan: 3)[],
    table.cell(x: 11, y: 3)[#text(size: 9pt)[#t("stamp-scale")]],
    table.cell(x: 11, y: 4, rowspan: 3)[],
    table.cell(x: 6, y: 7, colspan: 4)[#fit[#t("stamp-sheet") #sheet]],
    table.cell(x: 10, y: 7, colspan: 2)[#fit[#t("stamp-sheets") #sheets]],
    table.cell(x: 6, y: 8, colspan: 6, rowspan: 3, text(size: 14pt, group)),
    table.cell(x: 0, y: 4)[#text(size: 8pt)[#t("stamp-change")]],
    table.cell(x: 1, y: 4)[#text(size: 8pt)[#t("stamp-sheet-col")]],
    table.cell(x: 2, y: 4)[#text(size: 8pt)[#t("stamp-doc-no")]],
    table.cell(x: 3, y: 4)[#text(size: 8pt)[#t("stamp-signature")]],
    table.cell(x: 4, y: 4)[#text(size: 8pt)[#t("stamp-date")]],
    table.cell(x: 0, y: 5, colspan: 2)[#fit(t("stamp-author"))],
    table.cell(x: 0, y: 6, colspan: 2)[#fit(t("stamp-reviewer"))],
    table.cell(x: 2, y: 5, author),
    table.cell(x: 2, y: 6, reviewer),
    ..range(7, 11).map(y => table.cell(x: 0, y: y, colspan: 2)[]),
    ..range(1, 4).map(y => table.hline(y: y, end: 5, stroke: _thin)),
    ..range(6, 11).map(y => table.hline(y: y, end: 5, stroke: _thin)),
  )
}

#let _code-block(doc-code, font) = rotate(180deg, block(
  width: _code-width, height: _code-height, stroke: _border,
  align(center + horizon, text(font: font, size: 16pt, doc-code)),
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

// Zone axes follow СТП 3.17.3, figure 3.45; they do not draw lines across the field.
// When subrows is false, top and left axes are separated at the corner with outward ticks.
#let _draw-zones(width, height, step, stroke, font, label-size, subrows: true, row-align: "tick", cols: auto, rows: auto) = {
  let (column-width, row-height) = step
  let x-axis = _left + 10mm
  let x0 = if subrows { x-axis } else { _left + 15mm }
  let y-axis = if subrows { _top + 25mm } else { _top + 22mm }
  let y0 = if subrows { y-axis } else { _top + 27mm }
  let right-margin = if subrows { 13mm } else { 5mm }
  let right-limit = width - _right - right-margin
  let bottom-limit = height - _bottom - _stamp-height - 5mm
  let right = if cols != auto {
    assert(type(cols) == int and cols >= 1, message: "grid-cols: auto или целое >= 1")
    let target = x0 + cols * column-width
    assert(target <= right-limit + 0.1mm, message: "grid-cols выходит за пределы поля чертежа")
    target
  } else {
    let raw-columns = int(calc.ceil((right-limit - x0) / column-width))
    let column-remainder = right-limit - x0 - (raw-columns - 1) * column-width
    if raw-columns > 1 and column-remainder < 5mm {
      x0 + (raw-columns - 1) * column-width
    } else { right-limit }
  }
  let bottom = if rows != auto {
    assert(type(rows) == int and rows >= 1, message: "grid-rows: auto или целое >= 1")
    let target = y0 + rows * row-height
    assert(target <= bottom-limit + 0.1mm, message: "grid-rows выходит за пределы поля чертежа")
    target
  } else {
    let raw-rows = int(calc.ceil((bottom-limit - y0) / row-height))
    let row-remainder = bottom-limit - y0 - (raw-rows - 1) * row-height
    if raw-rows > 1 and row-remainder < 5mm {
      y0 + (raw-rows - 1) * row-height
    } else { bottom-limit }
  }
  let columns = if cols != auto { cols } else { int(calc.ceil((right - x0) / column-width)) }
  let rows = if rows != auto { rows } else { int(calc.ceil((bottom - y0) / row-height)) }
  let letters = ("A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M", "N", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z")
  assert(columns <= 99, message: "Слишком много колонок зон: выберите больший шаг")
  assert(rows <= letters.len(), message: "Слишком много рядов зон: выберите больший шаг")

  let mark-label(x, y, w, h, body) = place(
    top + left, dx: x, dy: y,
    box(width: w, height: h, align(center + horizon, text(font: font, size: label-size, body))),
  )
  let mark-line(a, b, s: stroke) = place(top + left, line(start: a, end: b, stroke: s))
  let axis-stroke = if subrows { stroke } else { 1.2mm }
  let tick-stroke = if subrows { stroke } else { _thin }
  let tick-in = if subrows { 1mm } else { 0mm }
  let tick-out = if subrows { 1mm } else { 2.5mm }

  let axis-pad = if subrows { 0mm } else { tick-stroke / 2 }
  mark-line((x0 - axis-pad, y-axis), (right + axis-pad, y-axis), s: axis-stroke)
  mark-line((x-axis, y0 - axis-pad), (x-axis, bottom + axis-pad), s: axis-stroke)
  if subrows {
    mark-line((right, y0), (right, bottom), s: axis-stroke)
  }

  for i in range(columns) {
    let x = x0 + i * column-width
    let end = calc.min(x + column-width, right)
    let number = if i + 1 < 10 { "0" + str(i + 1) } else { str(i + 1) }
    mark-line((x, y-axis - tick-out), (x, y-axis + tick-in), s: tick-stroke)
    mark-label(x, y-axis - 7mm, end - x, 5mm, number)
  }
  mark-line((right, y-axis - tick-out), (right, y-axis + tick-in), s: tick-stroke)

  for i in range(rows) {
    let y = y0 + i * row-height
    let end = calc.min(y + row-height, bottom)
    let label = letters.at(i)
    mark-line((x-axis - tick-out, y), (x-axis + tick-in, y), s: tick-stroke)
    if row-align == "center" {
      mark-label(x-axis - 7mm, y, 5mm, end - y, label)
    } else {
      mark-label(x-axis - 7mm, y - 2.5mm, 5mm, 5mm, label)
    }
    if subrows {
      if row-align == "center" {
        mark-label(right + 1mm, y, 4mm, end - y, label)
      } else {
        mark-label(right + 1mm, y - 2.5mm, 4mm, 5mm, label)
      }
      for j in range(4) {
        let sub-y = y + row-height * j / 4
        if sub-y < bottom {
          mark-line((right - 1mm, sub-y), (right + 1mm, sub-y), s: tick-stroke)
          mark-label(right + 5mm, sub-y - 2.5mm, 4mm, 5mm, str(j))
        }
      }
    }
  }
  mark-line((x-axis - tick-out, bottom), (x-axis + tick-in, bottom), s: tick-stroke)
  if subrows {
    mark-line((right - 1mm, bottom), (right + 1mm, bottom), s: tick-stroke)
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
  lit: [],
  grid: false,
  grid-step: auto,
  grid-cols: auto,
  grid-rows: auto,
  grid-stroke: auto,
  grid-subrows: true,
  grid-row-align: "tick",
  grid-origin-align: false,
  font: _font,
  grid-label-size: 11pt,
  // Язык подписей штампа: auto — брать из `stp(lang: ...)`; «ru» или «be».
  lang: auto,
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
  assert(grid in (false, true, "square"), message: "grid: false, true или \"square\"")
  assert(
    grid-cols == auto or (type(grid-cols) == int and grid-cols >= 1),
    message: "grid-cols: auto или целое >= 1",
  )
  assert(
    grid-rows == auto or (type(grid-rows) == int and grid-rows >= 1),
    message: "grid-rows: auto или целое >= 1",
  )
  assert(type(grid-subrows) == bool, message: "grid-subrows: true или false")
  assert(grid-row-align in ("tick", "center"), message: "grid-row-align: \"tick\" или \"center\"")
  assert(type(grid-origin-align) == bool, message: "grid-origin-align: true или false")
  assert(lang == auto or lang in languages, message: "lang: auto, \"ru\" или \"be\"")
  let effective-step = if grid-step == auto {
    if grid == "square" { 10mm } else { 50mm }
  } else { grid-step }
  let step = if type(effective-step) == length {
    (effective-step, effective-step)
  } else { effective-step }
  assert(
    type(step) == array and step.len() == 2
      and type(step.at(0)) == length and type(step.at(1)) == length
      and step.at(0) > 0mm and step.at(1) > 0mm,
    message: "grid-step: положительная длина или пара положительных длин",
  )
  let effective-stroke = if grid-stroke == auto {
    if grid == true { _thin } else { 0.25mm }
  } else { grid-stroke }
  assert(
    type(effective-stroke) == length and effective-stroke > 0mm,
    message: "grid-stroke: auto или положительная толщина линии",
  )
  assert(type(font) == str and font.len() > 0, message: "font: название шрифта")
  assert(
    type(grid-label-size) == length and grid-label-size > 0pt,
    message: "grid-label-size: положительный размер шрифта",
  )

  let background = context {
    let (width, height) = if page.flipped {
      (page.height, page.width)
    } else {
      (page.width, page.height)
    }
    if grid == true {
      _draw-zones(width, height, step, effective-stroke, font, grid-label-size,
        subrows: grid-subrows, row-align: grid-row-align, cols: grid-cols, rows: grid-rows)
    } else if grid == "square" {
      _draw-grid(width, height, step, effective-stroke)
    }
    place(top + left, dx: _left, dy: _top, rect(
      width: width - _left - _right,
      height: height - _top - _bottom,
      stroke: _border,
    ))
    place(top + left, dx: _left, dy: _top, _code-block(doc-code, font))
    place(bottom + right, dx: -_right, dy: -_bottom,
      _title-block(title, doc-code, author, reviewer, group, sheet, sheets, lit, font,
        if lang == auto { config.get().lang } else { lang }))
  }
  set page(
    paper: paper, flipped: flipped,
    margin: if grid == true and grid-origin-align {
      (left: _left + (if grid-subrows { 10mm } else { 15mm }),
       right: _right + (if grid-subrows { 13mm } else { 5mm }),
       top: _top + (if grid-subrows { 25mm } else { 27mm }),
       bottom: _bottom + _stamp-height + 5mm)
    } else if grid == true {
      (left: _left + 15mm, right: _right + (if grid-subrows { 18mm } else { 10mm }),
       top: _top + 30mm, bottom: _bottom + _stamp-height + 10mm)
    } else {
      (left: _left + 5mm, right: _right + 5mm, top: _top + 20mm,
       bottom: _bottom + _stamp-height + 5mm)
    },
    background: background,
    header: none, footer: none, numbering: none,
  )
  body
}
