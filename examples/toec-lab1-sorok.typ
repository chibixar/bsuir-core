#import "../lib.typ": *
#import "@local/typst-bsuir-core:1.18.8": *

#show: stp.with(numbering: "global", section-pagebreak: false)

#title-page(
  kind: "lab",
  //faculty: "компьютерных систем и сетей",
  department: "теоретических основ электротехники",
  discipline: "Теория электрических цепей",
  number: 1,
  variant: 5,
  topic: [Исследование методом наложения цепи постоянного тока],
  student: (name: "Сороколетов Д.А.", group: "562201"),
  supervisor: "Хмыль А.А.",
)

= Цель работы
Экспериментальная проверка метода наложения, принципа взаимосвязи, построение потенциальной диаграммы по опытным данным.

= Расчёт домашнего задания

Исходные данные варианта представлены в таблице @src_data.

#figure(
  caption: [Исходные данные],
  table(
    columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
    align: center,
    table.header(
      table.cell(rowspan: 2, align: horizon)[№ варианта],
      [$E_1$], [$E_3$], [$R_1$], [$R_2$], [$R_3$], [$R_4$], [$R_5$], [$R_6$],
      table.cell(rowspan: 2, align: horizon)[Схемный\ нуль],
      [В], [В], [кОм], [кОм], [кОм], [кОм], [кОм], [кОм],
    ),
    [5], [10], [30], [3,9], [0,75], [2,0], [4,7], [1,5], [2,0], [д],
  ),
) <src_data>

#lab-figure(
  caption: [Схема электрической цепи],
  above: -2em,
  minus: 1em,
  circuit-better(scale-factor: 80%, {
    import zap: *

    node-better("e", (0, 3.5), label: (content: "e", anchor: "west"), visible: true)
    node-better("a", (5, 7), label: (content: "a", anchor: "north"), visible: true)
    node-better("б", (11, 7), label: (content: "б", anchor: "north"), visible: true)
    node-better("в", (16, 3.5), label: (content: "в", anchor: "east"), visible: true)
    node-better("д", (5, 0), label: (content: "д", anchor: "south"), visible: true)
    node-better("г", (11, 0), label: (content: "г", anchor: "south"), visible: true)

    wire("д", (0, 0))
    source-better("E1", (0, 0), "e", arrow-dir: "up", label: (content: $E_1$, anchor: "left"))
    resistor-better(
      "R1",
      "e",
      (0, 7),
      label: (content: $R_1$, anchor: "right"),
      arrow-label: $I_1$,
      arrow-side: "left",
      arrow-dir: "up",
    )
    wire((0, 7), "a")

    resistor-better(
      "R2",
      "a",
      "б",
      label: (content: $R_2$, anchor: "top"),
      arrow-label: $I_2$,
      arrow-side: "bottom",
      arrow-dir: "right",
    )

    resistor-better(
      "R5",
      "a",
      "д",
      label: (content: $R_5$, anchor: "left"),
      arrow-label: $I_5$,
      arrow-side: "right",
      arrow-dir: "down",
    )
    resistor-better(
      "R4",
      "б",
      "г",
      label: (content: $R_4$, anchor: "right"),
      arrow-label: $I_4$,
      arrow-side: "left",
      arrow-dir: "down",
    )

    wire("г", (16, 0))
    source-better("E3", (16, 0), "в", arrow-dir: "up", label: (content: $E_3$, anchor: "right"))
    resistor-better(
      "R3",
      "в",
      (16, 7),
      label: (content: $R_3$, anchor: "left"),
      arrow-label: $I_3$,
      arrow-side: "right",
      arrow-dir: "up",
    )
    wire((16, 7), "б")

    resistor-better(
      "R6",
      "г",
      "д",
      label: (content: $R_6$, anchor: "bottom"),
      arrow-label: $I_6$,
      arrow-side: "top",
      arrow-dir: "left",
    )
  }),
) <1>

