// Реферат, расшифровка формул, примечания и прочие вспомогательные элементы.

#import "common.typ": appendix-mode, blank-of, config, ends-with-punct, leading-of, no-page-number
#import "i18n.typ": tr, tr-in

/// Реферат (п. 1.2.8, ГОСТ 7.9-95). Страница не нумеруется.
///
///   #abstract(
///     topic: [Система позиционного управления поворотного стола],
///     work: "дипломный проект",
///     author: "В. А. Сергеев",
///     posters: 6,
///     keywords: ("поворотный стол", "позиционное управление"),
///   )[Текст реферата...]
///
/// Заголовочная часть собирается автоматически, число страниц
/// пояснительной записки подсчитывается при компиляции. Параметры `work`, `city`,
/// `publisher`, `title` по умолчанию (`auto`) берутся из словаря языка документа.
#let abstract(
  topic: none,
  work: auto,
  author: none,
  city: auto,
  publisher: auto,
  year: auto,
  pages: auto,
  // Число листов графического материала формата А1.
  posters: none,
  // Сведения об объеме по ГОСТ 7.9: «... с., ... рис., ... табл., ... источн., ... прил.»
  stats: false,
  keywords: (),
  title: auto,
  body,
) = {
  let title = if title == auto { context tr("abstract") } else { title }
  heading(level: 1, numbering: none, outlined: false, title)
  no-page-number()
  context {
    let l = config.get().lang
    let work = if work == auto { tr-in(l, "abstract-work") } else { work }
    let city = if city == auto { tr-in(l, "abstract-city") } else { city }
    let publisher = if publisher == auto { tr-in(l, "abstract-publisher") } else { publisher }
    let year = if year == auto { datetime.today().year() } else { year }
    let pages = if pages == auto { counter(page).final().first() } else { pages }
    let w(key) = tr-in(l, key)
    if topic != none {
      let resp = if author != none [ \/ #author]
      let posters-part = if posters != none [, #w("abstract-posters") – #posters #w("abstract-sheets-a4")]
      par[#upper(topic) : #work#resp. – #city : #publisher, #year. – #w("abstract-explanatory") – #pages~#w("abstract-pages")#posters-part.]
    }
    if stats {
      let figures = query(figure.where(kind: image)).len()
      let tables = query(figure.where(kind: table)).len()
      let sources = query(cite).map(c => c.key).dedup().len()
      let apps = query(heading.where(level: 1))
        .filter(h => h.numbering != none and appendix-mode.at(h.location()))
        .len()
      let parts = ([#pages~#w("abstract-pages")],)
      if figures > 0 { parts.push([#figures~#w("abstract-figures")]) }
      if tables > 0 { parts.push([#tables~#w("abstract-tables")]) }
      if sources > 0 { parts.push([#sources~#w("abstract-sources")]) }
      if apps > 0 { parts.push([#apps~#w("abstract-appendices")]) }
      par[#w("explanatory-note") #parts.join[, ]]
    }
    if keywords.len() > 0 {
      par(upper(keywords.join(", ")))
    }
  }
  body
}

/// Расшифровка символов после формулы (п. 2.4.7):
///
///   #where($U$, [напряжение, В], $R$, [сопротивление, Ом])
///
/// Знаки «;» между расшифровками и «.» в конце ставятся автоматически,
/// если расшифровка не заканчивается знаком препинания (`punct: false`
/// отключает это).
#let where(intro: auto, punct: true, ..pairs) = context {
  let cfg = config.get()
  let intro = if intro == auto { tr-in(cfg.lang, "where") } else { intro }
  let items = pairs.pos().chunks(2)
  assert(items.all(p => p.len() == 2), message: "where: нужны пары (символ, расшифровка)")
  let cells = ()
  for (i, (sym, desc)) in items.enumerate() {
    let last = i == items.len() - 1
    let desc = if punct and not ends-with-punct(desc) [#desc#if last [.] else [;]] else { desc }
    cells.push(if i == 0 { intro } else { [] })
    cells.push(sym)
    cells.push([–])
    cells.push(desc)
  }
  block(width: 100%, {
    set par(first-line-indent: 0pt)
    grid(
      columns: (auto, auto, auto, 1fr),
      column-gutter: (0.3em, 0.3em, 0.3em),
      row-gutter: leading-of(cfg),
      ..cells
    )
  })
}

/// Примечание (п. 2.9.3): «Примечание – Текст».
#let note(body) = context par[#tr("note") – #body]

/// Несколько примечаний с нумерацией:
///
///   #notes[Первое примечание.][Второе примечание.]
#let notes(..items) = {
  context par(tr("notes"))
  for (i, b) in items.pos().enumerate(start: 1) { par[#i #b] }
}

/// Вставка готовой страницы (например, отсканированного задания):
///
///   #insert-page(image("task.pdf", page: 1))
///
/// Страница учитывается в общей нумерации, но номер на ней не ставится.
#let insert-page(body) = {
  pagebreak(weak: true)
  page(margin: 0pt, footer: none, header: none, {
    no-page-number()
    set align(center + horizon)
    set image(width: 100%, height: 100%, fit: "contain")
    body
  })
}
