// Перечисления (п. 2.3.5–2.3.8, приложение Л).
//
// Первый уровень: знак (тире, «а)», «1») ставится с абзацного отступа,
// последующие строки элемента начинаются от левого поля.
// Второй и следующие уровни: знак на отступе, кратном абзацному
// (25 мм для второго уровня), строки выравниваются по началу текста.

#import "common.typ": enum-letters, leading-of

#let _marker(it, depth) = {
  let m = it.marker
  if type(m) == array {
    if m.len() == 0 { [–] } else { m.at(calc.rem(depth - 1, m.len())) }
  } else if type(m) == function {
    m(depth - 1)
  } else {
    m
  }
}

#let _enum-label(it, depth, n) = {
  let pattern = it.numbering
  // Вложенные нумерованные перечисления по умолчанию обозначаются «1)».
  if depth > 1 and pattern == enum-letters { pattern = "1)" }
  numbering(pattern, n)
}

#let render-list(it, depth, cfg) = {
  let is-enum = it.func() == enum
  let indent = cfg.indent
  let gap = 0.3em
  let n = if is-enum and type(it.start) == int { it.start } else { 1 }

  let nested(body) = {
    show list: l => render-list(l, depth + 1, cfg)
    show enum: l => render-list(l, depth + 1, cfg)
    body
  }

  let items = ()
  for item in it.children {
    let label = if is-enum {
      if type(item.number) == int { n = item.number }
      let l = _enum-label(it, depth, n)
      n += 1
      l
    } else {
      _marker(it, depth)
    }
    items.push((label, item.body))
  }

  if depth == 1 {
    // Каждый элемент — обычный абзац с абзацным отступом.
    block(width: 100%, {
      for (label, body) in items {
        [#label#h(gap)#nested(body)]
        parbreak()
      }
    })
  } else {
    let offset = if depth == 2 { indent * 2 } else { 0pt }
    pad(left: offset, grid(
      columns: (auto, 1fr),
      column-gutter: gap,
      row-gutter: leading-of(cfg),
      ..items
        .map(((label, body)) => (
          label,
          {
            set par(first-line-indent: 0pt)
            nested(body)
          },
        ))
        .flatten()
    ))
  }
}

// Перечень сокращений и обозначений: «ЭВМ – электронная вычислительная машина».
#let render-terms(it, cfg) = {
  grid(
    columns: (auto, auto, 1fr),
    column-gutter: 0.5em,
    row-gutter: leading-of(cfg),
    ..it
      .children
      .map(item => (
        item.term,
        [–],
        {
          set par(first-line-indent: 0pt)
          item.description
        },
      ))
      .flatten()
  )
}
