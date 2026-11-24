#import "../lib.typ": *
#import "@local/typst-bsuir-core:1.18.8": *
#import "@preview/cetz:0.5.0"
#import "@preview/cetz-plot:0.1.3": plot

#show: stp.with(numbering: "global", section-pagebreak: false)

#title-page(
  kind: "lab",
  department: "теоретических основ электротехники",
  discipline: "Теория электрических цепей",
  number: 2,
  topic: [Исследование активного двухполюсника],
  student: (name: "Сороколетов Д.А.", group: "562201"),
  supervisor: "Хмыль А.А.",
)

// Результат расчета с заданным числом знаков после запятой
#let n(x, d: 3) = _fmt(x, digits: d)
// Значение из протокола без округления, с десятичной запятой
#let dc(x) = str(x).replace(".", ",")
// Десятичная запятая в подписях делений графиков
#let tick(v) = str(calc.round(v, digits: 3)).replace(".", ",")

// Зажим (клемма) на схеме: светлый кружок поверх провода
#let terminal(pos) = zap.cetz.draw.circle(pos, radius: 0.13, fill: white, stroke: 1pt + black)

// Протокол стенда, таблица «Измерения и вычисления»
#let exp = (
  // Мультиметр: среднее значение выпрямленного напряжения
  E1-avg: 20,
  E2-avg: 20,
  // Вольтметры стенда PV11, PV21: действующие значения
  E1: 22.311,
  E2: 22.033,
  // Амперметры PA12, PA22, PA32
  I1: 0.09,
  I2: 0.026,
  I3: 0.117,
  // Вычислено стендом
  Uxx: 11.024,
  Ikz: 0.22,
  Rkz: 50.109,
  I2-calc: 0.028,
)

// Протокол стенда, таблица «Аналитический расчет»: сопротивления, Ом
#let R = (r1: 2.411, r2: 7.28, R1: 50.566, R2: 50.566, R3: 98.7712, R4: 106.56, R5: 230.88)

// Метод эквивалентного генератора (по методике из указаний, без r1 и r2)
#let Ixx = exp.E1 / (R.R1 + R.R2 + R.R3)
#let Uxx = Ixx * R.R3
#let Ikz = exp.E1 / (R.R1 + R.R2)
#let Rkz = Uxx / Ikz
#let I2-calc = (Uxx - exp.E2) / (Rkz + R.R4 + R.R5)
#let I2-diff = calc.abs(I2-calc) - exp.I2

// Протокол стенда, передача энергии нагрузке: ток I, А; напряжения U1, U2, В
#let power-data = (
  (0.064, 15.408, 6.313),
  (0.066, 15.301, 5.992),
  (0.068, 15.301, 5.564),
  (0.071, 15.301, 5.136),
  (0.075, 15.301, 4.708),
  (0.078, 15.301, 4.173),
  (0.083, 15.301, 3.531),
  (0.087, 15.194, 2.782),
  (0.093, 15.194, 2.033),
  (0.098, 15.194, 1.284),
  (0.106, 15.194, 0.214),
)
// Столбцы R_вх и U_хх, заполненные стендом
#let stand-Rin = 2.019
#let stand-Uxx = 0.214

#let power-rows = power-data.map(((I, U1, U2)) => (
  I: I,
  U1: U1,
  U2: U2,
  Rn: U2 / I,
  P1: U1 * I,
  P2: U2 * I,
  eta: U2 / U1 * 100,
))
#let p-first = power-rows.first()
#let p-last = power-rows.last()

// Параметры двухполюсника по внешней характеристике U2 = U_хх - R_вх I (крайние точки)
#let Rin = (p-first.U2 - p-last.U2) / (p-last.I - p-first.I)
#let Uxx2 = p-first.U2 + Rin * p-first.I
#let Ikz2 = Uxx2 / Rin
// Согласованный режим
#let I-opt = Ikz2 / 2
#let P2-max = calc.pow(Uxx2, 2) / (4 * Rin)

