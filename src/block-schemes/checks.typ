#import "lib.typ": *
#set page(width: 200mm, height: 180mm, margin: 5mm)
#let start = terminal(50mm, 10mm, [Начало])
// Each kind has one fixed physical size.
#for make in (process, predefined, decision, input-output, loop-start, loop-end) {
  let item = make(0mm, 0mm, [x])
  assert.eq((item.width, item.height), (40mm, 20mm))
}
#assert.eq((start.width, start.height), (40mm, 10mm))
#let io = input-output(..relative-to(start, "bottom", gap: 8mm), [Ввод x])
#let branch = decision(..relative-to(io, "bottom", gap: 8mm), [x больше 0])
#let action = process(..relative-to(branch, "right", gap: 20mm), [Обработка x])
#let end = terminal(..relative-to(branch, "bottom", gap: 15mm, height: 10mm), [Конец])
#let con = connector(145mm, 120mm, [А])
#assert.eq(con.width, 10mm)
#assert.eq(con.height, 10mm)
#assert.eq(connector(0mm, 0mm, [А], diameter: 10mm).width, 10mm)
#let custom-io = input-output(0mm, 0mm, [x], width: 40mm, height: 20mm)
#assert.eq(port(custom-io, "left"), (-15mm, 0mm))
#assert.eq(port(custom-io, "right"), (15mm, 0mm))
#assert.eq(port(io, "left"), (35mm, 33mm))
#assert.eq(port(io, "right"), (65mm, 33mm))
#assert.eq(relative-to(start, "top", gap: 0mm, height: 10mm), (50mm, 0mm))
#assert.eq(relative-to(start, "left", gap: 0mm), (10mm, 10mm))
#assert.eq(relative-to(start, "right", gap: 0mm), (90mm, 10mm))
#let horizontal = link(start, action, bend: "horizontal")
#let vertical = link(start, action, bend: "vertical")
#assert.eq(horizontal.points.at(1), (action.x, port(start, "bottom").at(1)))
#assert.eq(vertical.points.at(1), (start.x, port(action, "top").at(1)))
#assert.eq(link(start, io, bend: "vertical").points.len(), 2)
#let note = attached-comment(io, [x], side: "left", gap: 6mm)
#assert.eq(note.first().points.first(), port(io, "left"))
#assert.eq(note.last().side, "right")
// GOST zone grid layout helper.
#let g = grid-layout(col-step: 60mm, row-step: 30mm)
#assert.eq((g.cell)(1, "A"), (30mm, 15mm))
#assert.eq((g.cell)(2, "B"), (90mm, 45mm))
#assert.eq((g.cell)(1, "J"), (30mm, 255mm)) // I is skipped per GOST
#assert.eq((g.col-track)(1.5), 60mm)
#assert.eq((g.row-track)(1.5), 30mm)
#assert.eq((g.size)(3, 4), (180mm, 120mm))
#assert.eq((g.zone-id)(1, "A"), "A01")
#assert.eq((g.zone-id)(4, 3), "C04")
#assert.eq((g.zone-id)(12, "J"), "J12")
#assert.eq(process(0mm, 0mm, [x], zone: "B02").zone, "B02")
#scheme(width: 185mm, height: 150mm,
  // Deliberately place blocks before lines to exercise automatic layers.
  start, io, branch, action, end, con,
  link(start, io), link(io, branch), link(branch, end),
  link(branch, action, from-side: "right", to-side: "left", bend: "horizontal"),
  route((145mm, 105mm), port(con, "top")),
  route((170mm, 125mm), (170mm, 105mm)),
  route((160mm, 140mm), (130mm, 140mm)),
  route((130mm, 130mm), (160mm, 130mm)),
  label(59mm, 76mm, [Нет]), label(82mm, 54mm, [Да]),
  ..attached-comment(io, [x — входное значение], side: "right", gap: 6mm),
  ..attached-comment(end, [Готово], side: "left", gap: 4mm, width: 20mm),
)
