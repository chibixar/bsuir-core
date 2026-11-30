#import "../lib.typ": *
#import "@local/typst-bsuir-core:1.18.8": *

#show: stp.with(numbering: "global", section-pagebreak: false)

#title-page(
  kind: "typical-calc",
  department: "теоретических основ электротехники",
  discipline: "Теория электрических цепей",
  number: 1,
  variant: "562101-25",
  topic: [Расчет сложной цепи синусоидального тока],
  student: (name: "Сосновский Т.И.", group: "562201"),
  supervisor: "Хмыль А.А.",
)


// Размер схем: scale() в typst не меняет занимаемое место, поэтому вокруг уменьшенной
// схемы остаётся пустое поле. tight() обрезает блок по высоте видимой части
// (так же, как параметры above/minus у lab-figure в лабораторных работах).
#let fig-scale = 54%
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

// Карточка задания, шифр студента 562101-25
// (https://www.bsuir.by/ru/kaf-toe/zadaniya-k-tipovym-raschetam)
#let br = (
  (n: 1, s: 6, e: 2, R: 0, XL: 19, XC: 0, Em: 0, Ea: 0, Jm: 0, Ja: 0),
  (n: 2, s: 2, e: 1, R: 0, XL: 67, XC: 0, Em: 0, Ea: 0, Jm: 0, Ja: 0),
  (n: 3, s: 1, e: 3, R: 61, XL: 0, XC: 92, Em: 0, Ea: 0, Jm: 0, Ja: 0),
  (n: 4, s: 3, e: 5, R: 99, XL: 0, XC: 0, Em: 0, Ea: 0, Jm: 0, Ja: 0),
  (n: 5, s: 5, e: 4, R: 0, XL: 0, XC: 59, Em: 0, Ea: 0, Jm: 0, Ja: 0),
  (n: 6, s: 4, e: 6, R: 0, XL: 29, XC: 64, Em: 0, Ea: 0, Jm: 6, Ja: 315),
  (n: 7, s: 2, e: 5, R: 47, XL: 0, XC: 0, Em: 94, Ea: 36, Jm: 0, Ja: 0),
)
#let Zs = br.map(b => rect(b.R, b.XL - b.XC))
#let (Z1, Z2, Z3, Z4, Z5, Z6, Z7) = Zs
#let E7 = polar(94, 36)
#let J6 = polar(6, 315)

// Преобразование источника тока и свертка последовательных ветвей
#let E06 = mul(J6, Z6)
#let Z-B = add(add(Z5, Z6), Z1)      // ветви 5, 6, 1 (путь 5-4-6-2)
#let Z-A = add(add(Z2, Z3), Z4)      // ветви 2, 3, 4 (путь 2-1-3-5)
#let Y-A = div(rect(1, 0), Z-A)
#let Y-B = div(rect(1, 0), Z-B)
#let Y7 = div(rect(1, 0), Z7)
#let U25 = div(sub(mul(E06, Y-B), mul(E7, Y7)), add(add(Y-A, Y7), Y-B))
#let I-B = div(sub(E06, U25), Z-B)
#let I-A = div(U25, Z-A)
#let I7 = div(add(U25, E7), Z7)
#let I1 = I-B
#let I2 = I-A
#let I3 = I-A
#let I4 = I-A
#let I5 = I-B
#let I6 = sub(I-B, J6)

// Баланс мощностей
#let U-J6 = neg(mul(Z6, I6))               // напряжение на источнике тока: V6 - V4
#let S-E7 = mul(E7, cj(I7))
#let S-J6 = mul(U-J6, cj(J6))
#let S-src = add(S-E7, S-J6)
#let Is = (I1, I2, I3, I4, I5, I6, I7)
#let S-k(k) = {
  let m = pl(Is.at(k - 1)).mag
  rect(rc(Zs.at(k - 1)).re * m * m, rc(Zs.at(k - 1)).im * m * m)
}
#let S-load = (1, 2, 3, 4, 5, 6, 7).map(S-k).fold(rect(0, 0), add)

