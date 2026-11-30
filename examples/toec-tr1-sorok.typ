#import "../lib.typ": *
#import "@local/typst-bsuir-core:1.18.8": *

#show: stp.with(numbering: "global", section-pagebreak: false)

#title-page(
  kind: "typical-calc",
  department: "теоретических основ электротехники",
  discipline: "Теория электрических цепей",
  number: 1,
  variant: "562201-24",
  topic: [Расчет сложной цепи постоянного тока],
  student: (name: "Сороколетов Д.А.", group: "562201"),
  supervisor: "Хмыль А.А.",
)


// Размер схем: scale() в typst не меняет занимаемое место, поэтому вокруг уменьшенной
// схемы остаётся пустое поле. tight() обрезает блок по высоте видимой части
// (так же, как параметры above/minus у lab-figure в лабораторных работах).
#let two-scale = 48%
#let fig-scale = 48%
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

// Результат расчета с заданным числом знаков после запятой
#let n(x, d: 3) = _fmt(x, digits: d)

// Карточка задания, шифр студента 562201-24
// (https://www.bsuir.by/ru/kaf-toe/zadaniya-k-tipovym-raschetam)
#let br = (
  (n: 1, s: 2, e: 1, R: 630, E: 800, J: 0),
  (n: 2, s: 1, e: 3, R: 930, E: 0, J: 0),
  (n: 3, s: 3, e: 6, R: 880, E: 700, J: 8),
  (n: 4, s: 6, e: 4, R: 820, E: 0, J: 8),
  (n: 5, s: 4, e: 5, R: 610, E: 400, J: 0),
  (n: 6, s: 5, e: 2, R: 160, E: 0, J: 0),
  (n: 7, s: 1, e: 4, R: 240, E: 0, J: 0),
)
#let R = br.map(b => b.R)
#let E = br.map(b => b.E)
#let J = br.map(b => b.J)
#let (R1, R2, R3, R4, R5, R6, R7) = R
#let (E1, E2, E3, E4, E5, E6, E7) = E
#let (J3, J4) = (J.at(2), J.at(3))

// Метод преобразования
#let E03 = J3 * R3
#let E04 = J4 * R4
#let R-A = R2 + R3 + R4
#let E-A = E3 + E03 + E04
#let R-B = R5 + R6 + R1
#let E-B = E5 + E1
#let U14 = (E-B / R-B - E-A / R-A) / (1 / R-B + 1 / R7 + 1 / R-A)
#let I-B = (E-B - U14) / R-B
#let I-A = (U14 + E-A) / R-A
#let I7 = U14 / R7
#let I1 = I-B
#let I5 = I-B
#let I6 = I-B
#let I2 = I-A
#let I3 = I2 - J3
#let I4 = I3 + J3 - J4

// Напряжение между узлами 2 и 6
#let U26-1 = R1 * I1 - E1
#let U26-2 = R2 * I2
#let U26-3 = R3 * I3 - E3
#let U26 = U26-1 + U26-2 + U26-3

// Баланс мощностей
#let UJ3 = E3 - R3 * I3
#let UJ4 = -R4 * I4
#let P-src = E1 * I1 + E3 * I3 + E5 * I5 + J3 * UJ3 + J4 * UJ4
#let P-load = R1 * calc.pow(I1, 2) + R2 * calc.pow(I2, 2) + R3 * calc.pow(I3, 2) + R4 * calc.pow(I4, 2) + R5 * calc.pow(I5, 2) + R6 * calc.pow(I6, 2) + R7 * calc.pow(I7, 2)

// Метод эквивалентного генератора (сопротивление R5, ЭДС E5 остаётся в генераторе)
#let U14-xx = (-E-A / R-A) / (1 / R-A + 1 / R7)
#let Uxx = -U14-xx + E5 + E1
#let R-par = R7 * R-A / (R7 + R-A)
#let Rg = R6 + R1 + R-par
#let I5-meg = Uxx / (Rg + R5)