= Цель работы
Экспериментальное определение параметров активного двухполюсника (напряжения холостого хода, тока короткого замыкания, внутреннего сопротивления), проверка метода эквивалентного генератора и исследование условий передачи энергии от активного двухполюсника нагрузке.

= Определение параметров активного двухполюсника

Работа выполнялась на лабораторном стенде. Источники ЭДС $E_1$ и $E_2$ — выпрямительные мосты: $E_1$ питается от сети переменного тока напряжением 36–40 В, $E_2$ — через ЛАТР, поэтому её можно плавно изменять в пределах 0–40 В. Исследуемой выбрана ветвь $a$–$b$ с источником $E_2$ и резисторами $R_4$, $R_5$; остальная часть цепи ($E_1$, $R_1$, $R_2$, $R_3$) относительно зажимов $a$, $b$ является активным двухполюсником. Схема цепи представлена на рисунке @circ-main.

#lab-figure(
  caption: [Схема исследуемой цепи],
  above: -1em,
  minus: 0.5em,
  circuit-better(scale-factor: 80%, {
    import zap: *

    node-better("TL", (0, 8))
    node-better("BL", (0, 0))
    node-better("c", (6, 8), visible: true)
    node-better("d", (6, 0), visible: true)
    node-better("a", (11, 8), visible: true, label: (content: $a$, anchor: "east"))
    node-better("b", (11, 0), visible: true, label: (content: $b$, anchor: "east"))
    node-better("p1", (11, 5.5))
    node-better("p2", (11, 2.5))

    source-better("E1", "BL", "TL", arrow-dir: "forward", label: (content: $E_1$, anchor: "left"))
    resistor-better(
      "R1",
      "TL",
      "c",
      label: (content: $R_1$, anchor: "bottom"),
      arrow-label: $I_1$,
      arrow-side: "top",
      arrow-dir: "forward",
    )
    resistor-better("R2", "d", "BL", label: (content: $R_2$, anchor: "top"))
    resistor-better(
      "R3",
      "c",
      "d",
      label: (content: $R_3$, anchor: "left"),
      arrow-label: $I_3$,
      arrow-side: "right",
      arrow-dir: "forward",
    )
    wire("c", "a")
    wire("d", "b")

    resistor-better(
      "R4",
      "a",
      "p1",
      label: (content: $R_4$, anchor: "right"),
      arrow-label: $I_2$,
      arrow-side: "left",
      arrow-dir: "forward",
    )
    source-better("E2", "p2", "p1", arrow-dir: "forward", label: (content: $E_2$, anchor: "right"))
    resistor-better("R5", "p2", "b", label: (content: $R_5$, anchor: "right"))
  }),
) <circ-main>

Сначала мультиметром измерена нерегулируемая ЭДС $E_1$, затем с помощью ЛАТРа установлено $E_2 = E_1 approx #exp.E1-avg$ В. Мультиметр показывает среднее значение выпрямленного напряжения; для двухполупериодного выпрямителя действующее значение больше среднего в 1,11 раза (коэффициент формы):
$ E_"д" = 1,11 dot E_"ср" = 1,11 dot #exp.E1-avg = #n(1.11 * exp.E1-avg, d: 1) " В". $

Это согласуется с показаниями вольтметров стенда PV11 и PV21 ($E_1 = #dc(exp.E1)$ В, $E_2 = #dc(exp.E2)$ В), поэтому в расчёте используются именно они. Токи $I_1$, $I_2$, $I_3$ измерены амперметрами PA12, PA22, PA32. Результаты измерений и вычислений представлены в таблице @meas.

#figure(
  caption: [Измерения и вычисления],
  table(
    columns: (1fr,) * 11,
    align: center + horizon,
    table.header(
      table.cell(colspan: 2)[Мульти\-метр],
      table.cell(colspan: 5)[Приборы стенда],
      table.cell(colspan: 4)[Вычислено],
      ..rotate-cells(
        [$E_1$, В],
        [$E_2$, В],
        [$E_1$, В],
        [$E_2$, В],
        [$I_1$, А],
        [$I_2$, А],
        [$I_3$, А],
        [$U_"хх"$, В],
        [$I_"кз"$, А],
        [$R_"кз"$, Ом],
        [$I_"2расч"$, А],
      ),
    ),
    ..(
      exp.E1-avg,
      exp.E2-avg,
      exp.E1,
      exp.E2,
      exp.I1,
      exp.I2,
      exp.I3,
      exp.Uxx,
      exp.Ikz,
      exp.Rkz,
      exp.I2-calc,
    ).map(dc),
  ),
) <meas>

