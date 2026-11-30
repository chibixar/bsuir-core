#import "../lib.typ": *
#import "@local/typst-bsuir-core:1.18.8": *

#show: stp.with(numbering: "global", section-pagebreak: false)

#title-page(
  kind: "typical-calc",
  department: "теоретических основ электротехники",
  discipline: "Теория электрических цепей",
  number: 1,
  variant: "562101-24",
  topic: [Расчет сложной цепи синусоидального тока],
  student: (name: "Сороколетов Д.А.", group: "562201"),
  supervisor: "Хмыль А.А.",
)


// Размер схем: scale() в typst не меняет занимаемое место, поэтому вокруг уменьшенной
// схемы остаётся пустое поле. tight() обрезает блок по высоте видимой части
// (так же, как параметры above/minus у lab-figure в лабораторных работах).
#let fig-scale = 56%
#let lf(s: fig-scale, ..args) = {
  let body = args.pos().at(0)
  lab-figure(
    context {
      let h = measure(body).height
      block(width: 100%, height: s * h, align(center + horizon, body))
    },
    above: 0em,
    ..args.named(),
  )
}

// Комплексная арифметика из пакета (значения хранятся в полярной или прямоугольной форме)
#let cm = complex-math
#let rect = cm.rect
#let polar = cm.polar
#let add = cm.add
#let sub = cm.sub
#let mul = cm.mul
#let div = cm.div
#let cj = cm.conjugate
#let neg(c) = cm.mul(c, rect(-1, 0))
#let rc(c) = cm.to-rect(c)
#let pl(c) = cm.to-polar(c)
// Форматированные представления комплексного числа
#let both(c, d: 3) = cm.display-complex(c, p-digits: d, r-digits: d).both
#let pol(c, d: 3) = cm.display-complex(c, p-digits: d, r-digits: d).polar
#let rec(c, d: 3) = cm.display-complex(c, p-digits: d, r-digits: d).rect
#let n(x, d: 3) = _fmt(x, digits: d)

// Карточка задания, шифр студента 562101-24
// (https://www.bsuir.by/ru/kaf-toe/zadaniya-k-tipovym-raschetam)
#let br = (
  (n: 1, s: 3, e: 1, R: 0, XL: 93, XC: 0, Em: 0, Ea: 0, Jm: 1, Ja: 136),
  (n: 2, s: 1, e: 4, R: 0, XL: 0, XC: 95, Em: 0, Ea: 0, Jm: 0, Ja: 0),
  (n: 3, s: 4, e: 6, R: 37, XL: 0, XC: 0, Em: 0, Ea: 0, Jm: 0, Ja: 0),
  (n: 4, s: 6, e: 2, R: 76, XL: 0, XC: 15, Em: 0, Ea: 0, Jm: 0, Ja: 0),
  (n: 5, s: 2, e: 5, R: 0, XL: 77, XC: 29, Em: 59, Ea: 333, Jm: 0, Ja: 0),
  (n: 6, s: 5, e: 3, R: 46, XL: 0, XC: 0, Em: 0, Ea: 0, Jm: 0, Ja: 0),
  (n: 7, s: 1, e: 2, R: 0, XL: 27, XC: 0, Em: 0, Ea: 0, Jm: 0, Ja: 0),
)
#let Zs = br.map(b => rect(b.R, b.XL - b.XC))
#let (Z1, Z2, Z3, Z4, Z5, Z6, Z7) = Zs
#let E5 = polar(59, 333)
#let J1 = polar(1, 136)

// Преобразование источника тока и свертка последовательных ветвей
#let E01 = mul(J1, Z1)
#let E-B = add(E5, E01)
#let Z-A = add(add(Z2, Z3), Z4)      // ветви 2, 3, 4 (путь 1-4-6-2)
#let Z-B = add(add(Z5, Z6), Z1)      // ветви 5, 6, 1 (путь 2-5-3-1)
#let Y-A = div(rect(1, 0), Z-A)
#let Y-B = div(rect(1, 0), Z-B)
#let Y7 = div(rect(1, 0), Z7)
#let U12 = div(mul(E-B, Y-B), add(add(Y-A, Y7), Y-B))
#let I-B = div(sub(E-B, U12), Z-B)
#let I-A = div(U12, Z-A)
#let I7 = div(U12, Z7)
#let I2 = I-A
#let I3 = I-A
#let I4 = I-A
#let I5 = I-B
#let I6 = I-B
#let I1 = sub(I-B, J1)