= Исходные данные

Исходные данные варианта представлены в таблице @src-table.

#figure(
  caption: [Исходные данные варианта 562201-24],
  table(
    columns: (auto, auto, 1fr, 1fr, 1fr),
    table.header(
      table.cell(rowspan: 2)[Номер ветви],
      table.cell(rowspan: 2)[Начало–конец],
      table.cell(rowspan: 2)[Сопротивление, Ом],
      table.cell(colspan: 2)[Источники],
      [ЭДС, В], [тока, А],
    ),
    ..br.map(b => ([#b.n], [#b.s–#b.e], [#b.R], [#b.E], [#b.J])).flatten(),
  ),
) <src-table>

Необходимо рассчитать токи в ветвях, составить баланс мощностей, найти ток в сопротивлении $R_5$ методом эквивалентного генератора напряжения и найти напряжение между узлами 2 и 6 ($U_26$).

Расшифровка задания выполнена по таблице: узлы соединены ветвями в соответствии с колонкой «начало–конец», в ветвь последовательно включены сопротивление и источник ЭДС, источник тока подключён параллельно ветви. Положительные направления токов и ЭДС совпадают с направлением от начала ветви к её концу. Схема электрической цепи показана на рисунке @src-circuit.

// Основная схема; режим: "full" — исходная, "xx" — холостой ход при снятом R5,
// "rg" — схема для эквивалентного сопротивления (ЭДС закорочены, источники тока разорваны)
#let main-circuit(mode: "full") = circuit-better(scale-factor: fig-scale, {
  import zap: *
  let full = mode == "full"
  let show-j = mode != "rg"
  let arr(x) = if full { x } else { none }

  node-better("2", (0, 8), label: (content: "2", anchor: "top-left"), visible: true)
  node-better("1", (8, 8), label: (content: "1", anchor: "top"), visible: true)
  node-better("3", (16, 8), label: (content: "3", anchor: "top-left"), visible: true)
  node-better("6", (16, 0), label: (content: "6", anchor: "bottom-right"), visible: true)
  node-better("4", (8, 0), label: (content: "4", anchor: "bottom-right"), visible: true)
  node-better("5", (0, 0), label: (content: "5", anchor: "bottom-left"), visible: true)

  // Ветвь 1 (2 → 1)
  if mode == "rg" {
    resistor-better("R1", "2", "1", label: (content: $R_1$, anchor: "top"))
  } else {
    node-better("n21", (4, 8))
    source-better("E1", "2", "n21", arrow-dir: "forward", label: (content: $E_1$, anchor: "top"))
    resistor-better("R1", "n21", "1", label: (content: $R_1$, anchor: "top"), arrow-label: arr($I_1$), arrow-side: "bottom", arrow-dir: "forward")
  }
  // Ветвь 2 (1 → 3)
  resistor-better("R2", "1", "3", label: (content: $R_2$, anchor: "top"), arrow-label: arr($I_2$), arrow-side: "bottom", arrow-dir: "forward")
  // Ветвь 3 (3 → 6)
  if mode == "rg" {
    resistor-better("R3", "3", "6", label: (content: $R_3$, anchor: "left"))
  } else {
    node-better("n36", (16, 4))
    source-better("E3", "3", "n36", arrow-dir: "forward", label: (content: $E_3$, anchor: "left"))
    resistor-better("R3", "n36", "6", label: (content: $R_3$, anchor: "left"), arrow-label: arr($I_3$), arrow-side: "right", arrow-dir: "forward")
  }
  if show-j {
    wire("3", (19, 8))
    jsource-better("J3", (19, 8), (19, 0), arrow-dir: "forward", label: (content: $J_3$, anchor: "right"))
    wire((19, 0), "6")
  }
  // Ветвь 4 (6 → 4)
  resistor-better("R4", "6", "4", label: (content: $R_4$, anchor: "top"), arrow-label: arr($I_4$), arrow-side: "bottom", arrow-dir: "forward")
  if show-j {
    wire("6", (16, -2.5))
    jsource-better("J4", (16, -2.5), (8, -2.5), arrow-dir: "forward", label: (content: $J_4$, anchor: "bottom"))
    wire((8, -2.5), "4")
  }
  // Ветвь 5 (4 → 5)
  node-better("n45", (4, 0))
  if mode == "rg" {
    wire("4", "n45")
  } else {
    source-better("E5", "4", "n45", arrow-dir: "forward", label: (content: $E_5$, anchor: "top"))
  }
  if full {
    resistor-better("R5", "n45", "5", label: (content: $R_5$, anchor: "bottom"), arrow-label: $I_5$, arrow-side: "top", arrow-dir: "forward")
  } else if mode == "xx" {
    open-branch-better("XX", "n45", "5", label: $U_"хх"$, arrow-side: "top", arrow-dir: "forward", show-terminals: true, gap: 1.2)
  } else {
    open-branch-better("RG", "n45", "5", label: $R_г$, arrow-side: "top", arrow-dir: "forward", show-terminals: true, gap: 1.2)
  }
  // Ветвь 6 (5 → 2)
  resistor-better("R6", "5", "2", label: (content: $R_6$, anchor: "right"), arrow-label: arr($I_6$), arrow-side: "left", arrow-dir: "forward")
  // Ветвь 7 (1 → 4)
  resistor-better("R7", "1", "4", label: (content: $R_7$, anchor: "right"), arrow-label: arr($I_7$), arrow-side: "left", arrow-dir: "forward")
})