Рассчитаем частичные токи, создаваемые источником $E_1$ в схеме рисунка~@1.

#lab-figure(
  caption: [Схема электрической цепи для расчета частичных токов, создаваемых источником $E_1$],
  above: -2em,
  minus: 1em,
  circuit-better(scale-factor: 80%, {
    import zap: *

    node-better("e", (0, 3.5), visible: false)
    node-better("a", (5, 7), visible: true)
    node-better("б", (11, 7), visible: true)
    node-better("в", (16, 3.5))
    node-better("д", (5, 0), visible: true)
    node-better("г", (11, 0), visible: true)

    wire("д", (0, 0))
    source-better("E1", (0, 0), "e", arrow-dir: "up", label: (content: $E_1$, anchor: "left"))
    resistor-better(
      "R1",
      "e",
      (0, 7),
      label: (content: $R_1$, anchor: "right"),
      arrow-label: $I'_1$,
      arrow-side: "left",
      arrow-dir: "up",
    )
    wire((0, 7), "a")

    resistor-better(
      "R2",
      "a",
      "б",
      label: (content: $R_2$, anchor: "top"),
      arrow-label: $I'_2$,
      arrow-side: "bottom",
      arrow-dir: "right",
    )

    resistor-better(
      "R5",
      "a",
      "д",
      label: (content: $R_5$, anchor: "left"),
      arrow-label: $I'_5$,
      arrow-side: "right",
      arrow-dir: "down",
    )
    resistor-better(
      "R4",
      "б",
      "г",
      label: (content: $R_4$, anchor: "right"),
      arrow-label: $I'_4$,
      arrow-side: "left",
      arrow-dir: "down",
    )

    wire("г", (16, 0))
    wire((16, 0), (16, 4))
    resistor-better(
      "R3",
      "в",
      (16, 7),
      label: (content: $R_3$, anchor: "left"),
      arrow-label: $I'_3$,
      arrow-side: "right",
      arrow-dir: "down",
    )
    wire((16, 7), "б")

    resistor-better(
      "R6",
      "г",
      "д",
      label: (content: $R_6$, anchor: "bottom"),
      arrow-label: $I'_6$,
      arrow-side: "top",
      arrow-dir: "left",
    )
  }),
) <2>

Параллельно включенные сопротивления $R_3$ и $R_4$ (см. рис. @2), заменяем эквивалентным сопротивлением $R_34$ (см. рис. @3).

// Расчет параллельного соединения
#let calc-par(name, r1, r2, v1, v2, res, unit: "кОм", d-args: 2, d-res: 3) = {
  let f1 = _fmt(v1, digits: d-args)
  let f2 = _fmt(v2, digits: d-args)
  let fres = _fmt(res, digits: d-res)
  [
    $ R_#name = (R_#r1 R_#r2) / (R_#r1 + R_#r2) = (#f1 dot #f2) / (#f1 + #f2) = #fres #unit. $
  ]
}

// Расчет последовательного соединения
#let calc-seq(name, rs, vs, res, unit: "кОм", d-args: 2, d-res: 3) = {
  let fvs = _fmt(vs, digits: d-args)
  let fres = _fmt(res, digits: d-res)
  [
    $ R_#name = #rs.map(r => $R_#r$).join($+$) = #fvs.join($+$) = #fres #unit. $
  ]
}

// Базовое деление (Закон Ома)
#let calc-div(left, top-sym, bot-sym, top-val, bot-val, res, unit: "мА", d-args: 2, d-res: 3) = {
  let ftop = _fmt(top-val, digits: d-args)
  let fbot = _fmt(bot-val, digits: d-args)
  let fres = _fmt(res, digits: d-res)
  [
    $ #left = #top-sym / #bot-sym = #ftop / #fbot = #fres #unit. $
  ]
}