// Баланс мощностей
#let U-J1 = neg(mul(Z1, I1))               // напряжение на источнике тока: V1 - V3
#let S-E5 = mul(E5, cj(I5))
#let S-J1 = mul(U-J1, cj(J1))
#let S-src = add(S-E5, S-J1)
#let Is = (I1, I2, I3, I4, I5, I6, I7)
#let S-k(k) = {
  let m = pl(Is.at(k - 1)).mag
  rect(rc(Zs.at(k - 1)).re * m * m, rc(Zs.at(k - 1)).im * m * m)
}
#let S-load = (1, 2, 3, 4, 5, 6, 7).map(S-k).fold(rect(0, 0), add)

// Метод эквивалентного генератора (ветвь 7, узлы 1 и 2)
#let Uxx = div(mul(E-B, Y-B), add(Y-A, Y-B))
#let Zg = div(mul(Z-A, Z-B), add(Z-A, Z-B))
#let I7-meg = div(Uxx, add(Zg, Z7))
#let Ikz = div(Uxx, Zg)

// Потенциалы узлов для топографической диаграммы (потенциал узла 2 принят равным нулю)
#let V2 = rect(0, 0)
#let V5 = sub(add(V2, E5), mul(Z5, I5))
#let V3 = sub(V5, mul(Z6, I6))
#let V1 = sub(V3, mul(Z1, I1))
#let V4 = sub(V1, mul(Z2, I2))
#let V6 = sub(V4, mul(Z3, I3))

= Исходные данные

Исходные данные варианта представлены в таблице @src-table.

#figure(
  caption: [Исходные данные варианта 562101-24],
  table(
    columns: (auto,) * 9,
    align: center + horizon,
    table.header(
      table.cell(rowspan: 2)[Номер ветви],
      table.cell(rowspan: 2)[Начало–конец],
      table.cell(colspan: 3)[Сопротивления, Ом],
      table.cell(colspan: 2)[Источник ЭДС],
      table.cell(colspan: 2)[Источник тока],
      [$R$], [$X_L$], [$X_C$], [Мод., В], [Арг., $degree$], [Мод., А], [Арг., $degree$],
    ),
    ..br.map(b => ([#b.n], [#b.s–#b.e], [#b.R], [#b.XL], [#b.XC], [#b.Em], [#b.Ea], [#b.Jm], [#b.Ja])).flatten(),
  ),
) <src-table>

Необходимо найти токи в ветвях, составить баланс мощностей, построить векторную диаграмму токов и топографическую диаграмму напряжений и найти ток в ветви 7 методом эквивалентного генератора.

Расшифровка задания выполнена по таблице: узлы соединены ветвями в соответствии с колонкой «начало–конец», в каждую ветвь последовательно включены элементы $R$, $L$, $C$ и источник ЭДС, источник тока подключён параллельно ветви. Положительные направления токов, ЭДС и тока источника совпадают с направлением от начала ветви к её концу. Схема цепи показана на рисунке @src-circuit.

// Основная схема; режим: "full" — исходная, "xx" — холостой ход ветви 7,
// "zg" — схема для входного сопротивления (ЭДС закорочена, источник тока разорван)
#let main-circuit(mode: "full") = circuit-better(scale-factor: fig-scale, {
  import zap: *
  let full = mode == "full"
  let show-j = mode != "zg"
  let arr(x) = if full { x } else { none }

  node-better("3", (0, 8), label: (content: "3", anchor: "top-left"), visible: true)
  node-better("1", (8, 8), label: (content: "1", anchor: "bottom-left"), visible: true)
  node-better("4", (16, 8), label: (content: "4", anchor: "top-right"), visible: true)
  node-better("6", (16, 0), label: (content: "6", anchor: "bottom-right"), visible: true)
  node-better("2", (8, 0), label: (content: "2", anchor: "bottom-left"), visible: true)
  node-better("5", (0, 0), label: (content: "5", anchor: "bottom-left"), visible: true)

  // Ветвь 1 (3 → 1): L1; J1 параллельно ветви
  inductor-better("L1", "3", "1", label: (content: $L_1$, anchor: "top"), arrow-label: arr($dot(I)_1$), arrow-side: "bottom", arrow-dir: "forward")
  if show-j {
    wire("3", (0, 11))
    jsource-better("J1", (0, 11), (8, 11), arrow-dir: "forward", label: (content: $dot(J)_1$, anchor: "top"))
    wire((8, 11), "1")
  }
  // Ветвь 2 (1 → 4): C2
  capacitor-better("C2", "1", "4", label: (content: $C_2$, anchor: "top"), arrow-label: arr($dot(I)_2$), arrow-side: "bottom", arrow-dir: "forward")
  // Ветвь 3 (4 → 6): R3
  resistor-better("R3", "4", "6", label: (content: $R_3$, anchor: "right"), arrow-label: arr($dot(I)_3$), arrow-side: "left", arrow-dir: "forward")
  // Ветвь 4 (6 → 2): R4, C4
  resistor-better("R4", "6", (12, 0), label: (content: $R_4$, anchor: "bottom"), arrow-label: arr($dot(I)_4$), arrow-side: "top", arrow-dir: "forward")
  capacitor-better("C4", (12, 0), "2", label: (content: $C_4$, anchor: "bottom"))
  // Ветвь 5 (2 → 5): E5, L5, C5
  if mode == "zg" {
    wire("2", (6, 0))
  } else {
    source-better("E5", "2", (6, 0), arrow-dir: "forward", label: (content: $dot(E)_5$, anchor: "top"))
  }
  inductor-better("L5", (6, 0), (3, 0), label: (content: $L_5$, anchor: "bottom"), arrow-label: arr($dot(I)_5$), arrow-side: "top", arrow-dir: "forward")
  capacitor-better("C5", (3, 0), "5", label: (content: $C_5$, anchor: "bottom"))
  // Ветвь 6 (5 → 3): R6
  resistor-better("R6", "5", "3", label: (content: $R_6$, anchor: "right"), arrow-label: arr($dot(I)_6$), arrow-side: "left", arrow-dir: "forward")
  // Ветвь 7 (1 → 2): L7 или разрыв
  if full {
    inductor-better("L7", "1", "2", label: (content: $L_7$, anchor: "right"), arrow-label: $dot(I)_7$, arrow-side: "left", arrow-dir: "forward")
  } else if mode == "xx" {
    open-branch-better("XX", "1", "2", label: $dot(U)_"хх"$, arrow-side: "right", arrow-dir: "forward", show-terminals: true)
  } else {
    open-branch-better("ZG", "1", "2", label: $dot(Z)_г$, arrow-side: "right", arrow-dir: "forward", show-terminals: true)
  }
})