Сопротивления элементов схемы (таблица @params) получены в первом эксперименте лабораторной работы № 1: $R_1 = R_(c d)$, $R_2 = R_(a b)$, $R_3 = R_(a d)$, $R_4 = R_(d e)$, $R_5 = R_(f a)$; $r_1 = R_(b c)$ и $r_2 = R_(e f)$ — внутренние сопротивления источников $E_1$ и $E_2$ (обозначения узлов — по схеме стенда).

#figure(
  caption: [Сопротивления элементов схемы],
  table(
    columns: (1fr,) * 7,
    align: center + horizon,
    table.header([$r_1$, Ом], [$r_2$, Ом], [$R_1$, Ом], [$R_2$, Ом], [$R_3$, Ом], [$R_4$, Ом], [$R_5$, Ом]),
    ..(R.r1, R.r2, R.R1, R.R2, R.R3, R.R4, R.R5).map(dc),
  ),
) <params>

== Расчёт методом эквивалентного генератора

Разомкнём исследуемую ветвь $a$–$b$ (рисунок @circ-xx). В контуре $E_1$–$R_1$–$R_3$–$R_2$ протекает ток $I_"хх"$, а напряжение холостого хода равно напряжению на резисторе $R_3$:
$ I_"хх" = E_1 / (R_1 + R_2 + R_3) = #dc(exp.E1) / (#dc(R.R1) + #dc(R.R2) + #dc(R.R3)) = #n(Ixx, d: 4) " А"; $
$ U_"хх" = I_"хх" R_3 = #n(Ixx, d: 4) dot #dc(R.R3) = #n(Uxx) " В". $

#lab-figure(
  caption: [Схема для расчёта напряжения холостого хода],
  above: -1em,
  minus: 0.5em,
  circuit-better(scale-factor: 80%, {
    import zap: *

    node-better("TL", (0, 6))
    node-better("BL", (0, 0))
    node-better("c", (6, 6), visible: true)
    node-better("d", (6, 0), visible: true)
    node-better("a", (10, 6), label: (content: $a$, anchor: "east"))
    node-better("b", (10, 0), label: (content: $b$, anchor: "east"))

    source-better("E1", "BL", "TL", arrow-dir: "forward", label: (content: $E_1$, anchor: "left"))
    resistor-better(
      "R1",
      "TL",
      "c",
      label: (content: $R_1$, anchor: "bottom"),
      arrow-label: $I_"хх"$,
      arrow-side: "top",
      arrow-dir: "forward",
    )
    resistor-better("R2", "d", "BL", label: (content: $R_2$, anchor: "top"))
    resistor-better("R3", "c", "d", label: (content: $R_3$, anchor: "left"))
    wire("c", "a")
    wire("d", "b")

    // Напряжение холостого хода между разомкнутыми зажимами
    cetz.draw.line((10, 5.4), (10, 0.6), mark: (end: ">", fill: black), stroke: 1.2pt)
    cetz.draw.content((10.3, 3), anchor: "west", $U_"хх"$)
    terminal((10, 6))
    terminal((10, 0))
  }),
) <circ-xx>

Замкнём зажимы $a$–$b$ накоротко (рисунок @circ-kz). Резистор $R_3$ оказывается закороченным, и ток короткого замыкания определяется только сопротивлениями $R_1$ и $R_2$:
$ I_"кз" = E_1 / (R_1 + R_2) = #dc(exp.E1) / (#dc(R.R1) + #dc(R.R2)) = #n(Ikz, d: 4) " А". $

