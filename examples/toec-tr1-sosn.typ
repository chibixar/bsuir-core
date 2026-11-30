#import "../lib.typ": *
#import "@local/typst-bsuir-core:1.18.8": *

#show: stp.with(numbering: "global", section-pagebreak: false)

#title-page(
  kind: "typical-calc",
  department: "теоретических основ электротехники",
  discipline: "Теория электрических цепей",
  number: 1,
  variant: "562201-25",
  topic: [Расчет сложной цепи постоянного тока],
  student: (name: "Сосновский Т.И.", group: "562201"),
  supervisor: "Хмыль А.А.",
)


// Размер схем: scale() в typst не меняет занимаемое место, поэтому вокруг уменьшенной
// схемы остаётся пустое поле. tight() обрезает блок по высоте видимой части
// (так же, как параметры above/minus у lab-figure в лабораторных работах).
#let two-scale = 44%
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

// Результат расчета с заданным числом знаков после запятой
#let n(x, d: 3) = _fmt(x, digits: d)

// Карточка задания, шифр студента 562201-25
// (https://www.bsuir.by/ru/kaf-toe/zadaniya-k-tipovym-raschetam)
#let br = (
  (n: 1, s: 1, e: 3, R: 770, E: 100, J: 0),
  (n: 2, s: 3, e: 6, R: 920, E: 500, J: 0),
  (n: 3, s: 6, e: 2, R: 190, E: 0, J: 0),
  (n: 4, s: 2, e: 5, R: 150, E: 0, J: 0),
  (n: 5, s: 5, e: 4, R: 540, E: 200, J: 9),
  (n: 6, s: 4, e: 1, R: 990, E: 0, J: 4),
  (n: 7, s: 3, e: 5, R: 470, E: 0, J: 0),
)
#let R = br.map(b => b.R)
#let E = br.map(b => b.E)
#let J = br.map(b => b.J)
#let (R1, R2, R3, R4, R5, R6, R7) = R
#let (E1, E2, E3, E4, E5, E6, E7) = E
#let (J5, J6) = (J.at(4), J.at(5))

// Метод преобразования
#let E05 = J5 * R5
#let E06 = J6 * R6
#let R-B = R5 + R6 + R1
#let E-B = E5 + E05 + E06 + E1
#let R-A = R2 + R3 + R4
#let E-A = E2
#let U35 = (E-B / R-B - E-A / R-A) / (1 / R-B + 1 / R7 + 1 / R-A)
#let I-B = (E-B - U35) / R-B
#let I-A = (U35 + E-A) / R-A
#let I7 = U35 / R7
#let I1 = I-B
#let I2 = I-A
#let I3 = I-A
#let I4 = I-A
#let I6 = I1 - J6
#let I5 = I6 + J6 - J5

// Напряжение между узлами 1 и 2
#let U12-1 = R1 * I1 - E1
#let U12-2 = R2 * I2 - E2
#let U12-3 = R3 * I3
#let U12 = U12-1 + U12-2 + U12-3

// Баланс мощностей
#let UJ5 = E5 - R5 * I5
#let UJ6 = -R6 * I6
#let P-E = E1 * I1 + E2 * I2 + E5 * I5
#let P-J = J5 * UJ5 + J6 * UJ6
#let P-src = P-E + P-J
#let P-load = R1 * calc.pow(I1, 2) + R2 * calc.pow(I2, 2) + R3 * calc.pow(I3, 2) + R4 * calc.pow(I4, 2) + R5 * calc.pow(I5, 2) + R6 * calc.pow(I6, 2) + R7 * calc.pow(I7, 2)

// Метод эквивалентного генератора (ветвь 6)
#let I1-xx = J6
#let I5-xx = J6 - J5
#let U35-xx = (J6 - E-A / R-A) / (1 / R-A + 1 / R7)
#let U54-xx = R5 * I5-xx - E5
#let U13-xx = R1 * I1-xx - E1
#let Uxx = -U54-xx - U13-xx - U35-xx
#let R-par = R7 * R-A / (R7 + R-A)
#let Rg = R5 + R1 + R-par
#let I6-meg = (Uxx + E6) / (Rg + R6)