#lf(
  caption: [Исходная схема электрической цепи],
  main-circuit(mode: "full"),
) <src-circuit>

= Расчет токов методом преобразования

Комплексные сопротивления ветвей ($dot(Z)_k = R_k + j X_(L k) - j X_(C k)$):
$ dot(Z)_1 = j X_(L 1) = #rec(Z1, d: 0) " Ом"; quad dot(Z)_2 = -j X_(C 2) = #rec(Z2, d: 0) " Ом"; $
$ dot(Z)_3 = R_3 = #rec(Z3, d: 0) " Ом"; quad dot(Z)_4 = R_4 - j X_(C 4) = #rec(Z4, d: 0) " Ом"; $
$ dot(Z)_5 = j X_(L 5) - j X_(C 5) = #rec(Z5, d: 0) " Ом"; quad dot(Z)_6 = R_6 = #rec(Z6, d: 0) " Ом"; $
$ dot(Z)_7 = j X_(L 7) = #rec(Z7, d: 0) " Ом". $

Комплексные ЭДС и ток источников:
$ dot(E)_5 = 59 e^(j 333 degree) = #rec(E5) " В"; $
$ dot(J)_1 = 1 e^(j 136 degree) = #rec(J1) " А". $

Преобразуем источник тока $dot(J)_1$ в источник ЭДС $dot(E)_01$, направленный так же, как $dot(J)_1$ (от узла 3 к узлу 1):
$ dot(E)_01 = dot(J)_1 dot(Z)_1 = #pol(J1) dot #pol(Z1), $
$ dot(E)_01 = #both(E01) " В". $