#lab-figure(
  caption: [Схема для расчёта тока короткого замыкания],
  above: -1em,
  minus: 0.5em,
  circuit-better(scale-factor: 80%, {
    import zap: *

    node-better("TL", (0, 6))
    node-better("BL", (0, 0))
    node-better("c", (6, 6), visible: true)
    node-better("d", (6, 0), visible: true)
    node-better("a", (10, 6), label: (content: $a$, anchor: "east"))
    node-better("b", (10, 0), label: (content: $b$, anchor: "east"))

    source-better("E1", "BL", "TL", arrow-dir: "forward", label: (content: $E_1$, anchor: "left"))
    resistor-better("R1", "TL", "c", label: (content: $R_1$, anchor: "top"))
    resistor-better("R2", "d", "BL", label: (content: $R_2$, anchor: "top"))
    resistor-better("R3", "c", "d", label: (content: $R_3$, anchor: "left"))
    wire("c", "a")
    wire("d", "b")
    current-arrow(
      "kz",
      "a",
      "b",
      arrow-label: $I_"кз"$,
      arrow-side: "right",
      arrow-dir: "forward",
      arrow-offset: 0.35,
    )
  }),
) <circ-kz>

Внутреннее сопротивление эквивалентного генератора найдём по опытам холостого хода и короткого замыкания и проверим расчётом по схеме рисунка @circ-rkz, в которой источник $E_1$ заменён его внутренним сопротивлением (для идеального источника — нулём):
$ R_"кз" = U_"хх" / I_"кз" = #n(Uxx) / #n(Ikz, d: 4) = #n(Rkz, d: 2) " Ом"; $
$ R_"кз" = ((R_1 + R_2) R_3) / (R_1 + R_2 + R_3) = ((#dc(R.R1) + #dc(R.R2)) dot #dc(R.R3)) / (#dc(R.R1) + #dc(R.R2) + #dc(R.R3)) = #n((R.R1 + R.R2) * R.R3 / (R.R1 + R.R2 + R.R3), d: 2) " Ом". $

В протоколе стенда $R_"кз" = #dc(exp.Rkz)$ Ом, потому что стенд делит $U_"хх"$ на значение $I_"кз"$, округлённое до #dc(exp.Ikz) А.

#lab-figure(
  caption: [Схема для расчёта внутреннего сопротивления],
  above: -1em,
  minus: 0.5em,
  circuit-better(scale-factor: 80%, {
    import zap: *

    node-better("TL", (0, 6))
    node-better("BL", (0, 0))
    node-better("c", (6, 6), visible: true)
    node-better("d", (6, 0), visible: true)
    node-better("a", (10, 6), label: (content: $a$, anchor: "east"))
    node-better("b", (10, 0), label: (content: $b$, anchor: "east"))

    wire("BL", "TL")
    resistor-better("R1", "TL", "c", label: (content: $R_1$, anchor: "top"))
    resistor-better("R2", "d", "BL", label: (content: $R_2$, anchor: "top"))
    resistor-better("R3", "c", "d", label: (content: $R_3$, anchor: "left"))
    wire("c", "a")
    wire("d", "b")
    terminal((10, 6))
    terminal((10, 0))
  }),
) <circ-rkz>

Заменим активный двухполюсник эквивалентным генератором с ЭДС $E_"г" = U_"хх"$ и внутренним сопротивлением $R_"кз"$ (рисунок @circ-eg). Ток исследуемой ветви, направленный от $a$ к $b$:
$ I_"2расч" = (U_"хх" - E_2) / (R_"кз" + R_4 + R_5) = (#n(Uxx) - #dc(exp.E2)) / (#n(Rkz, d: 2) + #dc(R.R4) + #dc(R.R5)) = #n(I2-calc, d: 4) " А". $

#lab-figure(
  caption: [Схема замещения цепи с эквивалентным генератором],
  above: -1em,
  minus: 0.5em,
  circuit-better(scale-factor: 80%, {
    import zap: *

    node-better("TL", (0, 6))
    node-better("BL", (0, 0))
    node-better("a", (5, 6), visible: true, label: (content: $a$, anchor: "north"))
    node-better("b", (5, 0), visible: true, label: (content: $b$, anchor: "south"))
    node-better("TR", (11, 6))
    node-better("BR", (11, 0))

    source-better("Eg", "BL", "TL", arrow-dir: "forward", label: (content: $E_"г" = U_"хх"$, anchor: "left"))
    resistor-better("Rkz", "TL", "a", label: (content: $R_"кз"$, anchor: "bottom"))
    resistor-better(
      "R4",
      "a",
      "TR",
      label: (content: $R_4$, anchor: "bottom"),
      arrow-label: $I_"2расч"$,
      arrow-side: "top",
      arrow-dir: "forward",
    )
    source-better("E2", "BR", "TR", arrow-dir: "forward", label: (content: $E_2$, anchor: "right"))
    resistor-better("R5", "BR", "b", label: (content: $R_5$, anchor: "top"))
    wire("b", "BL")
  }),
) <circ-eg>

Знак «минус» означает, что ток направлен от $b$ к $a$, то есть по направлению ЭДС $E_2$: ЭДС $E_2$ больше напряжения холостого хода, и источник $E_2$ отдаёт энергию в остальную часть цепи. Тот же вывод следует из первого закона Кирхгофа для верхнего узла схемы рисунка @circ-main: ток $I_2$ втекает в узел вместе с $I_1$, и $I_1 + |I_2| = #dc(exp.I1) + #dc(exp.I2) = #n(exp.I1 + exp.I2) approx I_3 = #dc(exp.I3)$ А.

Модуль рассчитанного тока $|I_"2расч"| = #n(calc.abs(I2-calc), d: 4)$ А (в протоколе стенда — #dc(exp.I2-calc) А) близок к измеренному $I_2 = #dc(exp.I2)$ А: расхождение составляет #n(I2-diff, d: 4) А, или #n(I2-diff / exp.I2 * 100, d: 1) % от измеренного значения. Оно объясняется тем, что методика не учитывает внутренние сопротивления источников $r_1$, $r_2$ и сопротивления амперметров, а источники являются выпрямителями с пульсирующим напряжением; кроме того, ток $I_2$ измерен с точностью до 0,001 А, что для #dc(exp.I2) А уже даёт около 2 % погрешности.

= Исследование условий передачи энергии от активного двухполюсника нагрузке

Схема эксперимента представлена на рисунке @circ-load. Активный двухполюсник образован источником $E_3$ и резисторами $R_6$, $R_7$, нагрузкой служит магазин сопротивлений $R_17$. Напряжение $U_1$ на входе линии измерялось вольтметром PV11, напряжение $U_2$ на зажимах нагрузки — вольтметром PV21, ток $I$ — амперметром PA22. Сопротивление $R_17$ уменьшалось от максимального значения (около 100 Ом) до нуля с шагом 10 Ом.

#lab-figure(
  caption: [Схема для исследования передачи энергии нагрузке],
  above: -1em,
  minus: 0.5em,
  circuit-better(scale-factor: 80%, {
    import zap: *

    node-better("TL", (0, 6))
    node-better("BL", (0, 0))
    node-better("T1", (3, 6), visible: true)
    node-better("B1", (3, 0), visible: true)
    node-better("T2", (7, 6))
    node-better("T3", (10, 6), visible: true)
    node-better("B3", (10, 0), visible: true)
    node-better("T4", (13, 6))
    node-better("B4", (13, 0))

    source-better("E3", "BL", "TL", arrow-dir: "forward", label: (content: $E_3$, anchor: "left"))
    wire("TL", "T1")
    wire("B1", "BL")
    voltmeter("PV11", "T1", "B1")
    cetz.draw.content((3.7, 3), anchor: "west", $U_1$)

    resistor-better(
      "R6",
      "T1",
      "T2",
      label: (content: $R_6$, anchor: "bottom"),
      arrow-label: $I$,
      arrow-side: "top",
      arrow-dir: "forward",
    )
    ammeter("PA22", "T2", "T3")
    resistor("R17", "T3", "B3", variable: true)
    cetz.draw.content((10.8, 3), anchor: "west", $R_17$)
    resistor-better("R7", "B3", "B1", label: (content: $R_7$, anchor: "top"))

    wire("T3", "T4")
    wire("B3", "B4")
    voltmeter("PV21", "T4", "B4")
    cetz.draw.content((13.7, 3), anchor: "west", $U_2$)
  }),
) <circ-load>

