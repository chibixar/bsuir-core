#import "../lib.typ": drawing-sheet

// A4: the default square grid. The contents are intentionally short so that
// the frame, inscriptions, and grid remain easy to inspect.
#drawing-sheet(
  paper: "a4",
  grid: true,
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

// A3: separate horizontal and vertical spacing and thinner grid lines.
#drawing-sheet(
  paper: "a3",
  flipped: true,
  grid: true,
  grid-step: (20mm, 10mm),
  grid-stroke: 0.15mm,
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
