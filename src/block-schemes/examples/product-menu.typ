// Adapted from the approved scheme1.svg: the product menu and its return loop.
#import "../lib.typ": *

#set page(width: 290mm, height: 360mm, margin: 10mm)

#let start = terminal(40mm, 10mm, [Начало])
#let variables = process(40mm, 38mm, [Вх.: state, #text("products_filename[]") \ Пр.: \*products])
#let ask = predefined(
  40mm, 76mm,
  [#text("ф. ask_action()") \ Запрос действия и запись в state],
)
#let choice = decision(40mm, 110mm, [state равно])

#let read-product = predefined(
  110mm, 140mm,
  [#text("ф. read_new_product()") \ Ввод товара с клавиатуры],
)
#let add-product = predefined(
  180mm, 140mm,
  [#text("ф. tree_add_element()") \ Добавление товара в дерево],
)
#let read-category = predefined(
  110mm, 170mm,
  [#text("ф. read_new_category()") \ Ввод новой категории],
)
#let add-category = predefined(
  180mm, 170mm,
  [#text("ф. add_category()") \ Запись в файл категорий],
)
#let import-products = predefined(
  110mm, 200mm,
  [#text("ф. import_products()") \ Загрузка товаров из файла],
)
#let print-products = predefined(
  110mm, 230mm,
  [#text("ф. tree_card_print()") \ Вывод списка товаров],
)
#let export-products = predefined(
  110mm, 260mm,
  [#text("ф. export_products()") \ Сохранение каталога в файл],
)

#let cleanup = predefined(40mm, 305mm, [#text("ф. tree_clear()") \ Освобождение памяти дерева])
#let finish = terminal(40mm, 330mm, [Конец])

#scheme(
  width: 270mm,
  height: 340mm,
  text-size: 8pt,

  start, variables, ask, choice,
  read-product, add-product, read-category, add-category,
  import-products, print-products, export-products, cleanup, finish,

  link(start, variables),
  link(variables, ask),
  link(ask, choice),
  link(choice, cleanup),
  link(cleanup, finish),

  // The menu branches leave the vertical spine and return to one shared bus.
  route((40mm, 140mm), port(read-product, "left")),
  link(read-product, add-product, from-side: "right", to-side: "left"),
  route(port(add-product, "right"), (245mm, 140mm), arrow: false),

  route((40mm, 170mm), port(read-category, "left")),
  link(read-category, add-category, from-side: "right", to-side: "left"),
  route(port(add-category, "right"), (245mm, 170mm), arrow: false),

  route((40mm, 200mm), port(import-products, "left")),
  route(port(import-products, "right"), (245mm, 200mm), arrow: false),
  route((40mm, 230mm), port(print-products, "left")),
  route(port(print-products, "right"), (245mm, 230mm), arrow: false),
  route((40mm, 260mm), port(export-products, "left")),
  route(port(export-products, "right"), (245mm, 260mm), arrow: false),
  route((245mm, 260mm), (245mm, 57mm), (40mm, 57mm), arrow: false),

  label(60mm, 133mm, ['a'], width: 12mm),
  label(60mm, 163mm, ['c'], width: 12mm),
  label(60mm, 193mm, ['i'], width: 12mm),
  label(60mm, 223mm, ['l'], width: 12mm),
  label(60mm, 253mm, ['e'], width: 12mm),
  label(49mm, 274mm, ['x'], width: 12mm),

  ..attached-comment(
    variables,
    [state — состояние меню \ #text("products_filename") — имя файла \ \*products — адрес корня дерева],
    gap: 6mm,
    width: 95mm,
  ),
  ..attached-comment(
    ask,
    ['a' — товар; 'c' — категория \ 'i' — импорт; 'l' — каталог \ 'e' — экспорт; 'x' — выход],
    gap: 6mm,
    width: 95mm,
  ),
)