Мощность $P_1$ на входе линии, мощность $P_2$ в нагрузке, сопротивление нагрузки $R_"н"$ и коэффициент полезного действия $eta$ рассчитываются по формулам
$ P_1 = U_1 I; quad P_2 = U_2 I; quad R_"н" = U_2 / I; quad eta = P_2 / P_1 dot 100 % = U_2 / U_1 dot 100 %. $

Пример расчёта для первой строки таблицы @power ($I = #dc(p-first.I)$ А):
$ P_1 = #dc(p-first.U1) dot #dc(p-first.I) = #n(p-first.P1, d: 4) " Вт"; $
$ P_2 = #dc(p-first.U2) dot #dc(p-first.I) = #n(p-first.P2, d: 4) " Вт"; $
$ R_"н" = #dc(p-first.U2) / #dc(p-first.I) = #n(p-first.Rn, d: 2) " Ом"; $
$ eta = #n(p-first.P2, d: 4) / #n(p-first.P1, d: 4) dot 100 % = #n(p-first.eta, d: 2) %. $

#figure(
  caption: [Исследование условий передачи энергии от активного двухполюсника нагрузке],
  table(
    columns: (1fr,) * 7,
    align: center + horizon,
    table.header([$I$, А], [$U_1$, В], [$U_2$, В], [$R_"н"$, Ом], [$P_1$, Вт], [$P_2$, Вт], [$eta$, %]),
    ..power-rows
      .map(r => (
        n(r.I),
        n(r.U1),
        n(r.U2),
        n(r.Rn, d: 2),
        n(r.P1, d: 4),
        n(r.P2, d: 4),
        n(r.eta, d: 2),
      ))
      .flatten(),
  ),
) <power>