= Исходные данные

Исходные данные варианта представлены в таблице @src-table.

#figure(
  caption: [Исходные данные варианта 562201-25],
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

Необходимо рассчитать токи в ветвях, составить баланс мощностей, найти ток в сопротивлении $R_6$ методом эквивалентного генератора напряжения и найти напряжение между узлами 1 и 2 ($U_12$).

Расшифровка задания выполнена по таблице: узлы соединены ветвями в соответствии с колонкой «начало–конец», в ветвь последовательно включены сопротивление и источник ЭДС, источник тока подключён параллельно ветви. Положительные направления токов и ЭДС совпадают с направлением от начала ветви к её концу. Схема электрической цепи показана на рисунке @src-circuit.

// Основная схема; режим: "full" — исходная, "xx" — холостой ход ветви 6,
// "rg" — схема для эквивалентного сопротивления (ЭДС закорочены, источники тока разорваны)
#let main-circuit(mode: "full") = circuit-better(scale-factor: fig-scale, {
  import zap: *
  let full = mode == "full"
  let show-j = mode != "rg"

  node-better("1", (0, 8), label: (content: "1", anchor: "top-left"), visible: true)
  node-better("3", (8, 8), label: (content: "3", anchor: "top"), visible: true)
  node-better("6", (16, 8), label: (content: "6", anchor: "top"), visible: true)
  node-better("2", (16, 0), label: (content: "2", anchor: "bottom"), visible: true)
  node-better("5", (8, 0), label: (content: "5", anchor: "bottom-right"), visible: true)
  node-better("4", (0, 0), label: (content: "4", anchor: "bottom-left"), visible: true)

  // Ветвь 1 (1 → 3)
  if mode == "rg" {
    resistor-better("R1", "1", "3", label: (content: $R_1$, anchor: "top"))
  } else {
    node-better("n13", (4, 8))
    source-better("E1", "1", "n13", arrow-dir: "forward", label: (content: $E_1$, anchor: "top"))
    resistor-better("R1", "n13", "3", label: (content: $R_1$, anchor: "top"), arrow-label: if full { $I_1$ } else { none }, arrow-side: "bottom", arrow-dir: "forward")
  }

  // Ветвь 2 (3 → 6)
  if mode == "rg" {
    resistor-better("R2", "3", "6", label: (content: $R_2$, anchor: "top"))
  } else {
    node-better("n36", (12, 8))
    source-better("E2", "3", "n36", arrow-dir: "forward", label: (content: $E_2$, anchor: "top"))
    resistor-better("R2", "n36", "6", label: (content: $R_2$, anchor: "top"), arrow-label: if full { $I_2$ } else { none }, arrow-side: "bottom", arrow-dir: "forward")
  }

  // Ветвь 3 (6 → 2)
  resistor-better("R3", "6", "2", label: (content: $R_3$, anchor: "right"), arrow-label: if full { $I_3$ } else { none }, arrow-side: "left", arrow-dir: "forward")

  // Ветвь 4 (2 → 5)
  resistor-better("R4", "2", "5", label: (content: $R_4$, anchor: "bottom"), arrow-label: if full { $I_4$ } else { none }, arrow-side: "top", arrow-dir: "forward")

  // Ветвь 5 (5 → 4)
  if mode == "rg" {
    resistor-better("R5", "5", "4", label: (content: $R_5$, anchor: "bottom"))
  } else {
    node-better("n54", (4, 0))
    source-better("E5", "5", "n54", arrow-dir: "forward", label: (content: $E_5$, anchor: "top"))
    resistor-better("R5", "n54", "4", label: (content: $R_5$, anchor: "bottom"), arrow-label: if full { $I_5$ } else { none }, arrow-side: "top", arrow-dir: "forward")
  }
  if show-j {
    wire("5", (8, -2.5))
    jsource-better("J5", (8, -2.5), (0, -2.5), arrow-dir: "forward", label: (content: $J_5$, anchor: "bottom"))
    wire((0, -2.5), "4")
  }

  // Ветвь 6 (4 → 1)
  if full {
    resistor-better("R6", "4", "1", label: (content: $R_6$, anchor: "right"), arrow-label: $I_6$, arrow-side: "left", arrow-dir: "forward")
  } else if mode == "xx" {
    open-branch-better("XX", "4", "1", label: $U_"хх"$, arrow-side: "right", arrow-dir: "forward", show-terminals: true)
  } else {
    open-branch-better("RG", "4", "1", label: $R_г$, arrow-side: "right", arrow-dir: "forward", show-terminals: true)
  }
  if show-j {
    wire("4", (-3, 0))
    jsource-better("J6", (-3, 0), (-3, 8), arrow-dir: "forward", label: (content: $J_6$, anchor: "left"))
    wire((-3, 8), "1")
  }

  // Ветвь 7 (3 → 5)
  resistor-better("R7", "3", "5", label: (content: $R_7$, anchor: "right"), arrow-label: if full { $I_7$ } else { none }, arrow-side: "left", arrow-dir: "forward")
})