// Правило плеч
#let calc-shoulder(
  left,
  i-sym,
  r-top,
  r-bot,
  i-val,
  top-val,
  bot-val,
  res,
  unit: "мА",
  d-args: 2,
  d-res: 3,
) = {
  let fi = _fmt(i-val, digits: d-args)
  let ftop = _fmt(top-val, digits: d-args)
  let fbot = _fmt(bot-val, digits: d-args)
  let fres = _fmt(res, digits: d-res)
  [
    $ #left = #i-sym #r-top / (#r-bot) = #fi (#ftop) / (#fbot) = #fres #unit. $
  ]
}

#calc-par("34", "3", "4", [2,0], [4,7], [1,403])

#lab-figure(
  above: -2em,
  minus: 1em,
  circuit-better(scale-factor: 80%, {
    import zap: *
    node-better("e", (0, 3.5), visible: false)
    node-better("a", (5, 7), visible: true)
    node-better("б", (11, 7), visible: false)
    node-better("д", (5, 0), visible: true)
    node-better("г", (11, 0), visible: false)

    wire("д", (0, 0))
    source-better("E1", (0, 0), "e", arrow-dir: "up", label: (content: $E_1$, anchor: "left"))
    resistor-better(
      "R1",
      "e",
      (0, 7),
      label: (content: $R_1$, anchor: "right"),
      arrow-label: $I'_1$,
      arrow-side: "left",
      arrow-dir: "up",
    )
    wire((0, 7), "a")
    resistor-better(
      "R2",
      "a",
      "б",
      label: (content: $R_2$, anchor: "top"),
      arrow-label: $I'_2$,
      arrow-side: "bottom",
      arrow-dir: "right",
    )
    resistor-better(
      "R5",
      "a",
      "д",
      label: (content: $R_5$, anchor: "left"),
      arrow-label: $I'_5$,
      arrow-side: "right",
      arrow-dir: "down",
    )
    resistor-better(
      "R34",
      "б",
      "г",
      label: (content: $R_34$, anchor: "right"),
      arrow-label: $I'_4$,
      arrow-side: "left",
      arrow-dir: "down",
    )
    resistor-better(
      "R6",
      "г",
      "д",
      label: (content: $R_6$, anchor: "bottom"),
      arrow-label: $I'_6$,
      arrow-side: "top",
      arrow-dir: "left",
    )
  }),
) <3>

Последовательно включенные сопротивления $R_34$, $R_2$ и $R_6$ (см. рис. @3), заменяем эквивалентным сопротивлением $R_2346$ (см. рис. @4).

Получаем

#calc-seq("2346", ("2", "6", "34"), ([0,75], [2,0], [1,403]), [4,153])

#lab-figure(
  above: -2em,
  minus: 1em,
  circuit-better(scale-factor: 70%, {
    import zap: *
    node-better("e", (0, 7))
    node-better("a", (5, 7), visible: true)
    node-better("д", (5, 0), visible: true)

    wire((0, 0), "д")
    source-better("E1", (0, 0), "e", arrow-dir: "up", label: (content: $E_1$, anchor: "west"))
    resistor-better("R1", "e", "a", label: (content: $R_1$, anchor: "top"))
    resistor-better("R5", "a", "д", label: (content: $R_5$, anchor: "west"))

    node-better("б", (11, 7), visible: false)
    node-better("г", (11, 0), visible: false)
    wire("a", "б")
    wire("д", "г")
    resistor-better("R2346", "б", "г", label: (content: $R_2346$, anchor: "east"))
  }),
) <4>

Параллельно включенные сопротивления $R_2346$ и $R_5$ (см. рис. @4), заменяем эквивалентным сопротивлением $R_23456$ (см. рис. @5).

Получаем
#calc-par("23456", "5", "2346", [1,5], [4,153], [1,102])