// Метод эквивалентного генератора (ветвь 4, узлы 3 и 5)
#let Z-23 = add(Z2, Z3)
#let Z-par = div(mul(Z7, Z-B), add(Z7, Z-B))
#let Uxx = div(sub(mul(E06, Y-B), mul(E7, Y7)), add(Y7, Y-B))
#let Zg = add(Z-23, Z-par)
#let I4-meg = div(Uxx, add(Zg, Z4))
#let Ikz = div(Uxx, Zg)

// Потенциалы узлов для топографической диаграммы (потенциал узла 5 принят равным нулю)
#let V5 = rect(0, 0)
#let V4 = sub(V5, mul(Z5, I5))
#let V6 = sub(V4, mul(Z6, I6))
#let V2 = sub(V6, mul(Z1, I1))
#let V1 = sub(V2, mul(Z2, I2))
#let V3 = sub(V1, mul(Z3, I3))

= Исходные данные

Исходные данные варианта представлены в таблице @src-table.

#figure(
  caption: [Исходные данные варианта 562101-25],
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

Необходимо найти токи в ветвях, составить баланс мощностей, построить векторную диаграмму токов и топографическую диаграмму напряжений и найти ток в ветви 4 методом эквивалентного генератора.

Расшифровка задания выполнена по таблице: узлы соединены ветвями в соответствии с колонкой «начало–конец», в каждую ветвь последовательно включены элементы $R$, $L$, $C$ и источник ЭДС, источник тока подключён параллельно ветви. Положительные направления токов, ЭДС и тока источника совпадают с направлением от начала ветви к её концу. Схема цепи показана на рисунке @src-circuit.

// Основная схема; режим: "full" — исходная, "xx" — холостой ход ветви 4,
// "zg" — схема для входного сопротивления (ЭДС закорочены, источник тока разорван)
#let main-circuit(mode: "full") = circuit-better(scale-factor: fig-scale, {
  import zap: *
  let full = mode == "full"
  let show-j = mode != "zg"
  let arr(x) = if full { x } else { none }

  node-better("6", (0, 8), label: (content: "6", anchor: "top-left"), visible: true)
  node-better("2", (8, 8), label: (content: "2", anchor: "top"), visible: true)
  node-better("1", (16, 8), label: (content: "1", anchor: "top-right"), visible: true)
  node-better("3", (16, 0), label: (content: "3", anchor: "bottom-right"), visible: true)
  node-better("5", (8, 0), label: (content: "5", anchor: "bottom-right"), visible: true)
  node-better("4", (0, 0), label: (content: "4", anchor: "bottom-left"), visible: true)

  // Ветвь 1 (6 → 2): L1
  inductor-better("L1", "6", "2", label: (content: $L_1$, anchor: "top"), arrow-label: arr($dot(I)_1$), arrow-side: "bottom", arrow-dir: "forward")
  // Ветвь 2 (2 → 1): L2
  inductor-better("L2", "2", "1", label: (content: $L_2$, anchor: "top"), arrow-label: arr($dot(I)_2$), arrow-side: "bottom", arrow-dir: "forward")
  // Ветвь 3 (1 → 3): R3, C3
  resistor-better("R3", "1", (16, 4), label: (content: $R_3$, anchor: "right"), arrow-label: arr($dot(I)_3$), arrow-side: "left", arrow-dir: "forward")
  capacitor-better("C3", (16, 4), "3", label: (content: $C_3$, anchor: "right"))
  // Ветвь 4 (3 → 5): R4 или разрыв
  if full {
    resistor-better("R4", "3", "5", label: (content: $R_4$, anchor: "bottom"), arrow-label: $dot(I)_4$, arrow-side: "top", arrow-dir: "forward")
  } else if mode == "xx" {
    open-branch-better("XX", "3", "5", label: $dot(U)_"хх"$, arrow-side: "top", arrow-dir: "forward", show-terminals: true)
  } else {
    open-branch-better("ZG", "3", "5", label: $dot(Z)_г$, arrow-side: "top", arrow-dir: "forward", show-terminals: true)
  }
  // Ветвь 5 (5 → 4): C5
  capacitor-better("C5", "5", "4", label: (content: $C_5$, anchor: "bottom"), arrow-label: arr($dot(I)_5$), arrow-side: "top", arrow-dir: "forward")
  // Ветвь 6 (4 → 6): L6, C6; J6 параллельно ветви
  inductor-better("L6", "4", (0, 4), label: (content: $L_6$, anchor: "right"), arrow-label: arr($dot(I)_6$), arrow-side: "left", arrow-dir: "forward")
  capacitor-better("C6", (0, 4), "6", label: (content: $C_6$, anchor: "right"))
  if show-j {
    wire("4", (-3, 0))
    jsource-better("J6", (-3, 0), (-3, 8), arrow-dir: "forward", label: (content: $dot(J)_6$, anchor: "left"))
    wire((-3, 8), "6")
  }
  // Ветвь 7 (2 → 5): E7, R7
  if mode == "zg" {
    resistor-better("R7", "2", "5", label: (content: $R_7$, anchor: "right"))
  } else {
    node-better("n7", (8, 4))
    source-better("E7", "2", "n7", arrow-dir: "forward", label: (content: $dot(E)_7$, anchor: "left"))
    resistor-better("R7", "n7", "5", label: (content: $R_7$, anchor: "right"), arrow-label: arr($dot(I)_7$), arrow-side: "left", arrow-dir: "forward")
  }
})

