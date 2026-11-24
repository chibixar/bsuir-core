// Приложения А и Б к курсовому проекту Kursavay (Qt Quick): площадь полной
// поверхности сплошного и полого цилиндров.
//
// Классы: Cylinder (родительский), HollowCylinder (дочерний) и Calculate,
// через который QML-интерфейс вызывает расчет.

#import "../lib.typ": *
#import "@preview/cetz:0.5.0"

#show: stp
#set text(hyphenate: false)

// Номер первой страницы приложений в курсовом проекте.
#counter(page).update(1)

#let _stroke = 0.8pt
#let _dashed = (thickness: _stroke, dash: (3pt, 2pt))

// ---------------------------------------------------------------------------
// UML-диаграмма классов.

// Класс UML: имя, атрибуты и операции. `none` -- раздел не выводится,
// пустой массив -- выводится пустой раздел. Перенесенная часть строки
// сдвигается вправо.
#let uml-class(name, width, attrs: none, ops: none, note: none) = {
  set par(first-line-indent: 0pt, justify: false, leading: 0.3em, spacing: 0.3em)
  set text(size: 12pt, hyphenate: false)
  let lines(items) = {
    set par(hanging-indent: 1.2em)
    items.map(s => [#s]).join(parbreak())
  }
  let head = {
    strong(name)
    if note != none [ \ #text(size: 10pt, note)]
  }
  let cells = (align(center, head),)
  for part in (attrs, ops) {
    if part != none { cells.push(lines(part)) }
  }
  box(fill: white, grid(
    columns: width * 1mm,
    stroke: _stroke,
    inset: (x: 1.5mm, y: 1.8mm),
    ..cells,
  ))
}

// Сверху -- классы цилиндров, под ними -- класс Calculate, который создает
// их объекты, справа от него -- его базовый класс Qt.
#let uml-diagram = cetz.canvas(length: 1mm, {
  import cetz.draw: *
  set-style(stroke: _stroke, mark: (scale: 1.6))
  let label(pos, body, anchor: "center") = content(pos, text(size: 12pt, body), anchor: anchor)
  let hollow = (symbol: "triangle", fill: white)

  content((0, 0), anchor: "north-west", name: "cyl", uml-class(
    "Cylinder",
    70,
    attrs: (
      "# R1: int",
      "# H: int",
      // Статический атрибут подчеркивается.
      underline("# pi: double = 3.141592653589793 {readOnly}"),
    ),
    ops: (
      "+ Cylinder(r1: int, h: int)",
      "+ ~Cylinder()",
      "+ info(): string",
      "+ calculate(): double",
    ),
  ))
  content((165, 0), anchor: "north-east", name: "hollow", uml-class(
    "HollowCylinder",
    80,
    attrs: ("− R2: int",),
    ops: (
      "+ HollowCylinder(r1: int, h: int, r2: int)",
      "+ info(): string",
      "+ calculate(): double",
    ),
  ))
  content((0, -85), anchor: "north-west", name: "calc", uml-class(
    "Calculate",
    106,
    attrs: (),
    ops: (
      "+ Calculate(parent: QObject* = nullptr)",
      "+ solidArea(r1: int, h: int): double «invokable»",
      "+ hollowArea(r1: int, h: int, r2: int): double «invokable»",
    ),
  ))
  content((rel: (14, 0), to: "calc.east"), anchor: "west", name: "qobj", uml-class(
    "QObject",
    45,
    note: "(модуль Qt Core)",
  ))

  // Обобщения.
  line(("hollow.west", "|-", (0, -14)), ("cyl.east", "|-", (0, -14)), mark: (end: hollow))
  line("calc.east", "qobj.west", mark: (end: hollow))

  // Зависимости: методы solidArea и hollowArea создают объекты цилиндров.
  let dep = (stroke: _dashed, mark: (end: (symbol: "straight")))
  line(("calc.north", "-|", (30, 0)), ("cyl.south", "-|", (30, 0)), ..dep, name: "dep-cyl")
  label((rel: (1.5, 0), to: "dep-cyl.mid"), [«create»], anchor: "west")
  let y = -68
  line(
    ("calc.north", "-|", (84, 0)),
    (84, y),
    ("hollow.south", "|-", (0, y)),
    "hollow.south",
    ..dep,
  )
  label((rel: (1.5, -8), to: "hollow.south"), [«create»], anchor: "west")
})