#lf(
  caption: [Исходная схема электрической цепи],
  main-circuit(mode: "full"),
) <src-circuit>

= Расчет токов методом преобразования

Преобразуем источники тока $J_5$ и $J_6$ в источники ЭДС $E_05$ и $E_06$. Направления эквивалентных ЭДС совпадают с направлениями источников тока:
$ E_05 = J_5 R_5 = #J5 dot #R5 = #E05 " В"; $
$ E_06 = J_6 R_6 = #J6 dot #R6 = #E06 " В". $

Последовательно соединённые ветви 5, 6 и 1 заменим одной ветвью с сопротивлением $R_516$ и ЭДС $E_516$, а ветви 2, 3 и 4 — ветвью с сопротивлением $R_234$ и ЭДС $E_234$. Сопротивления и ЭДС суммируются с учётом направления обхода $5 -> 4 -> 1 -> 3$ и $3 -> 6 -> 2 -> 5$ соответственно:
$ R_516 = R_5 + R_6 + R_1 = #R5 + #R6 + #R1 = #R-B " Ом"; $
$ E_516 = E_5 + E_05 + E_06 + E_1 = #E5 + #E05 + #E06 + #E1 = #E-B " В"; $
$ R_234 = R_2 + R_3 + R_4 = #R2 + #R3 + #R4 = #R-A " Ом"; $
$ E_234 = E_2 = #E-A " В". $

Получена схема с двумя узлами 3 и 5 (рисунок @two-node).

#lf(
  s: two-scale,
  caption: [Преобразованная схема с двумя узлами],
  circuit-better(scale-factor: two-scale, {
    import zap: *

    node-better("3", (8, 8), label: (content: "3", anchor: "top"), visible: true)
    node-better("5", (8, 0), label: (content: "5", anchor: "bottom"), visible: true)

    // Левая ветвь: 5 → 3 (R516, E516)
    wire("5", (1, 0))
    node-better("l1", (1, 1.8))
    node-better("l2", (1, 6.2))
    source-better("E516", (1, 0), "l1", arrow-dir: "forward", label: (content: $E_516$, anchor: "left"))
    resistor-better("R516", "l1", "l2", label: (content: $R_516$, anchor: "left"), arrow-label: $I_516$, arrow-side: "right", arrow-dir: "forward")
    wire("l2", (1, 8))
    wire((1, 8), "3")

    // Средняя ветвь: 3 → 5 (R7)
    resistor-better("R7", "3", "5", label: (content: $R_7$, anchor: "right"), arrow-label: $I_7$, arrow-side: "left", arrow-dir: "forward")

    // Правая ветвь: 3 → 5 (R234, E234)
    wire("3", (15, 8))
    node-better("r1", (15, 6.2))
    node-better("r2", (15, 1.8))
    source-better("E234", (15, 8), "r1", arrow-dir: "forward", label: (content: $E_234$, anchor: "right"))
    resistor-better("R234", "r1", "r2", label: (content: $R_234$, anchor: "right"), arrow-label: $I_234$, arrow-side: "left", arrow-dir: "forward")
    wire("r2", (15, 0))
    wire((15, 0), "5")
  }),
) <two-node>

