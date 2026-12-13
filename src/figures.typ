// Рисунки (п. 2.5), таблицы (п. 2.6) и листинги.

#import "common.typ": blank-of, leading-of
#import "i18n.typ": tr-in

#let _note-marker = "bsuir-stp:table-note"

// Примечание к таблице: отдельная строка в конце таблицы над нижней
// ограничивающей линией (п. 2.6.7, 2.9.3). Ширина строки — вся таблица.
//
//   table(..., table-note[Данные в скобках не соответствуют ТЗ])
#let table-note(body) = table.cell(colspan: 1)[#metadata(_note-marker)#body]

#let _is-note(cell) = {
  if cell.func() != table.cell { return false }
  let b = cell.body
  if b.func() != [].func() or b.children.len() == 0 { return false }
  let first = b.children.first()
  first.func() == metadata and first.value == _note-marker
}

#let _column-count(t) = {
  let c = t.at("columns", default: auto)
  if type(c) == int { c } else if type(c) == array { c.len() } else { 1 }
}

#let _caption-body(it) = {
  if it.caption == none { none } else { it.caption.body }
}

#let _number(it) = {
  if it.numbering == none { none } else { it.counter.display(it.numbering) }
}

// Подпись вида «Рисунок 2.1 – Наименование» (без точки в конце).
#let _label(it) = {
  let num = _number(it)
  let body = _caption-body(it)
  let head = if num == none { it.supplement } else { [#it.supplement #num] }
  (head, body)
}

// Рисунок: изображение по центру, подпись начинается ровно под левой
// границей изображения (в пределах его ширины), между ними и вокруг — пробельная строка.
#let render-image-figure(it, cfg) = {
  let blank = blank-of(cfg)
  let (head, body) = _label(it)
  let avail = page.width - cfg.margin.left - cfg.margin.right
  let w = calc.min(measure(it.body, width: avail).width, avail)
  block(width: 100%, above: blank, below: blank, breakable: false, {
    set par(first-line-indent: 0pt, justify: false)
    align(center, it.body)
    v(blank - leading-of(cfg), weak: true)
    set text(hyphenate: false)
    align(center, block(width: w, align(left, if body == none { head } else [#head – #body])))
  })
}

// Заголовок таблицы: «Таблица 2.1 – Название», слово «Таблица» на уровне
// левой границы таблицы, строки заголовка выравниваются по началу названия.
#let _table-caption(head, body) = {
  set par(first-line-indent: 0pt, justify: false)
  set text(hyphenate: false)
  if body == none {
    head
  } else {
    grid(columns: (auto, 1fr), column-gutter: 0.25em, box[#head~–], body)
  }
}

// Перестраивает таблицу: добавляет повторяющуюся строку
// «Продолжение таблицы N», которая видна только на следующих страницах,
// центрирует шапку и растягивает примечания на всю ширину.
#let _rebuild-table(t, it, number, cfg) = {
  let fields = t.fields()
  let children = fields.remove("children")
  let ncols = _column-count(fields)
  let table-id = it.location()
  let cont-word = tr-in(cfg.lang, "table-continued").replace(" ", "\u{a0}")
  let cont-text = if number == none { [#cont-word] } else [#cont-word~#number]

  // Метка повторяется вместе с шапкой на каждой странице таблицы; надпись
  // выводится у всех повторов, кроме первого. Номера страниц не сравниваются:
  // если таблица начинается с новой страницы, место рисунка может оказаться
  // на предыдущей, и сравнение страниц не сходится между проходами раскладки.
  let continuation = table.header(
    level: 1,
    table.cell(
      colspan: ncols,
      stroke: none,
      inset: 0pt,
      align: left,
      {
        [#metadata(table-id)<bsuir-stp-table-cont>]
        context {
          let seen = query(selector(<bsuir-stp-table-cont>).before(here())).filter(m => m.value == table-id)
          if seen.len() > 1 {
            set par(first-line-indent: 0pt, justify: false)
            set text(size: cfg.text-size, hyphenate: false)
            // Нулевая ширина — надпись не влияет на ширину граф.
            block(inset: (bottom: leading-of(cfg)), box(width: 0pt, cont-text))
          }
        }
      },
    ),
  )

  let center-cell(c) = {
    if type(c) == content and c.func() == table.cell {
      let f = c.fields()
      let b = f.remove("body")
      if "align" not in f { f.insert("align", center + horizon) }
      table.cell(..f, b)
    } else if type(c) == content and c.func() in (table.hline, table.vline) {
      c
    } else {
      table.cell(align: center + horizon, c)
    }
  }

  let note-cell(c) = {
    let f = c.fields()
    let b = f.remove("body")
    f.insert("colspan", ncols)
    f.insert("align", left)
    table.cell(..f, {
      set par(first-line-indent: (amount: cfg.indent, all: true), justify: true)
      [#tr-in(cfg.lang, "note") – #b.children.slice(1).join()]
      parbreak()
    })
  }

  let new-children = (continuation,)
  for c in children {
    if type(c) == content and c.func() == table.header {
      let f = c.fields()
      let hc = f.remove("children")
      f.insert("level", f.at("level", default: 1) + 1)
      new-children.push(table.header(..f, ..hc.map(center-cell)))
    } else if type(c) == content and _is-note(c) {
      new-children.push(note-cell(c))
    } else {
      new-children.push(c)
    }
  }
  table(..fields, ..new-children)
}

#let render-table-figure(it, cfg) = {
  let blank = blank-of(cfg)
  let (head, body) = _label(it)
  let number = _number(it)
  let inner = it.body
  let is-table = type(inner) == content and inner.func() == table
  let tbl = if is-table { _rebuild-table(inner, it, number, cfg) } else { inner }

  // Заголовок начинается на уровне левой границы таблицы и не выходит за ее
  // пределы. Для совсем узких таблиц (уже половины строки) заголовок
  // расширяется вправо, чтобы не разбиваться на слова.
  let avail = page.width - cfg.margin.left - cfg.margin.right
  let w = if is-table { calc.min(measure(tbl, width: avail).width, avail) } else { avail }
  let cap-w = calc.min(calc.max(w, avail / 2), (avail + w) / 2)

  block(width: 100%, above: blank, below: blank, breakable: true, align(center, block(
    width: w,
    breakable: true,
    {
      set align(left)
      block(width: w, sticky: true, below: leading-of(cfg), box(width: cap-w, _table-caption(head, body)))
      tbl
    },
  )))
}

// Листинг программы: подпись над кодом, как у таблицы.
#let render-code-figure(it, cfg) = {
  let blank = blank-of(cfg)
  let (head, body) = _label(it)
  block(width: 100%, above: blank, below: blank, breakable: true, {
    set align(left)
    block(width: 100%, sticky: true, below: leading-of(cfg), _table-caption(head, body))
    it.body
  })
}
