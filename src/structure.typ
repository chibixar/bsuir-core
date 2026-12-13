// Разделы, подразделы, пункты, содержание и приложения (п. 2.1, 2.2, 2.7).

#import "common.typ": appendix-heading-numbering, appendix-mode, blank-of, config, leading-of
#import "i18n.typ": all-variants, kind-key, structural-titles as _titles-by-lang, tr-in

// Заголовки структурных элементов без номера (п. 2.1.1): русские и
// белорусские формы. Записанные так заголовки первого уровня автоматически
// не нумеруются и выводятся по центру.
#let structural-titles = _titles-by-lang.values().flatten().dedup()

#let structural-selector = {
  let sel = none
  for title in structural-titles {
    for variant in (title, upper(title)) {
      let one = heading.where(level: 1, body: text(variant))
      sel = if sel == none { selector(one) } else { sel.or(one) }
    }
  }
  sel
}

// Вид приложения хранится в поле `supplement` заголовка как ключ словаря
// (`kind-mandatory`, ...), поэтому слово выводится на языке документа.
#let _kind-words = ("kind-mandatory", "kind-recommended", "kind-reference", "kind-informational")

#let _appendix-kind(h, lang) = {
  let s = h.supplement
  let key = if type(s) == content and s.has("text") and s.text in _kind-words { s.text } else { "kind-mandatory" }
  tr-in(lang, key)
}

// Заголовок приложения. Вид задается словом на любом из языков:
//
//   #appendix[Листинг программы]
//   #appendix(kind: "справочное")[Таблицы исходных данных] <app-data>
//   #appendix(kind: "даведачнае")[Табліцы зыходных дадзеных]
#let appendix(kind: auto, body) = {
  let key = if kind == auto { "kind-mandatory" } else { kind-key(kind) }
  assert(
    key != none,
    message: "Вид приложения: " + _kind-words.map(all-variants).flatten().join(", "),
  )
  heading(level: 1, supplement: [#key], body)
}

// Все заголовки после `#show: appendices` — приложения А, Б, В...
#let appendices(body) = {
  appendix-mode.update(true)
  counter(heading).update(0)
  set heading(numbering: appendix-heading-numbering, supplement: [kind-mandatory])
  body
}

#let _reset-element-counters() = {
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
  counter(figure.where(kind: raw)).update(0)
  counter(math.equation).update(0)
}

#let render-heading(it, cfg) = {
  let blank = blank-of(cfg)
  let appendix = appendix-mode.get()
  let numbered = it.numbering != none

  set text(size: cfg.text-size, weight: "bold", hyphenate: false)
  set par(first-line-indent: 0pt, justify: false)

  if it.level == 1 {
    // Введение, заключение, список источников и приложения всегда начинаются
    // с новой страницы (п. 1.2.11, 1.2.15, 2.7.3, 2.8.1), разделы — по желанию.
    let structural = not numbered or appendix
    if (structural and cfg.structural-pagebreak) or (not structural and cfg.section-pagebreak) {
      pagebreak(weak: true)
    }
    if numbered and (appendix or cfg.numbering == "section") { _reset-element-counters() }
  }

  let number = if numbered { counter(heading).display(it.numbering) }

  let body = if it.level == 1 and appendix and numbered {
    // ПРИЛОЖЕНИЕ А / (обязательное) / Заголовок — по центру (п. 2.7.3).
    align(center)[#tr-in(cfg.lang, "appendix-upper") #number \ (#_appendix-kind(it, cfg.lang)) \ #it.body]
  } else if not numbered and it.level == 1 {
    // Ненумерованные структурные элементы — по центру без отступа.
    align(center, upper(it.body))
  } else {
    // Нумерованные заголовки — с абзацного отступа, перенесенные строки
    // выравниваются по началу текста первой строки.
    let title = if it.level == 1 { upper(it.body) } else { it.body }
    pad(left: cfg.indent, if numbered {
      grid(columns: (auto, 1fr), column-gutter: 0.25em, number, title)
    } else {
      title
    })
  }

  block(width: 100%, above: blank, below: blank, sticky: true, breakable: false, body)
}

// Убирает пробел в начале содержимого: `#clause[ Текст]` → «Текст».
#let _trim-start(body) = {
  if type(body) == content and body.func() == [].func() and body.children.len() > 0 {
    let ch = body.children
    while ch.len() > 0 and (ch.first() == [ ] or ch.first().func() == parbreak) { ch = ch.slice(1) }
    ch.join()
  } else { body }
}

// Пункт (подпункт) без заголовка: «1.2.1 Текст пункта...» (п. 2.2.3,
// приложение Л). Уровень определяется последним заголовком.
#let _clause(body, extra) = context {
  let cfg = config.get()
  let prev = query(selector(heading).before(here()))
  let base = if prev.len() == 0 { 1 } else { prev.last().level }
  let level = base + extra
  let current = counter(heading).get()
  let nums = range(level).map(i => current.at(i, default: 0))
  nums.at(level - 1) += 1

  let label = if appendix-mode.get() {
    appendix-heading-numbering(..nums)
  } else {
    nums.map(str).join(".")
  }
  let blank = blank-of(cfg)

  counter(heading).step(level: level)
  block(width: 100%, above: if extra == 1 { blank } else { leading-of(cfg) }, {
    [#if extra == 1 { strong(label) } else { label }#h(0.25em)#_trim-start(body)]
    // Без разрыва абзаца одиночный текст в блоке не оформляется как абзац
    // и не получает абзацный отступ.
    parbreak()
  })
}

#let clause(body) = _clause(body, 1)
#let subclause(body) = _clause(body, 2)

// Строка содержания (п. 2.2.7): вложенные уровни сдвинуты на 2 знака,
// заголовок соединен отточием с номером страницы.
#let render-outline-entry(it, cfg) = {
  let el = it.element
  if el.func() != heading { return it }
  let loc = el.location()
  let appendix = el.level == 1 and el.numbering != none and appendix-mode.at(loc)
  let prefix = if el.numbering == none {
    none
  } else {
    let num = numbering(el.numbering, ..counter(heading).at(loc))
    if appendix [#tr-in(cfg.lang, "appendix") #num] else { num }
  }
  set par(first-line-indent: 0pt, justify: false)
  set text(hyphenate: false)
  // Перенесенные строки выравниваются по началу текста заголовка, у
  // приложений — по началу слова «(обязательное)» (образец содержания СТП).
  link(loc, pad(left: (el.level - 1) * cfg.outline-indent, if prefix == none {
    it.inner()
  } else {
    let body = if appendix [(#_appendix-kind(el, cfg.lang)) #it.inner()] else { it.inner() }
    context {
      let w = measure([#prefix#h(0.25em)]).width
      par(first-line-indent: 0pt, hanging-indent: w, justify: false)[#prefix#h(0.25em)#body]
    }
  }))
}