#lab-figure(
  above: -2em,
  minus: 1em,
  circuit-better(scale-factor: 70%, {
    import zap: *
    node-better("e", (0, 7))
    node-better("a", (5, 7))
    node-better("д", (5, 0))

    wire((0, 0), "д")
    source-better("E1", (0, 0), "e", arrow-dir: "up", label: (content: $E_1$, anchor: "west"))
    resistor-better("R1", "e", "a", label: (content: $R_1$, anchor: "top"))

    wire("a", (10, 7))
    wire("д", (10, 0))
    resistor-better("R23456", (10, 7), (10, 0), label: (content: $R_23456$, anchor: "east"))
  }),
) <5>

В полученной одноконтурной схеме (см. рис. @6) определяем её эквивалентное сопротивление:
#calc-seq("экв", ("1", "23456"), ([3,9], [1,102]), [5,002])

#lab-figure(
  above: -2em,
  minus: 1em,
  caption: [Одноконтурная схема],
  circuit-better(scale-factor: 70%, {
    import zap: *
    node("e", (0, 7))
    wire((0, 0), (5, 0))
    wire("e", (5, 7))
    source-better("E1", (0, 0), "e", arrow-dir: "up", label: (content: $E_1$, anchor: "west"))
    resistor-better("Req", (5, 7), (5, 0), label: (content: $R_"экв"$, anchor: "east"))
  }),
) <6>

Определяем частичный ток $I'_1$ по закону Ома в схеме, представленной на рисунке @6.

Получаем
#calc-div($I'_1$, $E_1$, $R_"экв"$, [10], [5,002], [1,999])

По "правилу плеч" определяем частичный ток $I'_5$ в схеме, представленной на рисунке @4.

Получаем
#calc-shoulder($I'_5$, $I'_1$, $R_2346$, $R_5 + R_2346$, [1,999], [4,153], [1,5 + 4,153], [1,469])

По первому закону Кирхгофа определяем частичные токи $I'_2$ и $I'_6$ в схеме, представленной на рисунке @3.

Получаем
$ I'_2 = I'_6 = I'_1 - I'_5 = 1.999 - 1.469 = 0.530 " мА". $

По "правилу плеч" определяем частичный ток $I'_4$ в схеме, представленной на рисунке @2.

Получаем
#calc-shoulder($I'_4$, $I'_2$, $R_3$, $R_3 + R_4$, [0,530], [2,0], [2,0 + 4,7], [0,158])

По первому закону Кирхгофа определяем частичный ток $I'_3$ в схеме, представленной на рисунке @2.

Получаем
$ I'_3 = I'_2 - I'_4 = 0.530 - 0.158 = 0.372 " мА". $

Рассчитаем частичные токи, создаваемые источником $E_3$ в схеме рисунка~@7.

#lab-figure(
  caption: [Схема электрической цепи для расчета частичных токов, создаваемых источником $E_3$],
  above: -2em,
  minus: 1em,
  circuit-better(scale-factor: 80%, {
    import zap: *

    node-better("e", (0, 3.5))
    node-better("a", (5, 7), visible: true)
    node-better("б", (11, 7), visible: true)
    node-better("в", (16, 3.5), visible: false)
    node-better("д", (5, 0), visible: true)
    node-better("г", (11, 0), visible: true)

    wire((0, 0), "д")
    wire((0, 0), "e")
    resistor-better(
      "R1",
      "e",
      (0, 7),
      label: (content: $R_1$, anchor: "right"),
      arrow-label: $I''_1$,
      arrow-side: "left",
      arrow-dir: "down",
    )
    wire((0, 7), "a")

    resistor-better(
      "R5",
      "a",
      "д",
      label: (content: $R_5$, anchor: "left"),
      arrow-label: $I''_5$,
      arrow-side: "right",
      arrow-dir: "down",
    )
    resistor-better(
      "R2",
      "a",
      "б",
      label: (content: $R_2$, anchor: "top"),
      arrow-label: $I''_2$,
      arrow-side: "bottom",
      arrow-dir: "left",
    )
    resistor-better(
      "R4",
      "б",
      "г",
      label: (content: $R_4$, anchor: "right"),
      arrow-label: $I''_4$,
      arrow-side: "left",
      arrow-dir: "down",
    )

    wire("г", (16, 0))
    source-better("E3", (16, 0), "в", arrow-dir: "up", label: (content: $E_3$, anchor: "right"))
    resistor-better(
      "R3",
      "в",
      (16, 7),
      label: (content: $R_3$, anchor: "left"),
      arrow-label: $I''_3$,
      arrow-side: "right",
      arrow-dir: "up",
    )
    wire((16, 7), "б")

    resistor-better(
      "R6",
      "г",
      "д",
      label: (content: $R_6$, anchor: "bottom"),
      arrow-label: $I''_6$,
      arrow-side: "top",
      arrow-dir: "right",
    )
  }),
) <7>