Последовательно соединённые ветви 5, 6 и 1 (путь $2 -> 5 -> 3 -> 1$) заменим эквивалентной ветвью с сопротивлением $dot(Z)_561$ и ЭДС $dot(E)_561$, ветви 2, 3 и 4 (путь $1 -> 4 -> 6 -> 2$) — ветвью с сопротивлением $dot(Z)_234$:
$ dot(Z)_561 = dot(Z)_5 + dot(Z)_6 + dot(Z)_1 = #rec(Z5, d: 0) + #rec(Z6, d: 0) + #rec(Z1, d: 0), $
$ dot(Z)_561 = #both(Z-B) " Ом"; $
$ dot(Z)_234 = dot(Z)_2 + dot(Z)_3 + dot(Z)_4 = #rec(Z2, d: 0) + #rec(Z3, d: 0) + (#rec(Z4, d: 0)), $
$ dot(Z)_234 = #both(Z-A) " Ом"; $
$ dot(E)_561 = dot(E)_5 + dot(E)_01 = #rec(E5) + (#rec(E01)), $
$ dot(E)_561 = #both(E-B) " В". $

Получена схема с двумя узлами 1 и 2 (рисунок @two-node).

#lf(
  caption: [Преобразованная схема с двумя узлами],
  circuit-better(scale-factor: fig-scale, {
    import zap: *

    node-better("1", (8, 8), label: (content: "1", anchor: "top"), visible: true)
    node-better("2", (8, 0), label: (content: "2", anchor: "bottom"), visible: true)

    // Левая ветвь: 2 → 1 (Z561, E561)
    wire("2", (1, 0))
    node-better("l1", (1, 1.8))
    node-better("l2", (1, 6.2))
    source-better("E561", (1, 0), "l1", arrow-dir: "forward", label: (content: $dot(E)_561$, anchor: "left"))
    resistor-better("Z561", "l1", "l2", label: (content: $dot(Z)_561$, anchor: "left"), arrow-label: $dot(I)_561$, arrow-side: "right", arrow-dir: "forward")
    wire("l2", (1, 8))
    wire((1, 8), "1")

    // Средняя ветвь: 1 → 2 (Z7)
    resistor-better("Z7", "1", "2", label: (content: $dot(Z)_7$, anchor: "right"), arrow-label: $dot(I)_7$, arrow-side: "left", arrow-dir: "forward")

    // Правая ветвь: 1 → 2 (Z234)
    wire("1", (15, 8))
    resistor-better("Z234", (15, 8), (15, 0), label: (content: $dot(Z)_234$, anchor: "right"), arrow-label: $dot(I)_234$, arrow-side: "left", arrow-dir: "forward")
    wire((15, 0), "2")
  }),
) <two-node>

Напряжение между узлами 1 и 2 найдём методом двух узлов:
$ dot(U)_12 = (dot(E)_561 dot(Y)_561) / (dot(Y)_561 + dot(Y)_7 + dot(Y)_234), $
где $dot(Y)_561 = 1 / dot(Z)_561 = #both(Y-B, d: 4) " См"$, $dot(Y)_7 = 1 / dot(Z)_7 = #both(Y7, d: 4) " См"$, $dot(Y)_234 = 1 / dot(Z)_234 = #both(Y-A, d: 4) " См"$. Тогда
$ dot(U)_12 = #both(U12) " В". $

Токи в ветвях преобразованной схемы:
$ dot(I)_561 = (dot(E)_561 - dot(U)_12) / dot(Z)_561 = #both(I-B) " А"; $
$ dot(I)_234 = dot(U)_12 / dot(Z)_234 = #both(I-A) " А"; $
$ dot(I)_7 = dot(U)_12 / dot(Z)_7 = #both(I7) " А". $

Возвращаемся к исходной схеме. В ветвях 5, 6 и 2, 3, 4 нет источников тока, поэтому
$ dot(I)_5 = dot(I)_6 = dot(I)_561, quad dot(I)_2 = dot(I)_3 = dot(I)_4 = dot(I)_234. $

Ток $dot(I)_1$ найдём по первому закону Кирхгофа для узла 3: $dot(I)_6 = dot(I)_1 + dot(J)_1$, откуда
$ dot(I)_1 = dot(I)_6 - dot(J)_1 = #rec(I6) - (#rec(J1)), $
$ dot(I)_1 = #both(I1) " А". $

Проверка по первому закону Кирхгофа для узла 1: $dot(I)_561 = dot(I)_2 + dot(I)_7$,
$ #rec(I-B) = #rec(add(I2, I7)). $