#lf(
  caption: [Исходная схема электрической цепи],
  main-circuit(mode: "full"),
) <src-circuit>

= Расчет токов методом преобразования

Комплексные сопротивления ветвей ($dot(Z)_k = R_k + j X_(L k) - j X_(C k)$):
$ dot(Z)_1 = j X_(L 1) = #rec(Z1, d: 0) " Ом"; quad dot(Z)_2 = j X_(L 2) = #rec(Z2, d: 0) " Ом"; $
$ dot(Z)_3 = R_3 - j X_(C 3) = #rec(Z3, d: 0) " Ом"; quad dot(Z)_4 = R_4 = #rec(Z4, d: 0) " Ом"; $
$ dot(Z)_5 = -j X_(C 5) = #rec(Z5, d: 0) " Ом"; quad dot(Z)_6 = j X_(L 6) - j X_(C 6) = #rec(Z6, d: 0) " Ом"; $
$ dot(Z)_7 = R_7 = #rec(Z7, d: 0) " Ом". $

Комплексные ЭДС и ток источников:
$ dot(E)_7 = 94 e^(j 36 degree) = #rec(E7) " В"; $
$ dot(J)_6 = 6 e^(-j 45 degree) = #rec(J6) " А". $

Преобразуем источник тока $dot(J)_6$ в источник ЭДС $dot(E)_06$, направленный так же, как $dot(J)_6$ (от узла 4 к узлу 6):
$ dot(E)_06 = dot(J)_6 dot(Z)_6 = #pol(J6) dot #pol(Z6), $
$ dot(E)_06 = #both(E06) " В". $

Последовательно соединённые ветви 5, 6 и 1 (путь $5 -> 4 -> 6 -> 2$) и ветви 2, 3 и 4 (путь $2 -> 1 -> 3 -> 5$) заменим эквивалентными:
$ dot(Z)_516 = dot(Z)_5 + dot(Z)_6 + dot(Z)_1 = #rec(Z5, d: 0) + (#rec(Z6, d: 0)) + #rec(Z1, d: 0) = #both(Z-B) " Ом"; $
$ dot(Z)_234 = dot(Z)_2 + dot(Z)_3 + dot(Z)_4 = #rec(Z2, d: 0) + (#rec(Z3, d: 0)) + #rec(Z4, d: 0) = #both(Z-A) " Ом". $