Параллельно включенные сопротивления $R_1$ и $R_5$ (см. рис. @7), заменяем эквивалентным сопротивлением $R_15$ (см. рис. @8).

Получаем
#calc-par("15", "1", "5", [3,9], [1,5], [1,083])

#lab-figure(
  above: -3em,
  minus: 2em,
  circuit-better(scale-factor: 70%, {
    import zap: *
    node-better("a", (5, 7), visible: true)
    node-better("б", (11, 7), visible: true)
    node-better("в", (16, 3.5), visible: false)
    node-better("д", (5, 0), visible: true)
    node-better("г", (11, 0), visible: true)

    resistor-better("R15", "a", "д", label: (content: $R_15$, anchor: "west"))
    resistor-better(
      "R2",
      "a",
      "б",
      label: (content: $R_2$, anchor: "top"),
      arrow-label: $I''_2$,
      arrow-side: "bottom",
      arrow-dir: "left",
    )
    resistor-better(
      "R4",
      "б",
      "г",
      label: (content: $R_4$, anchor: "east"),
      arrow-label: $I''_4$,
      arrow-side: "west",
      arrow-dir: "down",
    )

    wire("г", (16, 0))
    source-better("E3", (16, 0), "в", arrow-dir: "up", label: (content: $E_3$, anchor: "right"))
    resistor-better(
      "R3",
      "в",
      (16, 7),
      label: (content: $R_3$, anchor: "left"),
      arrow-label: $I''_3$,
      arrow-side: "right",
      arrow-dir: "up",
    )
    wire((16, 7), "б")

    resistor-better(
      "R6",
      "д",
      "г",
      label: (content: $R_6$, anchor: "bottom"),
      arrow-label: $I''_6$,
      arrow-side: "top",
      arrow-dir: "right",
    )
  }),
) <8>

Последовательно включенные сопротивления $R_15$, $R_2$ и $R_6$ (см. рис. @8), заменяем эквивалентным сопротивлением $R_1256$ (см. рис. @9).

Получаем
#calc-seq("1256", ("15", "2", "6"), ([1,083], [0,75], [2,0]), [3,833])

#lab-figure(
  above: -2em,
  minus: 1em,
  circuit-better(scale-factor: 70%, {
    import zap: *

    // Определяем узлы (по координатам, чтобы повторить форму из PDF)
    node-better("top-left", (0, 7))
    node-better("bot-left", (0, 0))
    node-better("top-mid", (5, 7), visible: true)
    node-better("bot-mid", (5, 0), visible: true)
    node-better("top-right", (10, 7), visible: true)
    node-better("bot-right", (10, 0), visible: true)

    // Левая ветвь
    resistor-better("R1256", "top-left", "bot-left", label: (content: $R_1256$, anchor: "west"))

    // Средняя ветвь
    resistor-better(
      "R4",
      "top-mid",
      "bot-mid",
      label: (content: $R_4$, anchor: "east"),
      arrow-label: $I''_4$,
      arrow-side: "west",
      arrow-dir: "down",
    )

    // Горизонтальный резистор сверху справа
    resistor-better("R3", "top-mid", "top-right", label: (content: $R_3$, anchor: "top"))

    // Правая ветвь (источник)
    source-better(
      "E3",
      "bot-right",
      "top-right",
      arrow-dir: "up",
      label: (content: $E_3$, anchor: "east"),
      arrow-label: $I''_3$,
      arrow-side: "west",
    )

    // Соединительные провода
    wire("top-left", "top-mid")
    wire("bot-left", "bot-right") // Сплошной провод по всему низу
  }),
) <9>

