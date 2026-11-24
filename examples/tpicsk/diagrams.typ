// Диаграммы к курсовому проекту tpicsk: UML-диаграмма классов
// (приложение А), блок-схемы методов (приложение Б) и условные
// обозначения для таблиц раздела 3.

#import "@preview/cetz:0.5.0"

#let _stroke = 0.8pt

// ---------------------------------------------------------------------------
// Обозначения отношений UML (для таблицы в подразделе 3.1).

#let uml-relation(kind) = cetz.canvas(length: 1mm, {
  import cetz.draw: *
  set-style(stroke: _stroke, mark: (scale: 1.6))
  let (a, b) = ((0, 0), (28, 0))
  let solid = _stroke
  let dashed = (thickness: _stroke, dash: (3pt, 2pt))
  if kind == "association" {
    line(a, b, stroke: solid)
  } else if kind == "aggregation" {
    line(a, b, stroke: solid, mark: (start: (symbol: "diamond", fill: white)))
  } else if kind == "composition" {
    line(a, b, stroke: solid, mark: (start: (symbol: "diamond", fill: black)))
  } else if kind == "generalization" {
    line(a, b, stroke: solid, mark: (end: (symbol: "triangle", fill: white)))
  } else if kind == "realization" {
    line(a, b, stroke: dashed, mark: (end: (symbol: "triangle", fill: white)))
  } else if kind == "dependency" {
    line(a, b, stroke: dashed, mark: (end: (symbol: "straight")))
  }
})

// ---------------------------------------------------------------------------
// Символы блок-схем по ГОСТ 19.701-90.

// Рисует символ с центром в `c`, шириной `w` и высотой `h`.
#let _symbol(kind, c, w, h, name: none) = {
  import cetz.draw: *
  let (x, y) = c
  let (l, r, t, b) = (x - w / 2, x + w / 2, y + h / 2, y - h / 2)
  if kind == "terminator" {
    rect((l, b), (r, t), radius: h / 2, name: name)
  } else if kind == "process" {
    rect((l, b), (r, t), name: name)
  } else if kind == "subprocess" {
    rect((l, b), (r, t), name: name)
    let d = w / 10
    line((l + d, b), (l + d, t))
    line((r - d, b), (r - d, t))
  } else if kind == "data" {
    let s = h / 3
    line((l + s, t), (r, t), (r - s, b), (l, b), close: true, name: name)
  } else if kind == "decision" {
    line((x, t), (r, y), (x, b), (l, y), close: true, name: name)
  } else if kind == "line" {
    line((l, y), (r, y), name: name)
  }
}

// Отдельный символ (для таблицы в подразделе 3.3).
#let flow-symbol(kind) = cetz.canvas(length: 1mm, {
  import cetz.draw: *
  set-style(stroke: _stroke)
  _symbol(kind, (0, 0), 24, if kind == "line" { 0 } else { 12 })
})

// Блок-схема из последовательных символов, соединенных линиями потока.
// Стандартное направление (сверху вниз) стрелками не обозначается
// (ГОСТ 19.701-90, п. 4.2.2).
//
//   blocks: (("terminator", [Начало]), ("process", [...]), ...)
#let flowchart(blocks, w: 62, h: 18, term-h: 10, gap: 8) = cetz.canvas(length: 1mm, {
  import cetz.draw: *
  set-style(stroke: _stroke)
  let y = 0
  let prev = none
  for (kind, body) in blocks {
    let hh = if kind == "terminator" { term-h } else { h }
    let ww = if kind == "terminator" { w * 0.7 } else { w }
    let c = (0, y - hh / 2)
    _symbol(kind, c, ww, hh)
    let inner = if kind == "subprocess" { ww * 0.8 - 4 } else { ww - 6 }
    content(c, box(width: inner * 1mm, {
      set par(first-line-indent: 0pt, justify: false, leading: 0.35em)
      set text(size: 12pt, hyphenate: false)
      align(center, body)
    }))
    if prev != none { line((0, prev), (0, y)) }
    prev = y - hh
    y = prev - gap
  }
})

// ---------------------------------------------------------------------------
// UML-диаграмма классов.

