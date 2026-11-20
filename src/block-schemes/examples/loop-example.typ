#import "../lib.typ": *
#set page(width: 120mm, height: 225mm, margin: 10mm)
#let start = terminal(50mm, 10mm, [Начало])
#let vars = process(..relative-to(start, "bottom", gap: 7mm), [Вых.: sum \ sum = 0])
#let begin = loop-start(..relative-to(vars, "bottom", gap: 7mm), [Цикл i \ i = 1…15])
#let body = process(..relative-to(begin, "bottom", gap: 7mm), [Вычисление \ sum = sum + i])
#let finish-loop = loop-end(..relative-to(body, "bottom", gap: 7mm), [Конец цикла i])
#let output = input-output(..relative-to(finish-loop, "bottom", gap: 7mm), [Вывод sum])
#let finish = terminal(..relative-to(output, "bottom", gap: 7mm, height: 10mm), [Конец])
#scheme(width: 100mm, height: 205mm,
  start, vars, begin, body, finish-loop, output, finish,
  link(start, vars), link(vars, begin), link(begin, body),
  link(body, finish-loop), link(finish-loop, output), link(output, finish),
)
