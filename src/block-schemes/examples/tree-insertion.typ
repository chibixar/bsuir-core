// Adapted from the approved scheme2.svg: search for a duplicate and insert a node.
#import "../lib.typ": *

#set page(width: 210mm, height: 265mm, margin: 10mm)

#let start = terminal(70mm, 10mm, [Начало])
#let variables = process(70mm, 36mm, [Вх.: current, x])
#let has-node = decision(70mm, 83mm, [\*current \ не равно NULL])
#let duplicate = decision(70mm, 123mm, [#text(size: 6.5pt)[x.id равно \ #box(text("(*current)->item.id"))]])
#let next = predefined(
  70mm, 163mm,
  [#text("ф. tree_get_next()") \ Переход к следующей вершине],
)
#let create = predefined(
  150mm, 163mm,
  [#text("ф. tree_create_node()") \ Выделение памяти под вершину],
)
#let finish = terminal(70mm, 230mm, [Конец])

#scheme(
  width: 190mm,
  height: 245mm,
  text-size: 8pt,

  start, variables, has-node, duplicate, next, create, finish,
  link(start, variables),
  link(variables, has-node),
  link(has-node, duplicate),
  link(duplicate, next),
  link(has-node, create, from-side: "right", bend: "horizontal"),

  // The traversal rejoins the line before the loop condition.
  route(
    port(next, "bottom"), (70mm, 195mm), (10mm, 195mm),
    (10mm, 63mm), (70mm, 63mm),
    arrow: false,
  ),
  // A duplicate or a new node reaches the same end.
  route(port(duplicate, "right"), (105mm, 123mm), (105mm, 213mm), arrow: false),
  route(port(create, "bottom"), (150mm, 213mm), (70mm, 213mm), arrow: false),
  route((70mm, 213mm), port(finish, "top")),

  label(78mm, 100mm, [Да], width: 10mm),
  label(115mm, 76mm, [Нет], width: 12mm),
  label(78mm, 140mm, [Нет], width: 12mm),
  label(101mm, 115mm, [Да], width: 10mm),
  ..attached-comment(
    variables,
    [current — адрес указателя на узел, TreeNode\*\* \ x — данные нового товара, Product],
    gap: 6mm,
    width: 85mm,
  ),
)