// Строки раздела класса. Перенесенная часть строки сдвигается вправо.
#let _member-lines(items) = {
  set par(hanging-indent: 1.2em)
  items.map(s => [#s]).join(parbreak())
}

// Класс UML: имя, атрибуты и операции. Пустые разделы не выводятся.
#let uml-class(name, width, attrs: (), ops: (), note: none) = {
  set par(first-line-indent: 0pt, justify: false, leading: 0.3em, spacing: 0.3em)
  set text(size: 12pt, hyphenate: false)
  let head = {
    strong(name)
    if note != none [ \ #text(size: 10pt, note)]
  }
  let cells = (align(center, head),)
  if attrs.len() > 0 { cells.push(_member-lines(attrs)) }
  if ops.len() > 0 { cells.push(_member-lines(ops)) }
  box(fill: white, grid(
    columns: width * 1mm,
    stroke: _stroke,
    inset: (x: 1.5mm, y: 1.8mm),
    ..cells,
  ))
}

// Сверху -- классы фигур, под ними -- главное окно, которое создает их
// объекты, справа от окна -- его базовый класс Qt, внизу -- класс формы.
#let uml-diagram = cetz.canvas(length: 1mm, {
  import cetz.draw: *
  set-style(stroke: _stroke, mark: (scale: 1.6))
  let dashed = (thickness: _stroke, dash: (3pt, 2pt))
  let label(pos, body, anchor: "center") = content(pos, text(size: 12pt, body), anchor: anchor)
  let hollow = (symbol: "triangle", fill: white)

  content((0, 0), anchor: "north-west", name: "rect", uml-class(
    "Rect",
    64,
    attrs: ("# a: double", "# b: double"),
    ops: ("+ Rect(a: double, b: double)", "+ getArea(): double", "+ toString(): string"),
  ))
  content((165, 0), anchor: "north-east", name: "cuboid", uml-class(
    "Cuboid",
    88,
    attrs: ("# c: double",),
    ops: ("+ Cuboid(a: double, b: double, c: double)", "+ getArea(): double"),
  ))
  content((7, -80), anchor: "north-west", name: "mw", uml-class(
    "MainWindow",
    86,
    attrs: ("− ui: Ui::MainWindow*",),
    ops: ("+ MainWindow(parent: QWidget* = nullptr)", "+ ~MainWindow()", "− recompute(): void «slot»"),
  ))
  content((rel: (22, 0), to: "mw.east"), anchor: "west", name: "qmw", uml-class(
    "QMainWindow",
    50,
    note: "(модуль Qt Widgets)",
  ))
  content((rel: (0, -28), to: "mw.south"), anchor: "north", name: "ui", uml-class(
    "Ui::MainWindow",
    100,
    attrs: (
      "+ centralwidget: QWidget*",
      "+ pic: QLabel*",
      "+ fieldA, fieldB, fieldC: QDoubleSpinBox*",
      "+ label, label_2, label_3, label_4, label_6: QLabel*",
      "+ rectAreaLabel: QLabel*",
      "+ surfaceAreaLabel: QLabel*",
    ),
    ops: ("+ setupUi(MainWindow: QMainWindow*): void", "+ retranslateUi(MainWindow: QMainWindow*): void"),
  ))

  // Обобщения.
  line(("cuboid.west", "|-", (0, -14)), ("rect.east", "|-", (0, -14)), mark: (end: hollow))
  line("mw.east", "qmw.west", mark: (end: hollow))

  // Композиция: окно владеет объектом формы и удаляет его в деструкторе.
  line("mw.south", "ui.north", mark: (start: (symbol: "diamond", fill: black)))
  label((rel: (1.5, 2), to: "ui.north"), [1], anchor: "south-west")

  // Зависимости: слот recompute создает объекты Rect и Cuboid.
  let dep = (stroke: dashed, mark: (end: (symbol: "straight")))
  line(("mw.north", "-|", (30, 0)), ("rect.south", "-|", (30, 0)), ..dep, name: "dep-rect")
  label((rel: (1.5, 0), to: "dep-rect.mid"), [«create»], anchor: "west")
  let y = -62
  line(
    ("mw.north", "-|", (84, 0)),
    (84, y),
    ("cuboid.south", "|-", (0, y)),
    "cuboid.south",
    ..dep,
    name: "dep-cuboid",
  )
  label((rel: (1.5, -8), to: "cuboid.south"), [«create»], anchor: "west")
})