Определим напряжение между узлами 3 и 5 методом двух узлов:
$ U_35 = (E_516 / R_516 - E_234 / R_234) / (1 / R_516 + 1 / R_7 + 1 / R_234) = (#E-B / #R-B - #E-A / #R-A) / (1 / #R-B + 1 / #R7 + 1 / #R-A) = #n(U35) " В". $

Токи в ветвях преобразованной схемы:
$ I_516 = (E_516 - U_35) / R_516 = (#E-B - #n(U35)) / #R-B = #n(I-B) " А"; $
$ I_234 = (U_35 + E_234) / R_234 = (#n(U35) + #E-A) / #R-A = #n(I-A) " А"; $
$ I_7 = U_35 / R_7 = #n(U35) / #R7 = #n(I7) " А". $

Возвращаемся к исходной схеме. Ветви 1, 2, 3 и 4 не содержат источников тока, поэтому их токи равны токам соответствующих ветвей преобразованной схемы:
$ I_1 = I_516 = #n(I1) " А"; quad I_2 = I_3 = I_4 = I_234 = #n(I2) " А". $

Токи $I_5$ и $I_6$ найдём по первому закону Кирхгофа для узлов 1 и 4 исходной схемы:
$ I_6 + J_6 = I_1, quad I_6 = I_1 - J_6 = #n(I1) - #J6 = #n(I6) " А"; $
$ I_5 + J_5 = I_6 + J_6, $
$ I_5 = I_6 + J_6 - J_5 = #n(I6) + #J6 - #J5 = #n(I5) " А". $

Проверка по первому закону Кирхгофа для узла 3: $I_1 = I_2 + I_7$, #n(I1) = #n(I2) + #n(I7) = #n(I2 + I7).

= Нахождение напряжения между узлами 1 и 2

Напряжение $U_12$ найдём по обобщённому закону Ома, обходя узлы по пути $1 -> 3 -> 6 -> 2$ (ветви 1, 2 и 3):
$ U_13 = R_1 I_1 - E_1 = #R1 dot #n(I1) - #E1 = #n(U12-1) " В"; $
$ U_36 = R_2 I_2 - E_2 = #R2 dot #n(I2) - #E2 = #n(U12-2) " В"; $
$ U_62 = R_3 I_3 = #R3 dot #n(I3) = #n(U12-3) " В"; $
$ U_12 = U_13 + U_36 + U_62, $
$ U_12 = #n(U12-1) + #n(U12-2) + #n(U12-3) = #n(U12) " В". $

= Составление баланса мощностей

Мощность, отдаваемая источниками энергии. Напряжения на источниках тока (по направлению токов $J_5$ и $J_6$): $U_(J 5) = U_45 = E_5 - R_5 I_5$ и $U_(J 6) = U_14 = -R_6 I_6$:
$ U_(J 5) = #E5 - #R5 dot (#n(I5)) = #n(UJ5) " В"; $
$ U_(J 6) = -#R6 dot (#n(I6)) = #n(UJ6) " В". $

$ P_"ист" = E_1 I_1 + E_2 I_2 + E_5 I_5 + J_5 U_(J 5) + J_6 U_(J 6), $
$ P_"ист" = #E1 dot #n(I1) + #E2 dot #n(I2) + #E5 dot (#n(I5)) + $
$ + #J5 dot #n(UJ5) + #J6 dot #n(UJ6) = #n(P-src, d: 1) " Вт". $

Мощность, потребляемая сопротивлениями:
$ P_"пр" = sum_(k=1)^7 I_k^2 R_k = #n(P-load, d: 1) " Вт". $

Баланс мощностей выполняется: $P_"ист" = P_"пр"$.

= Определение тока в ветви 6 методом эквивалентного генератора

Ток в ветви с сопротивлением $R_6$ определим по формуле
$ I_6 = (U_"хх" + E_6) / (R_г + R_6), $
где $U_"хх"$ — напряжение холостого хода между узлами 4 и 1 при отключённой ветви 6, $R_г$ — входное сопротивление пассивной цепи относительно этих узлов. Источник тока $J_6$ подключён параллельно ветви 6 и поэтому остаётся в схеме.

Схема для определения напряжения холостого хода показана на рисунке @xx-circuit.

#lf(
  caption: [Схема для определения напряжения холостого хода],
  main-circuit(mode: "xx"),
) <xx-circuit>

При разомкнутой ветви 6 ток источника тока $J_6$ полностью проходит через ветвь 1. По первому закону Кирхгофа для узлов 1 и 4:
$ I'_1 = J_6 = #J6 " А"; quad I'_5 = J_6 - J_5 = #J6 - #J5 = #I5-xx " А". $

Токи в ветвях 5 и 1 известны, поэтому относительно узлов 3 и 5 они действуют как источник тока $J_6$, направленный от узла 5 к узлу 3. Для оставшейся двухузловой схемы (ветви 2–4 и 7):
$ U'_35 = (J_6 - E_2 / R_234) / (1 / R_234 + 1 / R_7) = (#J6 - #E2 / #R-A) / (1 / #R-A + 1 / #R7) = #n(U35-xx) " В". $

Напряжения на ветвях 5 и 1:
$ U_54 = R_5 I'_5 - E_5 = #R5 dot (#I5-xx) - #E5 = #U54-xx " В"; $
$ U_13 = R_1 I'_1 - E_1 = #R1 dot #I1-xx - #E1 = #U13-xx " В". $

Напряжение холостого хода (обход $4 -> 5 -> 3 -> 1$):
$ U_"хх" = U_45 + U_53 + U_31 = -U_54 - U'_35 - U_13, $
$ U_"хх" = #(-U54-xx) - #n(U35-xx) - #U13-xx = #n(Uxx) " В". $

Для определения $R_г$ источники ЭДС заменяем короткозамкнутыми участками, а ветви с источниками тока разрываем (рисунок @rg-circuit).

#lf(
  caption: [Схема для определения эквивалентного сопротивления],
  main-circuit(mode: "rg"),
) <rg-circuit>

Относительно узлов 4 и 1 резисторы $R_5$, $R_1$ и параллельное соединение $R_7$ с $R_234$ соединены последовательно:
$ R_г = R_5 + R_1 + (R_7 R_234) / (R_7 + R_234), $
$ R_г = #R5 + #R1 + (#R7 dot #R-A) / (#R7 + #R-A) = #n(Rg, d: 1) " Ом". $

Ток в ветви 6:
$ I_6 = (U_"хх" + E_6) / (R_г + R_6) = (#n(Uxx) + #E6) / (#n(Rg, d: 1) + #R6) = #n(I6-meg) " А". $

Значение совпадает с током $I_6 = #n(I6) $ А, найденным методом преобразования.

= Таблица ответов

#figure(
  caption: [Результаты расчета варианта 562201-25],
  table(
    columns: (1fr,) * 4,
    align: (x, y) => (if x in (0, 2) { left } else { center }) + horizon,
    table.header([Величина], [Значение], [Величина], [Значение]),
    [$I_1$, А], n(I1), [$I_7$, А], n(I7),
    [$I_2$, А], n(I2), [$U_12$, В], n(U12, d: 2),
    [$I_3$, А], n(I3), [$U_"хх"$, В], n(Uxx, d: 2),
    [$I_4$, А], n(I4), [$R_г$, Ом], n(Rg, d: 1),
    [$I_5$, А], n(I5), [$P$, Вт], n(P-src, d: 1),
    [$I_6$, А], n(I6), [$I_6$ (МЭГ), А], n(I6-meg),
  ),
) <answers>