== Параметры активного двухполюсника

Согласно методическим указаниям, $R_"вх" = U_"хх" / I_"кз"$, где $U_"хх"$ — напряжение $U_2$ при отключённом $R_17$, а $I_"кз"$ — ток $I$ при $R_17 = 0$. Опыт холостого хода в протоколе не записан: в столбцы $R_"вх"$ и $U_"хх"$ стенд занёс значения для последней строки, $U_"хх" = #dc(stand-Uxx)$ В и $R_"вх" = #dc(stand-Uxx) slash #dc(p-last.I) = #dc(stand-Rin)$ Ом. Это напряжение и сопротивление нагрузки в режиме, близком к короткому замыканию, а не параметры двухполюсника.

Поэтому параметры определены по внешней характеристике. Для линейного активного двухполюсника она является прямой
$ U_2 = U_"хх" - R_"вх" I, $
и экспериментальные точки действительно ложатся на прямую (рисунок @plot-u). По крайним точкам таблицы @power:
$ R_"вх" = (U_2^' - U_2^('')) / (I^('') - I^') = (#dc(p-first.U2) - #dc(p-last.U2)) / (#dc(p-last.I) - #dc(p-first.I)) = #n(Rin, d: 1) " Ом"; $
$ U_"хх" = U_2^' + R_"вх" I^' = #dc(p-first.U2) + #n(Rin, d: 1) dot #dc(p-first.I) = #n(Uxx2, d: 2) " В"; $
$ I_"кз" = U_"хх" / R_"вх" = #n(Uxx2, d: 2) / #n(Rin, d: 1) = #n(Ikz2, d: 4) " А". $

Полученный ток короткого замыкания близок к току в последней строке таблицы ($#dc(p-last.I)$ А при $R_17 approx 0$), а $U_"хх"$ близко к входному напряжению $U_1$: при $I = 0$ падение напряжения на $R_6$ и $R_7$ отсутствует.

Мощность в нагрузке максимальна в согласованном режиме, когда $R_"н" = R_"вх"$:
$ I = I_"кз" / 2 = #n(I-opt, d: 4) " А"; $
$ P_(2 max) = U_"хх"^2 / (4 R_"вх") = #n(Uxx2, d: 2)^2 / (4 dot #n(Rin, d: 1)) = #n(P2-max, d: 4) " Вт"; quad eta = 50 %. $

Графики зависимостей $U_1 = f(I)$, $U_2 = f(I)$, $P_1 = f(I)$, $P_2 = f(I)$ и $eta = f(I)$ представлены на рисунках @plot-u, @plot-p и @plot-eta. Сплошные линии с точками — эксперимент, штриховые — расчёт по найденным $U_"хх"$ и $R_"вх"$.

// Общий вид графиков
#let power-plot(y-label, y-max, y-tick-step, legend, body) = cetz.canvas({
  cetz.draw.set-style(
    axes: (x: (tick: (label: (offset: 1em)), label: (offset: -0.5em))),
    legend: (fill: white, offset: (-0.2, -0.9)),
  )
  plot.plot(
    size: (14, 6),
    axis-style: "left",
    x-label: text(font: "Times New Roman", size: 12pt)[$I$, А],
    y-label: text(font: "Times New Roman", size: 12pt)[#y-label],
    x-min: 0,
    x-max: 0.11,
    y-min: 0,
    y-max: y-max,
    x-tick-step: 0.01,
    y-tick-step: y-tick-step,
    x-format: tick,
    y-format: tick,
    legend: legend,
    body,
  )
})

#let measured(pts, label, color) = plot.add(pts, label: label, mark: "o", mark-size: 0.10, style: (stroke: color + 1pt))
#let theory(f, label, color) = plot.add(
  f,
  domain: (0, Ikz2),
  samples: 100,
  label: label,
  style: (stroke: (paint: color, thickness: 1pt, dash: "dashed")),
)