// ---------------------------------------------------------------------------
// Блок-схемы по ГОСТ 19.701-90. Стандартные направления потока (сверху вниз
// и слева направо) стрелками не обозначаются, остальные -- обозначаются.

#let _flow-text(w, body) = box(width: w * 1mm, {
  set par(first-line-indent: 0pt, justify: false, leading: 0.35em)
  set text(size: 12pt, hyphenate: false)
  align(center, body)
})

// Символ с центром в `c`, шириной `w` и высотой `h`.
#let _symbol(kind, c, w, h, body) = {
  import cetz.draw: *
  let (x, y) = c
  let (l, r, t, b) = (x - w / 2, x + w / 2, y + h / 2, y - h / 2)
  if kind == "terminator" {
    rect((l, b), (r, t), radius: h / 2)
  } else if kind == "process" {
    rect((l, b), (r, t))
  } else if kind == "decision" {
    line((x, t), (r, y), (x, b), (l, y), close: true)
  }
  let inner = if kind == "decision" { w / 2 + 4 } else { w - 6 }
  content(c, _flow-text(inner, body))
}

// Размеры символов, мм.
#let _w = 48 // процесс
#let _h = 18
#let _tw = 34 // терминатор
#let _th = 10
#let _dw = 54 // решение
#let _dh = 26
#let _gap = 8

// Конструктор Cylinder с главной линией в x = 0. Ветвь «Да» уходит вправо
// и возвращается на главную линию над символом «Конец».
#let _ctor-chart() = {
  import cetz.draw: *
  let y = 0
  _symbol("terminator", (0, y - _th / 2), _tw, _th, [Начало])
  y -= _th
  line((0, y), (0, y - _gap))
  y -= _gap
  _symbol("process", (0, y - _h / 2), _w, _h, [R1 = r1, H = h])
  y -= _h
  line((0, y), (0, y - _gap))
  y -= _gap

  let dy = y - _dh / 2
  _symbol("decision", (0, dy), _dw, _dh, [r1 ≤ 0 или h ≤ 0])
  y -= _dh

  // Ветвь «Да»: генерация исключения справа от решения.
  let bw = 40
  let bx = _dw / 2 + 8 + bw / 2
  line((_dw / 2, dy), (bx - bw / 2, dy))
  content((_dw / 2 + 1.5, dy + 1), text(size: 12pt)[Да], anchor: "south-west")
  _symbol("process", (bx, dy), bw, _h, [Генерация исключения invalid_argument])
  let join = y - _gap
  line((bx, dy - _h / 2), (bx, join), (0, join), mark: (end: (symbol: "straight", scale: 1.2)))

  // Ветвь «Нет».
  content((1.5, y - 1), text(size: 12pt)[Нет], anchor: "north-west")
  line((0, y), (0, join - _gap))
  y = join - _gap
  _symbol("terminator", (0, y - _th / 2), _tw, _th, [Конец])
}

// Метод Cylinder::calculate с главной линией в x = `x`.
#let _calc-chart(x) = {
  import cetz.draw: *
  let y = 0
  let blocks = (
    ("terminator", [Начало]),
    ("process", [S = 2π · R1 · (R1 + H)]),
    ("process", [Возврат S]),
    ("terminator", [Конец]),
  )
  for (i, (kind, body)) in blocks.enumerate() {
    if i > 0 {
      line((x, y), (x, y - _gap))
      y -= _gap
    }
    let (w, h) = if kind == "terminator" { (_tw, _th) } else { (_w, _h) }
    _symbol(kind, (x, y - h / 2), w, h, body)
    y -= h
  }
}

#let flowcharts = cetz.canvas(length: 1mm, {
  import cetz.draw: *
  set-style(stroke: _stroke)
  let x2 = 108
  let title(x, body) = content((x, 6), strong(body), anchor: "south")
  title(0, [Конструктор Cylinder])
  title(x2, [Метод Cylinder::calculate])
  _ctor-chart()
  _calc-chart(x2)
})

// ---------------------------------------------------------------------------

#show: appendices
#appendix[UML-диаграмма классов программного средства] <uml>

#v(1fr)
#align(center, uml-diagram)
#v(1fr)

#appendix[Блок-схема алгоритма работы метода родительского класса программного средства]

#v(1fr)
#align(center, flowcharts)
#v(1fr)