#lf(
  caption: [Исходная схема электрической цепи],
  main-circuit(mode: "full"),
) <src-circuit>

= Расчет токов методом преобразования

Преобразуем источники тока $J_3$ и $J_4$ в источники ЭДС $E_03$ и $E_04$. Направления эквивалентных ЭДС совпадают с направлениями источников тока:
$ E_03 = J_3 R_3 = #J3 dot #R3 = #E03 " В"; $
$ E_04 = J_4 R_4 = #J4 dot #R4 = #E04 " В". $

Последовательно соединённые ветви 2, 3 и 4 (путь $1 -> 3 -> 6 -> 4$) заменим одной ветвью с сопротивлением $R_234$ и ЭДС $E_234$, а ветви 5, 6 и 1 (путь $4 -> 5 -> 2 -> 1$) — ветвью с сопротивлением $R_561$ и ЭДС $E_561$. Сопротивления и ЭДС суммируются с учётом направления обхода:
$ R_234 = R_2 + R_3 + R_4 = #R2 + #R3 + #R4 = #R-A " Ом"; $
$ E_234 = E_3 + E_03 + E_04 = #E3 + #E03 + #E04 = #E-A " В"; $
$ R_561 = R_5 + R_6 + R_1 = #R5 + #R6 + #R1 = #R-B " Ом"; $
$ E_561 = E_5 + E_1 = #E5 + #E1 = #E-B " В". $

Получена схема с двумя узлами 1 и 4 (рисунок @two-node).

#lf(
  s: two-scale,
  caption: [Преобразованная схема с двумя узлами],
  circuit-better(scale-factor: two-scale, {
    import zap: *

    node-better("1", (8, 8), label: (content: "1", anchor: "top"), visible: true)
    node-better("4", (8, 0), label: (content: "4", anchor: "bottom"), visible: true)

    // Левая ветвь: 4 → 1 (R561, E561)
    wire("4", (1, 0))
    node-better("l1", (1, 1.8))
    node-better("l2", (1, 6.2))
    source-better("E561", (1, 0), "l1", arrow-dir: "forward", label: (content: $E_561$, anchor: "left"))
    resistor-better("R561", "l1", "l2", label: (content: $R_561$, anchor: "left"), arrow-label: $I_561$, arrow-side: "right", arrow-dir: "forward")
    wire("l2", (1, 8))
    wire((1, 8), "1")

    // Средняя ветвь: 1 → 4 (R7)
    resistor-better("R7", "1", "4", label: (content: $R_7$, anchor: "right"), arrow-label: $I_7$, arrow-side: "left", arrow-dir: "forward")

    // Правая ветвь: 1 → 4 (R234, E234)
    wire("1", (15, 8))
    node-better("r1", (15, 6.2))
    node-better("r2", (15, 1.8))
    source-better("E234", (15, 8), "r1", arrow-dir: "forward", label: (content: $E_234$, anchor: "right"))
    resistor-better("R234", "r1", "r2", label: (content: $R_234$, anchor: "right"), arrow-label: $I_234$, arrow-side: "left", arrow-dir: "forward")
    wire("r2", (15, 0))
    wire((15, 0), "4")
  }),
) <two-node>