Получена схема с двумя узлами 2 и 5 (рисунок @two-node). ЭДС $dot(E)_06$ действует в ветви 516 по направлению $5 -> 2$, ЭДС $dot(E)_7$ — в ветви 7 по направлению $2 -> 5$.

#lf(
  caption: [Преобразованная схема с двумя узлами],
  circuit-better(scale-factor: fig-scale, {
    import zap: *

    node-better("2", (8, 8), label: (content: "2", anchor: "top"), visible: true)
    node-better("5", (8, 0), label: (content: "5", anchor: "bottom"), visible: true)

    // Левая ветвь: 5 → 2 (Z516, E06)
    wire("5", (1, 0))
    node-better("l1", (1, 1.8))
    node-better("l2", (1, 6.2))
    source-better("E06", (1, 0), "l1", arrow-dir: "forward", label: (content: $dot(E)_06$, anchor: "left"))
    resistor-better("Z516", "l1", "l2", label: (content: $dot(Z)_516$, anchor: "left"), arrow-label: $dot(I)_516$, arrow-side: "right", arrow-dir: "forward")
    wire("l2", (1, 8))
    wire((1, 8), "2")

    // Средняя ветвь: 2 → 5 (E7, Z7)
    node-better("n7", (8, 4))
    source-better("E7", "2", "n7", arrow-dir: "forward", label: (content: $dot(E)_7$, anchor: "left"))
    resistor-better("Z7", "n7", "5", label: (content: $dot(Z)_7$, anchor: "right"), arrow-label: $dot(I)_7$, arrow-side: "left", arrow-dir: "forward")

    // Правая ветвь: 2 → 5 (Z234)
    wire("2", (15, 8))
    node-better("r1", (15, 6.2))
    node-better("r2", (15, 1.8))
    resistor-better("Z234", (15, 8), (15, 0), label: (content: $dot(Z)_234$, anchor: "right"), arrow-label: $dot(I)_234$, arrow-side: "left", arrow-dir: "forward")
    wire((15, 0), "5")
  }),
) <two-node>

Напряжение между узлами 2 и 5 найдём методом двух узлов:
$ dot(U)_25 = (dot(E)_06 dot(Y)_516 - dot(E)_7 dot(Y)_7) / (dot(Y)_516 + dot(Y)_7 + dot(Y)_234), $
где $dot(Y)_516 = 1 / dot(Z)_516 = #both(Y-B, d: 4) " См"$, $dot(Y)_7 = 1 / dot(Z)_7 = #both(Y7, d: 4) " См"$, $dot(Y)_234 = 1 / dot(Z)_234 = #both(Y-A, d: 4) " См"$. Тогда
$ dot(U)_25 = #both(U25) " В". $

Токи в ветвях преобразованной схемы:
$ dot(I)_516 = (dot(E)_06 - dot(U)_25) / dot(Z)_516 = #both(I-B) " А"; $
$ dot(I)_234 = dot(U)_25 / dot(Z)_234 = #both(I-A) " А"; $
$ dot(I)_7 = (dot(U)_25 + dot(E)_7) / dot(Z)_7 = #both(I7) " А". $

Возвращаемся к исходной схеме. В ветвях 5, 1 и 2, 3, 4 нет источников тока, поэтому
$ dot(I)_1 = dot(I)_5 = dot(I)_516, quad dot(I)_2 = dot(I)_3 = dot(I)_4 = dot(I)_234. $

Ток $dot(I)_6$ найдём по первому закону Кирхгофа для узла 4: $dot(I)_5 = dot(I)_6 + dot(J)_6$, откуда
$ dot(I)_6 = dot(I)_5 - dot(J)_6 = #rec(I5) - (#rec(J6)), $
$ dot(I)_6 = #both(I6) " А". $

Проверка по первому закону Кирхгофа для узла 2: $dot(I)_1 = dot(I)_2 + dot(I)_7$,
$ #rec(I1) = #rec(add(I2, I7)). $

= Составление баланса мощностей