#figure(
  power-plot([$U_1$, $U_2$, В], 24, 4, "inner-north-east", {
    measured(power-rows.map(r => (r.I, r.U1)), $U_1$, blue)
    measured(power-rows.map(r => (r.I, r.U2)), $U_2$, red)
    theory(I => Uxx2 - Rin * I, [$U_2$, расчёт], red)
  }),
  caption: [Зависимости $U_1 = f(I)$, $U_2 = f(I)$],
) <plot-u>

#figure(
  power-plot([$P_1$, $P_2$, Вт], 2.4, 0.4, "inner-north-east", {
    measured(power-rows.map(r => (r.I, r.P1)), $P_1$, blue)
    measured(power-rows.map(r => (r.I, r.P2)), $P_2$, red)
    theory(I => Uxx2 * I - Rin * I * I, [$P_2$, расчёт], red)
    plot.add-vline(I-opt, style: (stroke: (paint: gray, thickness: 0.8pt, dash: "dotted")))
  }),
  caption: [Зависимости $P_1 = f(I)$, $P_2 = f(I)$; пунктир — согласованный режим],
) <plot-p>

#figure(
  power-plot([$eta$, %], 100, 20, "inner-north-east", {
    measured(power-rows.map(r => (r.I, r.eta)), $eta$, blue)
    theory(I => (Uxx2 - Rin * I) / Uxx2 * 100, [$eta$, расчёт], blue)
  }),
  caption: [Зависимость $eta = f(I)$],
) <plot-eta>

