// Основное правило оформления пояснительной записки по СТП 01-2024.

#import "common.typ": (
  blank-of, config, defaults, enum-letters, equation-numbering, figure-numbering, leading-of,
)
#import "lists.typ": render-list, render-terms
#import "figures.typ": render-code-figure, render-image-figure, render-table-figure
#import "structure.typ": render-heading, render-outline-entry, structural-selector
#import "i18n.typ": languages, tr-in

#let _csl = (
  ru: read("stp-2024.csl", encoding: none),
  be: read("stp-2024-be.csl", encoding: none),
)

#let _page-footer(cfg) = context {
  let p = here().page()
  if query(<bsuir-stp-no-number>).any(m => m.location().page() == p) { return }
  align(right, counter(page).display())
}

/// Оформление документа.
///
///   #show: stp.with(numbering: "section")
///
/// Все параметры необязательны, значения по умолчанию соответствуют СТП.
#let stp(..args, body) = {
  let unknown = args.named().keys().filter(k => k not in defaults)
  assert(unknown.len() == 0, message: "Неизвестные параметры stp: " + unknown.join(", "))
  assert(args.pos().len() == 0, message: "stp принимает только именованные параметры")
  let cfg = defaults + args.named()
  assert(cfg.numbering in ("section", "global"), message: "numbering: \"section\" или \"global\"")
  assert(cfg.lang in languages, message: "lang: " + languages.map(l => "\"" + l + "\"").join(" или "))
  let t(key) = tr-in(cfg.lang, key)

  let leading = leading-of(cfg)
  let blank = blank-of(cfg)

  config.update(cfg)

  set page(
    paper: "a4",
    margin: cfg.margin,
    numbering: "1",
    number-align: right,
    footer: _page-footer(cfg),
    // Базовая линия номера — `page-number-offset` от нижнего края листа.
    footer-descent: cfg.margin.bottom - cfg.page-number-offset - 0.8 * cfg.text-size,
  )

  set text(
    font: cfg.font,
    size: cfg.text-size,
    lang: cfg.lang,
    region: "by",
    hyphenate: true,
    // Знаки переноса и пунктуации не выступают за правое поле.
    overhang: false,
    top-edge: 0.8em,
    bottom-edge: -0.2em,
  )
  set par(
    justify: true,
    leading: leading,
    spacing: leading,
    first-line-indent: (amount: cfg.indent, all: true),
  )
  set block(spacing: leading)

  // Тире не переносится на начало строки: «текст – текст».
  show regex(" [–—]"): m => "\u{a0}" + m.text.slice(1)

  // Заголовки
  set heading(numbering: "1.1")
  show structural-selector: set heading(numbering: none)
  show heading: it => context render-heading(it, cfg)

  // Содержание
  set outline(title: [#t("contents")], depth: cfg.outline-depth)
  show outline.entry: it => render-outline-entry(it, cfg)
  show outline: it => {
    it
    if cfg.structural-pagebreak { pagebreak(weak: true) }
  }

  // Перечисления
  set list(marker: [–])
  set enum(numbering: enum-letters)
  show list: it => render-list(it, 1, cfg)
  show enum: it => render-list(it, 1, cfg)
  show terms: it => render-terms(it, cfg)

  // Рисунки, таблицы, листинги
  set figure(numbering: figure-numbering, gap: 0pt)
  set figure.caption(separator: [ – ])
  show figure.where(kind: image): set figure(supplement: [#t("figure")])
  show figure.where(kind: table): set figure(supplement: [#t("table")])
  show figure.where(kind: raw): set figure(supplement: [#t("listing")])
  show figure.where(kind: image): it => context render-image-figure(it, cfg)
  show figure.where(kind: table): it => context render-table-figure(it, cfg)
  show figure.where(kind: raw): it => context render-code-figure(it, cfg)
  show figure: set block(breakable: true)

  set table(
    stroke: 0.5pt,
    inset: (x: 0.3em, y: 0.25em),
    align: (x, y) => (if x == 0 { left } else { center }) + horizon,
  )
  show table: set text(size: cfg.table-text-size)
  show table: set par(first-line-indent: 0pt, justify: false)

  // Листинги и код
  show raw: set text(font: cfg.mono-font, size: cfg.code-text-size)
  show raw.where(block: true): set par(justify: false, first-line-indent: 0pt)
  show raw.where(block: true): set block(width: 100%)

  // Формулы: по центру, номер у правого края, пробельные строки
  // до и после (п. 2.4.3, 2.4.6, 2.4.7).
  set math.equation(numbering: equation-numbering, number-align: end + horizon, supplement: none)
  show math.equation: set text(font: cfg.math-font)
  show math.equation.where(block: true): set block(above: blank, below: blank)
  show math.equation.where(block: true): set par(justify: false)
  show math.equation: it => {
    show regex("[\u{03B1}-\u{03C9}\u{03D1}\u{03D5}\u{03D6}\u{03F1}\u{03F5}]"): it => if cfg.upright-greek {
      math.upright(it)
    } else { it }
    show regex("\d+\.\d+"): n => if cfg.decimal-comma { n.text.replace(".", ",") } else { n }
    it
  }
  // Номер формулы, перенесенной на несколько строк, — на последней строке
  // (п. 2.4.7); у однострочной — по середине (на уровне черты дроби).
  show math.equation.where(block: true): it => {
    let multiline = it.body.func() == [].func() and it.body.children.any(c => c.func() == linebreak)
    if not multiline or it.numbering == none { return it }
    // Номер ставится вручную; счетчик и метка остаются у исходной формулы.
    block(width: 100%, above: blank, below: blank, breakable: false, {
      math.equation(block: true, numbering: none, it.body)
      place(bottom + right, context numbering(it.numbering, ..counter(math.equation).get()))
    })
  }
  // `$ ... $ <nonum>` — формула без номера.
  show math.equation.where(label: <nonum>): set math.equation(numbering: none)

  // Ссылки: только номер — «на рисунке @fig» → «на рисунке 2.1»,
  // «в формуле @eq» → «в формуле (2.1)».
  set ref(supplement: none)
  show ref: it => context {
    let el = it.element
    if el == none or it.supplement not in (auto, none) { return it }
    let loc = el.location()
    if el.func() == math.equation and el.numbering != none {
      link(loc, equation-numbering(counter(math.equation).at(loc).first(), loc: loc))
    } else if el.func() == figure and el.numbering != none {
      link(loc, figure-numbering(el.counter.at(loc).first(), loc: loc))
    } else { it }
  }

  // Сноски: знак «1)», текст сноски с абзацного отступа (п. 2.9.1, 2.9.2).
  set footnote(numbering: "1)")
  set footnote.entry(
    separator: line(length: 30%, stroke: 0.5pt),
    indent: 0pt,
    gap: leading,
    clearance: blank,
  )
  show footnote.entry: it => {
    set text(size: cfg.footnote-text-size)
    set par(first-line-indent: (amount: cfg.indent, all: true), justify: true)
    let loc = it.note.location()
    [#super(numbering(it.note.numbering, ..counter(footnote).at(loc)))#h(0.25em)#it.note.body]
    parbreak()
  }

  // Список использованных источников (п. 2.8).
  set bibliography(title: [#t("references")], style: _csl.at(cfg.lang))
  show bibliography: set par(first-line-indent: (amount: cfg.indent, all: true), justify: true)
  show bibliography: it => {
    // Номер источника «[1]» — с абзацного отступа.
    show regex("^\[\d+\]"): m => h(cfg.indent) + m
    // Инициалы не отрываются от фамилии.
    show regex("(?:\p{Lu}\. )+\p{Lu}"): m => m.text.replace(" ", "\u{a0}")
    // Двойная точка после сокращения в конце элемента («тр.. –»).
    show regex("[^.]\.\. "): m => m.text.replace("..", ".")
    it
  }

  body
}