Комплексная мощность источников определяется как $dot(S) = dot(E) dot(I)^*$ для источника ЭДС и $dot(S) = dot(U)_J dot(J)^*$ для источника тока, где $dot(U)_J = dot(V)_6 - dot(V)_4 = -dot(Z)_6 dot(I)_6$ — напряжение на источнике тока по направлению $dot(J)_6$:
$ dot(U)_J = -dot(Z)_6 dot(I)_6 = #both(U-J6) " В"; $
$ dot(S)_(E 7) = dot(E)_7 dot(I)_7^* = #both(S-E7) " ВА"; $
$ dot(S)_J = dot(U)_J dot(J)_6^* = #both(S-J6) " ВА"; $
$ dot(S)_"ист" = dot(S)_(E 7) + dot(S)_J = #rec(S-src) " ВА". $

Мощность, потребляемая приёмниками:
$ dot(S)_"пр" = sum_(k=1)^7 dot(Z)_k I_k^2 = #rec(S-load) " ВА". $

Активные и реактивные мощности источников и приёмников равны:
$ P_"ист" = #n(rc(S-src).re) " Вт" = P_"пр" = #n(rc(S-load).re) " Вт"; $
$ Q_"ист" = #n(rc(S-src).im) " вар" = Q_"пр" = #n(rc(S-load).im) " вар". $

= Определение тока в ветви 4 методом эквивалентного генератора

Ток в ветви 4 найдём по формуле
$ dot(I)_4 = (dot(U)_"хх" + dot(E)_4) / (dot(Z)_г + dot(Z)_4), $
где $dot(U)_"хх"$ — напряжение холостого хода между узлами 3 и 5 при отключённой ветви 4, $dot(Z)_г$ — входное сопротивление пассивной цепи относительно этих узлов, в ветви 4 источника ЭДС нет ($dot(E)_4 = 0$).

#lf(
  caption: [Схема для определения напряжения холостого хода],
  main-circuit(mode: "xx"),
) <xx-circuit>

При разомкнутой ветви 4 ток в ветвях 2 и 3 отсутствует, поэтому $dot(V)_3 = dot(V)_2$ и $dot(U)_"хх" = dot(V)_3 - dot(V)_5 = dot(U)'_25$ — напряжение между узлами 2 и 5 в схеме из ветвей 7 и 516 (рисунок @xx-circuit):
$ dot(U)_"хх" = (dot(E)_06 dot(Y)_516 - dot(E)_7 dot(Y)_7) / (dot(Y)_516 + dot(Y)_7), $
$ dot(U)_"хх" = #both(Uxx) " В". $

Для определения $dot(Z)_г$ источник ЭДС закорачиваем, источник тока разрываем (рисунок @zg-circuit).

#lf(
  caption: [Схема для определения входного сопротивления],
  main-circuit(mode: "zg"),
) <zg-circuit>

Со стороны зажимов 3 и 5 последовательно включены ветви 3 и 2, а к узлам 2 и 5 подключены параллельно ветвь 7 и ветвь 516:
$ dot(Z)_г = dot(Z)_2 + dot(Z)_3 + (dot(Z)_7 dot(Z)_516) / (dot(Z)_7 + dot(Z)_516), $
$ (dot(Z)_7 dot(Z)_516) / (dot(Z)_7 + dot(Z)_516) = #both(Z-par) " Ом", $
$ dot(Z)_г = #rec(Z2, d: 0) + (#rec(Z3, d: 0)) + (#rec(Z-par)) = #rec(Zg) " Ом", $
$ dot(Z)_г = #pol(Zg) " Ом". $

Ток в ветви 4:
$ dot(I)_4 = dot(U)_"хх" / (dot(Z)_г + dot(Z)_4) = #pol(Uxx) / (#rec(Zg) + #rec(Z4, d: 0)), $
$ dot(I)_4 = #both(I4-meg) " А". $

Результат совпадает с током $dot(I)_4 = #pol(I4)$ А, найденным методом преобразования. Ток короткого замыкания в ветви 4:
$ dot(I)_"кз" = dot(U)_"хх" / dot(Z)_г = #both(Ikz) " А". $

