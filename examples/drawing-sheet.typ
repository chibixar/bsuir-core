#import "../lib.typ": drawing-sheet

// A4: zone markings sized for the drawing symbols. The contents are intentionally short so that
// the frame, inscriptions, and grid remain easy to inspect.
#drawing-sheet(
  paper: "a4",
  grid: true,
  grid-step: (40mm, 45mm),
  title: [Схема алгоритма],
  doc-code: [ГУИР.000 ПД1],
  author: [Иванов],
  reviewer: [Петров],
  group: [гр. 000000],
  sheet: 1,
  sheets: 2,
)[
  Пример первого листа.
]

#pagebreak()

// A3: independently sized zones and an optional GOST font.
#drawing-sheet(
  paper: "a3",
  flipped: true,
  grid: true,
  grid-step: (40mm, 30mm),
  font: "GOST type A",
  title: [Схема алгоритма],
  doc-code: [ГУИР.000 ПД1],
  author: [Иванов],
  reviewer: [Петров],
  group: [гр. 000000],
  sheet: 2,
  sheets: 2,
)[
  Пример второго листа.
]