Входное напряжение $U_1$ почти не зависит от тока (#n(p-last.U1)–#n(p-first.U1) В), поэтому мощность $P_1 = U_1 I$ растёт практически пропорционально току: с #n(p-first.P1, d: 4) до #n(p-last.P1, d: 4) Вт. Напряжение на нагрузке $U_2$ линейно уменьшается с #n(p-first.U2) до #n(p-last.U2) В, мощность $P_2$ — с #n(p-first.P2, d: 4) до #n(p-last.P2, d: 4) Вт, КПД — с #n(p-first.eta, d: 1) до #n(p-last.eta, d: 1) %.

Возможны три характерных режима работы активного двухполюсника:
- холостой ход ($R_"н" -> infinity$): $I = 0$, $U_2 = U_"хх"$, $P_2 = 0$, $eta -> 100 %$;
- согласованный режим ($R_"н" = R_"вх"$): мощность в нагрузке максимальна, $eta = 50 %$;
- короткое замыкание ($R_"н" = 0$): $I = I_"кз"$, $U_2 = 0$, $P_2 = 0$, $eta = 0$, а вся мощность рассеивается внутри двухполюсника.

Наибольшее сопротивление магазина $R_17$ (около 100 Ом) меньше $R_"вх" approx #n(Rin, d: 0)$ Ом, поэтому все измерения лежат между согласованным режимом и коротким замыканием, на правой ветви параболы $P_2 = U_"хх" I - R_"вх" I^2$: с ростом тока мощность нагрузки и КПД только убывают. Первая точка ($R_"н" = #n(p-first.Rn, d: 1)$ Ом) ближе всего к согласованному режиму: $P_2 = #n(p-first.P2, d: 3)$ Вт при максимально возможной #n(P2-max, d: 3) Вт, КПД #n(p-first.eta, d: 1) % при 50 % в согласованном режиме.

= Вывод
В ходе выполнения лабораторной работы экспериментально исследован активный двухполюсник и проверен метод эквивалентного генератора. Для цепи с двумя источниками рассчитаны напряжение холостого хода $U_"хх" = #n(Uxx)$ В, ток короткого замыкания $I_"кз" = #n(Ikz, d: 3)$ А и внутреннее сопротивление $R_"кз" = #n(Rkz, d: 2)$ Ом; эти значения совпали с вычисленными стендом. Ток исследуемой ветви, найденный методом эквивалентного генератора, $|I_"2расч"| = #n(calc.abs(I2-calc), d: 4)$ А отличается от измеренного $I_2 = #dc(exp.I2)$ А на #n(I2-diff / exp.I2 * 100, d: 0) %, что объясняется неучтёнными внутренними сопротивлениями источников и приборов и погрешностью измерений.

При исследовании передачи энергии нагрузке определены параметры второго двухполюсника: $U_"хх" approx #n(Uxx2, d: 1)$ В, $R_"вх" approx #n(Rin, d: 0)$ Ом, $I_"кз" approx #n(Ikz2, d: 3)$ А. При увеличении тока от #dc(p-first.I) до #dc(p-last.I) А напряжение на нагрузке падает с #n(p-first.U2, d: 2) до #n(p-last.U2, d: 2) В, мощность нагрузки — с #n(p-first.P2, d: 3) до #n(p-last.P2, d: 3) Вт, КПД — с #n(p-first.eta, d: 1) до #n(p-last.eta, d: 1) %. Максимальная мощность в нагрузке #n(P2-max, d: 2) Вт достигается при $R_"н" = R_"вх"$ и КПД 50 %, поэтому согласованный режим выгоден там, где важна мощность, а не экономичность передачи.

Больше всего в работе мне понравилось, что сложную цепь с несколькими источниками и резисторами можно заменить всего двумя параметрами — $U_"хх"$ и $R_"вх"$ — и по ним предсказать ток в любой нагрузке. Вопросы вызвали значения $R_"вх"$ и $U_"хх"$, которые стенд записал в таблицу передачи энергии: они оказались параметрами последней точки, а не двухполюсника, и пришлось определять их по внешней характеристике. Зато это наглядно показало, что результаты автоматических вычислений стенда нужно проверять.
