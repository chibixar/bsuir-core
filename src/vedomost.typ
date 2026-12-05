// Ведомость документов по ГОСТ 2.104 (Форма 2, основная надпись 40 мм) на листе А4.
#import "common.typ": config
#import "i18n.typ": languages, tr-in

#let _border = 0.5mm
#let _thin = 0.3mm
#let _left = 20mm
#let _right = 5mm
#let _top = 5mm
#let _bottom = 5mm
#let _stamp-height = 40mm
#let _stamp-width = 185mm
#let _default-font = "GOST type A"

#let _vedomost-stamp(title, doc-code, author, reviewer, group, lit, sheet, sheets, font, lang) = {
  let t(key) = tr-in(lang, key)
  let fit(body) = if lang == "ru" { body } else { text(size: 9pt, body) }
  set text(font: font, size: 11pt, hyphenate: false)
  set par(first-line-indent: 0pt, justify: false, leading: 0.25em)
  table(
    columns: (7mm, 10mm, 23mm, 15mm, 10mm, 70mm, 5mm, 5mm, 5mm, 15mm, 20mm),
    rows: (5mm,) * 8,
    align: center + horizon,
    inset: (x: 0.6mm, y: 0mm),
    stroke: _border,
    table.cell(x: 5, y: 0, colspan: 6, rowspan: 3, text(size: 16pt, doc-code)),
    table.cell(x: 5, y: 3, rowspan: 5, text(size: 13pt, title)),
    table.cell(x: 6, y: 3, colspan: 3)[#t("stamp-lit")],
    table.cell(x: 6, y: 4)[],
    table.cell(x: 7, y: 4, stroke: (left: _thin, right: _thin, top: _border, bottom: _border))[#lit],
    table.cell(x: 8, y: 4)[],
    table.cell(x: 9, y: 3)[#fit(t("stamp-sheet"))],
    table.cell(x: 9, y: 4)[#sheet],
    table.cell(x: 10, y: 3)[#fit(t("stamp-sheets"))],
    table.cell(x: 10, y: 4)[#sheets],
    table.cell(x: 6, y: 5, colspan: 5, rowspan: 3, text(size: 14pt, group)),
    table.cell(x: 0, y: 1)[#text(size: 8pt)[#t("stamp-change")]],
    table.cell(x: 1, y: 1)[#text(size: 8pt)[#t("stamp-sheet-col")]],
    table.cell(x: 2, y: 1)[#text(size: 8pt)[#t("stamp-doc-no")]],
    table.cell(x: 3, y: 1)[#text(size: 8pt)[#t("stamp-signature")]],
    table.cell(x: 4, y: 1)[#text(size: 8pt)[#t("stamp-date")]],
    table.cell(x: 0, y: 2, colspan: 2)[#fit(t("stamp-author"))],
    table.cell(x: 0, y: 3, colspan: 2)[#fit(t("stamp-reviewer"))],
    table.cell(x: 2, y: 2, author),
    table.cell(x: 2, y: 3, reviewer),
    ..range(4, 8).map(y => table.cell(x: 0, y: y, colspan: 2)[]),
    table.hline(y: 1, end: 5, stroke: _thin),
    ..range(3, 8).map(y => table.hline(y: y, end: 5, stroke: _thin)),
  )
}

/// Заголовок раздела внутри таблицы ведомости (подчеркнутый по центру графы «Наименование»).
#let vedomost-section(title) = ([], align(center, underline(title)), [])

/// Ведомость документов на листе А4 с рамкой и основной надписью Форма 2 (40 мм).
#let vedomost(
  title: auto,
  doc-code: [],
  author: [],
  reviewer: [],
  group: [],
  lit: "",
  sheet: "",
  sheets: 1,
  font: _default-font,
  lang: auto,
  rows: (),
) = {
  assert(lang == auto or lang in languages, message: "lang: auto, \"ru\" или \"be\"")
  assert(type(font) == str and font.len() > 0, message: "font: название шрифта")
  let max-rows = 29
  assert(rows.len() <= max-rows, message: "Ведомость на одном листе вмещает не более 29 строк")

  context {
    let l = if lang == auto { config.get().lang } else { lang }
    let t(key) = tr-in(l, key)
    let effective-title = if title == auto { t("vedomost-title") } else { title }
    let padded = rows + (([], [], []),) * (max-rows - rows.len())

    set page(
      paper: "a4",
      flipped: false,
      margin: (left: _left, right: _right, top: _top, bottom: _bottom + _stamp-height),
      header: none,
      footer: none,
      numbering: none,
      background: {
        place(top + left, dx: _left, dy: _top, rect(
          width: _stamp-width,
          height: 297mm - _top - _bottom,
          stroke: _border,
        ))
        place(bottom + right, dx: -_right, dy: -_bottom,
          _vedomost-stamp(effective-title, doc-code, author, reviewer, group, lit, sheet, sheets, font, l))
      },
    )
    set text(font: font, size: 12pt, hyphenate: false)
    set par(first-line-indent: 0pt, justify: false)
    table(
      columns: (60mm, 95mm, 30mm),
      rows: (15mm, ..(8mm,) * max-rows),
      inset: (x: 2mm, y: 0pt),
      stroke: _border,
      align: (x, y) => if y == 0 or x == 2 { center + horizon } else { left + horizon },
      table.cell(align: center + horizon)[#t("vedomost-code")],
      table.cell(align: center + horizon)[#t("vedomost-name")],
      table.cell(align: center + horizon)[#t("vedomost-note")],
      ..padded.flatten(),
    )
  }
}