Определим напряжение между узлами 1 и 4 методом двух узлов:
$ U_14 = (E_561 / R_561 - E_234 / R_234) / (1 / R_561 + 1 / R_7 + 1 / R_234), $
$ U_14 = (#E-B / #R-B - #E-A / #R-A) / (1 / #R-B + 1 / #R7 + 1 / #R-A) = #n(U14) " В". $

Токи в ветвях преобразованной схемы:
$ I_561 = (E_561 - U_14) / R_561 = (#E-B - (#n(U14))) / #R-B = #n(I-B) " А"; $
$ I_234 = (U_14 + E_234) / R_234 = (#n(U14) + #E-A) / #R-A = #n(I-A) " А"; $
$ I_7 = U_14 / R_7 = #n(U14) / #R7 = #n(I7) " А". $

Возвращаемся к исходной схеме. Ветви 5, 6, 1 и 2 не содержат источников тока, поэтому
$ I_1 = I_5 = I_6 = I_561 = #n(I1) " А"; quad I_2 = I_234 = #n(I2) " А". $

Токи $I_3$ и $I_4$ найдём по первому закону Кирхгофа для узлов 3 и 6 исходной схемы:
$ I_2 = I_3 + J_3, quad I_3 = I_2 - J_3 = #n(I2) - #J3 = #n(I3) " А"; $
$ I_3 + J_3 = I_4 + J_4, $
$ I_4 = I_3 + J_3 - J_4 = #n(I3) + #J3 - #J4 = #n(I4) " А". $

Проверка по первому закону Кирхгофа для узла 1: $I_1 = I_2 + I_7$, #n(I1) = #n(I2) + (#n(I7)) = #n(I2 + I7).

= Нахождение напряжения между узлами 2 и 6

Напряжение $U_26$ найдём по обобщённому закону Ома, обходя узлы по пути $2 -> 1 -> 3 -> 6$ (ветви 1, 2 и 3):
$ U_21 = R_1 I_1 - E_1 = #R1 dot #n(I1) - #E1 = #n(U26-1) " В"; $
$ U_13 = R_2 I_2 = #R2 dot #n(I2) = #n(U26-2) " В"; $
$ U_36 = R_3 I_3 - E_3 = #R3 dot (#n(I3)) - #E3 = #n(U26-3) " В"; $
$ U_26 = U_21 + U_13 + U_36, $
$ U_26 = #n(U26-1) + #n(U26-2) + (#n(U26-3)) = #n(U26) " В". $

= Составление баланса мощностей

Напряжения на источниках тока (по направлению токов $J_3$ и $J_4$): $U_(J 3) = U_63 = E_3 - R_3 I_3$ и $U_(J 4) = U_46 = -R_4 I_4$:
$ U_(J 3) = #E3 - #R3 dot (#n(I3)) = #n(UJ3) " В"; $
$ U_(J 4) = -#R4 dot (#n(I4)) = #n(UJ4) " В". $

Мощность, отдаваемая источниками энергии:
$ P_"ист" = E_1 I_1 + E_3 I_3 + E_5 I_5 + J_3 U_(J 3) + J_4 U_(J 4), $
$ P_"ист" = #E1 dot #n(I1) + #E3 dot (#n(I3)) + #E5 dot #n(I5) + $
$ + #J3 dot #n(UJ3) + #J4 dot (#n(UJ4)) = #n(P-src, d: 1) " Вт". $

Мощность, потребляемая сопротивлениями:
$ P_"пр" = sum_(k=1)^7 I_k^2 R_k = #n(P-load, d: 1) " Вт". $

Баланс мощностей выполняется: $P_"ист" = P_"пр"$.

= Определение тока в ветви 5 методом эквивалентного генератора

В задании требуется найти ток в сопротивлении $R_5$, поэтому ЭДС $E_5$ остаётся в составе активного двухполюсника, а исключается только сопротивление $R_5$. Ток определяется по формуле
$ I_5 = U_"хх" / (R_г + R_5), $
где $U_"хх"$ — напряжение холостого хода на зажимах разомкнутого сопротивления $R_5$ (между точкой за источником $E_5$ и узлом 5), $R_г$ — входное сопротивление пассивной цепи относительно этих зажимов.

Схема для определения напряжения холостого хода показана на рисунке @xx-circuit.

#lf(
  caption: [Схема для определения напряжения холостого хода],
  main-circuit(mode: "xx"),
) <xx-circuit>

При разомкнутой ветви 5 ток в ветвях 6 и 1 отсутствует, поэтому потенциал узла 5 равен $phi_5 = phi_1 - E_1$. Ток в оставшейся двухузловой схеме (ветвь 7 и ветвь 234) найдём методом двух узлов:
$ U'_14 = (-E_234 / R_234) / (1 / R_234 + 1 / R_7) = (-#E-A / #R-A) / (1 / #R-A + 1 / #R7) = #n(U14-xx) " В". $

Напряжение холостого хода (обход от точки за источником $E_5$ через узлы 4, 1 к узлу 5):
$ U_"хх" = E_5 + U_41 + E_1 = E_5 - U'_14 + E_1, $
$ U_"хх" = #E5 - (#n(U14-xx)) + #E1 = #n(Uxx) " В". $

Для определения $R_г$ источники ЭДС заменяем короткозамкнутыми участками, а ветви с источниками тока разрываем (рисунок @rg-circuit).

#lf(
  caption: [Схема для определения эквивалентного сопротивления],
  main-circuit(mode: "rg"),
) <rg-circuit>

Относительно зажимов резистора $R_5$ последовательно включены $R_6$, $R_1$ и параллельное соединение $R_7$ с $R_234$:
$ R_г = R_6 + R_1 + (R_7 R_234) / (R_7 + R_234), $
$ R_г = #R6 + #R1 + (#R7 dot #R-A) / (#R7 + #R-A) = #n(Rg, d: 1) " Ом". $

Ток в сопротивлении $R_5$:
$ I_5 = U_"хх" / (R_г + R_5) = #n(Uxx) / (#n(Rg, d: 1) + #R5) = #n(I5-meg) " А". $

Значение совпадает с током $I_5 = #n(I5)$ А, найденным методом преобразования.

= Таблица ответов

#figure(
  caption: [Результаты расчета варианта 562201-24],
  table(
    columns: (1fr,) * 4,
    align: (x, y) => (if x in (0, 2) { left } else { center }) + horizon,
    table.header([Величина], [Значение], [Величина], [Значение]),
    [$I_1$, А], n(I1), [$I_7$, А], n(I7),
    [$I_2$, А], n(I2), [$U_26$, В], n(U26, d: 2),
    [$I_3$, А], n(I3), [$U_"хх"$, В], n(Uxx, d: 2),
    [$I_4$, А], n(I4), [$R_г$, Ом], n(Rg, d: 1),
    [$I_5$, А], n(I5), [$P$, Вт], n(P-src, d: 1),
    [$I_6$, А], n(I6), [$I_5$ (МЭГ), А], n(I5-meg),
  ),
) <answers>