= Составление баланса мощностей

Комплексная мощность источников определяется как $dot(S) = dot(E) dot(I)^*$ для источника ЭДС и $dot(S) = dot(U)_J dot(J)^*$ для источника тока, где $dot(U)_J = dot(V)_1 - dot(V)_3 = -dot(Z)_1 dot(I)_1$ — напряжение на источнике тока по направлению $dot(J)_1$:
$ dot(U)_J = -dot(Z)_1 dot(I)_1 = #both(U-J1) " В"; $
$ dot(S)_(E 5) = dot(E)_5 dot(I)_5^* = #both(S-E5) " ВА"; $
$ dot(S)_J = dot(U)_J dot(J)_1^* = #both(S-J1) " ВА"; $
$ dot(S)_"ист" = dot(S)_(E 5) + dot(S)_J = #rec(S-src) " ВА". $

Мощность, потребляемая приёмниками:
$ dot(S)_"пр" = sum_(k=1)^7 dot(Z)_k I_k^2 = #rec(S-load) " ВА". $

Активные и реактивные мощности источников и приёмников равны:
$ P_"ист" = #n(rc(S-src).re) " Вт" = P_"пр" = #n(rc(S-load).re) " Вт"; $
$ Q_"ист" = #n(rc(S-src).im) " вар" = Q_"пр" = #n(rc(S-load).im) " вар". $

= Определение тока в ветви 7 методом эквивалентного генератора

Ток в ветви 7 найдём по формуле
$ dot(I)_7 = (dot(U)_"хх" + dot(E)_7) / (dot(Z)_г + dot(Z)_7), $
где $dot(U)_"хх"$ — напряжение холостого хода между узлами 1 и 2 при отключённой ветви 7, $dot(Z)_г$ — входное сопротивление пассивной цепи относительно этих узлов, в ветви 7 источника ЭДС нет ($dot(E)_7 = 0$). Источник тока $dot(J)_1$ подключён параллельно ветви 1 и поэтому остаётся в схеме (рисунок @xx-circuit).

#lf(
  caption: [Схема для определения напряжения холостого хода],
  main-circuit(mode: "xx"),
) <xx-circuit>

При разомкнутой ветви 7 остаётся один контур из ветвей 234 и 561, в котором действует ЭДС $dot(E)_561$:
$ dot(U)_"хх" = (dot(E)_561 dot(Y)_561) / (dot(Y)_561 + dot(Y)_234), $
$ dot(U)_"хх" = #both(Uxx) " В". $

Для определения $dot(Z)_г$ источник ЭДС закорачиваем, источник тока разрываем (рисунок @zg-circuit).

#lf(
  caption: [Схема для определения входного сопротивления],
  main-circuit(mode: "zg"),
) <zg-circuit>