= Векторная диаграмма токов и топографическая диаграмма напряжений

Примем потенциал узла 5 равным нулю. Потенциалы остальных узлов найдём обходом контура $5 -> 4 -> 6 -> 2 -> 1 -> 3 -> 5$ по закону Ома для ветвей без источников ЭДС:
$ dot(V)_4 = -dot(Z)_5 dot(I)_5 = #both(V4) " В"; $
$ dot(V)_6 = dot(V)_4 - dot(Z)_6 dot(I)_6 = #both(V6) " В"; $
$ dot(V)_2 = dot(V)_6 - dot(Z)_1 dot(I)_1 = #both(V2) " В"; $
$ dot(V)_1 = dot(V)_2 - dot(Z)_2 dot(I)_2 = #both(V1) " В"; $
$ dot(V)_3 = dot(V)_1 - dot(Z)_3 dot(I)_3 = #both(V3) " В". $

Контроль замыкания контура: $dot(V)_3 - dot(V)_5 = dot(Z)_4 dot(I)_4 = #both(mul(Z4, I4)) " В"$. Потенциал узла 2 совпадает с $dot(U)_25 = #rec(U25) " В"$.

Масштабы диаграмм: напряжений — 20 В в одной клетке (рисунок @topo-diagram), токов — 0,5 А в одной клетке (рисунок @vector-diagram-i). На диаграмме напряжений вектор $dot(U)_(a b)$ направлен от точки $b$ к точке $a$. Ток $dot(I)_1$ построен как сумма $dot(I)_2 + dot(I)_7$ (первый закон Кирхгофа для узла 2), а также как сумма $dot(I)_6 + dot(J)_6$ (узел 4).

#let sc(c, k) = (rc(c).re / k, rc(c).im / k)
#let p4 = sc(V4, 20)
#let p6 = sc(V6, 20)
#let p2 = sc(V2, 20)
#let p1 = sc(V1, 20)
#let p3 = sc(V3, 20)
#let p5 = (0, 0)
#let i1 = sc(I1, 0.5)
#let i2 = sc(I2, 0.5)
#let i6 = sc(I6, 0.5)

#lf(
  s: 70%,
  caption: [Топографическая диаграмма напряжений],
  scale(70%, vector-diagram(
    voltages: (
      (start: p5, end: p4, label: $dot(U)_45$, anchor: "north-west"),
      (start: p4, end: p6, label: $dot(U)_64$, anchor: "west"),
      (start: p6, end: p2, label: $dot(U)_26$, anchor: "north"),
      (start: p2, end: p1, label: $dot(U)_12$, anchor: "north"),
      (start: p1, end: p3, label: $dot(U)_31$, anchor: "south-west"),
      (start: p3, end: p5, label: $dot(U)_53$, anchor: "south-east"),
    ),
    sum-voltage: (enabled: false),
    axes: (x: (-5, 5), y: (-6, 3)),
    scale-label-pos: "end",
    voltage-scale: (value: 20, unit: "В"),
  )),
) <topo-diagram>

#lf(
  s: 70%,
  caption: [Векторная диаграмма токов],
  scale(70%, vector-diagram(
    currents: (
      (start: (0, 0), end: i2, label: $dot(I)_234$, anchor: "east"),
      (start: i2, end: i1, label: $dot(I)_7$, anchor: "north-east"),
      (start: (0, 0), end: i1, label: $dot(I)_516$, anchor: "west"),
      (start: (0, 0), end: i6, label: $dot(I)_6$, anchor: "south-east"),
      (start: i6, end: i1, label: $dot(J)_6$, anchor: "south-east"),
    ),
    sum-current: (enabled: false),
    axes: (x: (-8, 4), y: (-4, 6)),
    scale-label-pos: "end",
    current-scale: (value: 0.5, unit: "А"),
  )),
) <vector-diagram-i>

= Таблица ответов

#figure(
  caption: [Результаты расчета варианта 562101-25],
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