Параллельно включенные сопротивления $R_1256$ и $R_4$ (см. рис. @9), заменяем эквивалентным сопротивлением $R_12456$ (см. рис. @10).

Получаем
#calc-par("12456", "1256", "4", [3,833], [4,7], [2,111])

// Рисунок 10
#lab-figure(
  above: -3em,
  minus: 1em,
  circuit-better(scale-factor: 70%, {
    import zap: *

    node-better("top-left", (5, 7))
    node-better("bot-left", (5, 0))
    node-better("top-right", (10, 7), visible: false)
    node-better("bot-right", (10, 0), visible: false)

    // Левая ветвь
    resistor-better("R12456", "top-left", "bot-left", label: (content: $R_12456$, anchor: "west"))

    // Горизонтальный резистор сверху
    resistor-better("R3", "top-left", "top-right", label: (content: $R_3$, anchor: "top"))

    // Правая ветвь с источником
    source-better(
      "E3",
      "bot-right",
      "top-right",
      arrow-dir: "up",
      label: (content: $E_3$, anchor: "east"),
      arrow-label: $I''_3$,
      arrow-side: "west",
    )

    // Нижний провод
    wire("bot-left", "bot-right")
  }),
) <10>

В полученной одноконтурной схеме (см. рис. @11) определяем её эквивалентное сопротивление:
#calc-seq("экв", ("12456", "3"), ([2,111], [2,0]), [4,111])

#lab-figure(
  above: -2em,
  minus: 1em,
  caption: [Одноконтурная схема],
  circuit-better(scale-factor: 70%, {
    import zap: *
    node("б", (5, 7))
    node("в", (10, 7))
    node("г", (5, 0))
    wire("г", (10, 0))
    wire("б", "в")
    resistor-better("Req", "б", "г", label: (content: $R_"экв"$, anchor: "west"))
    source-better(
      "E3",
      (10, 0),
      "в",
      arrow-dir: "up",
      label: (content: $E_3$, anchor: "east"),
      arrow-label: $I''_3$,
      arrow-side: "west",
    )
  }),
) <11>

Определяем частичный ток $I''_3$ по закону Ома в схеме, представленной на рисунке @11.

Получаем
#calc-div($I''_3$, $E_3$, $R_"экв"$, [30], [4,111], [7,297])

По "правилу плеч" определяем частичный ток $I''_4$ в схеме, представленной на рисунке @9.

Получаем
#calc-shoulder($I''_4$, $I''_3$, $R_1256$, $R_4 + R_1256$, [7,297], [3,833], [4,7 + 3,833], [3,278])

По первому закону Кирхгофа определяем частичные токи $I''_2$ и $I''_6$ в схеме, представленной на рисунке @8.

Получаем
$ I''_2 = I''_6 = I''_3 - I''_4 = 7.297 - 3.278 = 4.019 " мА". $

По "правилу плеч" определяем частичный ток $I''_1$ в схеме представленной на рисунке @7.

Получаем
#calc-shoulder($I''_1$, $I''_2$, $R_5$, $R_1 + R_5$, [4,019], [1,5], [3,9 + 1,5], [1,116])

По первому закону Кирхгофа определяем частичный ток $I''_5$ в схеме, представленной на рисунке @7.