Относительно зажимов 1 и 2 параллельно соединены ветви 234 и 561:
$ dot(Z)_г = (dot(Z)_234 dot(Z)_561) / (dot(Z)_234 + dot(Z)_561), $
$ dot(Z)_г = (#rec(Z-A)) dot (#rec(Z-B)) / (#rec(Z-A) + #rec(Z-B)), $
$ dot(Z)_г = #both(Zg) " Ом". $

Ток в ветви 7:
$ dot(I)_7 = dot(U)_"хх" / (dot(Z)_г + dot(Z)_7) = #pol(Uxx) / (#rec(Zg) + #rec(Z7, d: 0)), $
$ dot(I)_7 = #both(I7-meg) " А". $

Результат совпадает с током $dot(I)_7 = #pol(I7)$ А, найденным методом преобразования. Ток короткого замыкания в ветви 7:
$ dot(I)_"кз" = dot(U)_"хх" / dot(Z)_г = #both(Ikz) " А". $

= Векторная диаграмма токов и топографическая диаграмма напряжений

Примем потенциал узла 2 равным нулю. Потенциалы остальных узлов найдём обходом контура $2 -> 5 -> 3 -> 1 -> 4 -> 6 -> 2$ по закону Ома для ветвей:
$ dot(V)_5 = dot(E)_5 - dot(Z)_5 dot(I)_5 = #both(V5) " В"; $
$ dot(V)_3 = dot(V)_5 - dot(Z)_6 dot(I)_6 = #both(V3) " В"; $
$ dot(V)_1 = dot(V)_3 - dot(Z)_1 dot(I)_1 = #both(V1) " В"; $
$ dot(V)_4 = dot(V)_1 - dot(Z)_2 dot(I)_2 = #both(V4) " В"; $
$ dot(V)_6 = dot(V)_4 - dot(Z)_3 dot(I)_3 = #both(V6) " В". $

Контроль замыкания контура: $dot(V)_6 - dot(V)_2 = dot(Z)_4 dot(I)_4 = #both(mul(Z4, I4)) " В"$. Потенциал узла 1 совпадает с $dot(U)_12 = #rec(U12) " В"$.

Масштабы диаграмм: напряжений — 5 В в одной клетке (рисунок @topo-diagram), токов — 0,125 А в одной клетке (рисунок @vector-diagram-i). На диаграмме напряжений вектор $dot(U)_(a b)$ направлен от точки $b$ к точке $a$. Ток $dot(I)_561$ построен как сумма $dot(I)_234 + dot(I)_7$ (первый закон Кирхгофа для узла 1), а также как сумма $dot(I)_1 + dot(J)_1$ (узел 3).

#let sc(c, k) = (rc(c).re / k, rc(c).im / k)
#let p2 = (0, 0)
#let p5 = sc(V5, 5)
#let p3 = sc(V3, 5)
#let p1 = sc(V1, 5)
#let p4 = sc(V4, 5)
#let p6 = sc(V6, 5)
#let i234 = sc(I2, 0.125)
#let i561 = sc(I5, 0.125)
#let i1 = sc(I1, 0.125)

#lf(
  s: 70%,
  caption: [Топографическая диаграмма напряжений],
  scale(70%, vector-diagram(
    voltages: (
      (start: p2, end: p5, label: $dot(U)_52$, anchor: "south"),
      (start: p5, end: p3, label: $dot(U)_35$, anchor: "south"),
      (start: p3, end: p1, label: $dot(U)_13$, anchor: "north"),
      (start: p1, end: p4, label: $dot(U)_41$, anchor: "north"),
      (start: p4, end: p6, label: $dot(U)_64$, anchor: "south"),
      (start: p6, end: p2, label: $dot(U)_26$, anchor: "north"),
    ),
    sum-voltage: (enabled: false),
    axes: (x: (-1, 15), y: (-4, 2)),
    scale-label-pos: "end",
    voltage-scale: (value: 5, unit: "В"),
  )),
) <topo-diagram>

#lf(
  s: 70%,
  caption: [Векторная диаграмма токов],
  scale(70%, vector-diagram(
    currents: (
      (start: (0, 0), end: i234, label: $dot(I)_234$, anchor: "north-west"),
      (start: i234, end: i561, label: $dot(I)_7$, anchor: "north"),
      (start: (0, 0), end: i561, label: $dot(I)_561$, anchor: "east"),
      (start: (0, 0), end: i1, label: $dot(I)_1$, anchor: "south"),
      (start: i1, end: i561, label: $dot(J)_1$, anchor: "west"),
    ),
    sum-current: (enabled: false),
    axes: (x: (-7, 3), y: (-8, 7)),
    scale-label-pos: "end",
    current-scale: (value: 0.125, unit: "А"),
  )),
) <vector-diagram-i>

= Таблица ответов

#figure(
  caption: [Результаты расчета варианта 562101-24],
  table(
    columns: (auto, auto, auto, auto),
    align: center + horizon,
    table.header([Величина], [Показательная форма], [Алгебраическая форма], [Единица]),
    ..(
      ([$dot(I)_1$], I1, [А]),
      ([$dot(I)_2$], I2, [А]),
      ([$dot(I)_3$], I3, [А]),
      ([$dot(I)_4$], I4, [А]),
      ([$dot(I)_5$], I5, [А]),
      ([$dot(I)_6$], I6, [А]),
      ([$dot(I)_7$], I7, [А]),
      ([$dot(I)_"кз"$], Ikz, [А]),
      ([$dot(U)_"хх"$], Uxx, [В]),
      ([$dot(Z)_г$], Zg, [Ом]),
      ([$dot(S)_"ист"$], S-src, [ВА]),
    ).map(r => (r.at(0), [$#pol(r.at(1))$], [$#rec(r.at(1))$], r.at(2))).flatten(),
  ),
) <answers>
