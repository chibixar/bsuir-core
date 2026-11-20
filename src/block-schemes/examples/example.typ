#import "../lib.typ": *
#set page(width: 210mm, height: 230mm, margin: 10mm)
#let start = terminal(55mm, 10mm, [Начало])
#let vars = process(..relative-to(start, "bottom", gap: 6mm), [Вх.: current, x])
#let test = decision(..relative-to(vars, "bottom", gap: 7mm), [current \ не равно NULL])
#let next = predefined(..relative-to(test, "bottom", gap: 12mm), [ф. tree_get_next() \ Переход к следующей вершине])
#let create = predefined(130mm, 101mm, [ф. tree_create_node() \ Создание новой вершины])
#let finish = terminal(55mm, 145mm, [Конец])
#scheme(width: 190mm, height: 160mm,
  link(start, vars), link(vars, test), link(test, next),
  link(test, create, from-side: "right", bend: "horizontal"),
  route(port(next, "bottom"), (55mm, 120mm), (15mm, 120mm), (15mm, 44mm), (55mm, 44mm), arrow: false),
  link(create, finish, via: ((130mm, 130mm), (55mm, 130mm))),
  start, vars, test, next, create, finish,
  label(62mm, 69mm, [Да], width: 10mm),
  label(91mm, 51mm, [Нет], width: 12mm),
  ..attached-comment(vars, [current — адрес узла \ x — новый товар], gap: 6mm, width: 54mm),
)