Получаем
$ I''_5 = I''_2 - I''_1 = 4.019 - 1.116 = 2.903 " мА". $

Токи в исходной схеме (рис. @1) определяем как алгебраическую сумму частичных токов, создаваемых каждым из источников в отдельности (с учетом направления стрелок на схеме).

Получаем
$ I_1 & = I'_1 - I''_1 = 1.999 - 1.116 = 0.883 " мА"; $
$ I_2 & = I'_2 - I''_2 = 0.530 - 4.019 = -3.489 " мА"; $
$ I_3 & = -I'_3 + I''_3 = -0.372 + 7.297 = 6.925 " мА"; $
$ I_4 & = I'_4 + I''_4 = 0.158 + 3.278 = 3.436 " мА"; $
$ I_5 & = I'_5 + I''_5 = 1.469 + 2.903 = 4.372 " мА"; $
$ I_6 & = I'_6 - I''_6 = 0.530 - 4.019 = -3.489 " мА". $

#let fmt(it) = {
  let val = float(str(it).replace(",", "."))
  let rounded = calc.round(val, digits: 3)
  let str-val = str(rounded).replace(".", ",")
  let parts = str-val.split(",")
  let fractional = if parts.len() == 1 { "000" } else if parts.at(1).len() == 1 { parts.at(1) + "00" } else if (
    parts.at(1).len() == 2
  ) { parts.at(1) + "0" } else { parts.at(1) }
  // sym.wj добавляется, чтобы спрятать число от глобального regex (защищает 3 знака от урезания до 2)
  parts.at(0) + "," + sym.wj + fractional
}

#figure(
  caption: [Расчетные и экспериментальные данные],
  lab1-results-table(
    (
      (10, 0, fmt(1.999), fmt(0.530), fmt(0.372), fmt(0.158), fmt(1.469), fmt(0.530)),
      (0, 30, fmt(1.116), fmt(4.019), fmt(7.297), fmt(3.278), fmt(2.903), fmt(4.019)),
      (10, 30, fmt(0.883), fmt(-3.489), fmt(6.925), fmt(3.436), fmt(4.372), fmt(-3.489)),
    ),
    (
      (10, 0, 2.0, 0.54, 0.3, 0.16, 1.52, 0.55),
      (0, 30, 1, 4, 7.2, 3.27, 2.9, 4),
      (10, 30, 0.9, -3.47, 6.8, 3.33, 4.4, -3.46),
    ),
  ),
)

= Вывод
Методом наложения рассчитаны токи во всех ветвях цепи с источниками $E_1$ и $E_3$. Для этого цепь поочерёдно рассматривалась с каждым источником в отдельности: частичные токи найдены эквивалентными преобразованиями последовательно и параллельно соединённых сопротивлений, законом Ома и «правилом плеч», а истинные токи — как их алгебраическая сумма. Расчётные значения токов сопоставлены с экспериментальными и согласуются с ними, что подтверждает применимость метода наложения к линейным цепям. По результатам расчёта построена потенциальная диаграмма внешнего контура цепи.

#show: appendices
#appendix[Потенциальная диаграмма]

#figure(
  potential-diagram(
    x-label: $R", кОм"$,
    (
      (r: 0, phi: 0, label: [д], anchor: "south-east"),
      (r: 2.0, phi: -6.92, label: [г], anchor: "north", r-label: move(dx: -1.3em, $R_6$)),
      (r: 2.0, phi: 23.08, label: [в], anchor: "south", e-label: $E_3$),
      (r: 4.0, phi: 9.48, label: [б], anchor: "south", r-label: $R_3$, show-phi: false),
      (r: 4.75, phi: 6.88, label: [a], anchor: "south", r-label: $R_2$),
      (r: 8.65, phi: 10.39, label: [e], anchor: "south", r-label: $R_1$),
      (r: 8.65, phi: 0, anchor: "south-west", e-label: $E_1$, show-phi: false),
    ),
  ),
)
