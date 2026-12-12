// Standalone, dependency-free flowchart primitives. Coordinates are lengths.
// Default GOST 19.701-90 dimensions: a = 20 mm, b = 2a, terminal height and connector diameter = a / 2.
#let _block-width = 40mm
#let _block-height = 20mm
#let _terminal-height = 10mm
#let _connector-diameter = 10mm

#let _check-node-size(kind, width, height) = {
  if kind == "connector" {
    assert(
      width > 0mm and height == width,
      message: "GOST proportions: connector must be a circle (width == height > 0mm)",
    )
  } else if kind == "terminal" {
    assert(
      height >= 5mm and calc.abs((width - 4 * height) / 1mm) < 0.01,
      message: "GOST proportions: terminal must have width == 4 * height (2a x 0.5a)",
    )
  } else {
    assert(
      height >= 10mm and calc.abs((width - 2 * height) / 1mm) < 0.01,
      message: "GOST proportions: " + kind + " must have width == 2 * height (2a x a)",
    )
  }
}

#let _node(kind, x, y, body, width: _block-width, height: _block-height, zone: none) = {
  _check-node-size(kind, width, height)
  (
    kind: kind,
    x: x,
    y: y,
    width: width,
    height: height,
    body: body,
    zone: zone,
  )
}

#let terminal(x, y, body, width: _block-width, height: _terminal-height, zone: none) = {
  _node("terminal", x, y, body, width: width, height: height, zone: zone)
}
#let process(x, y, body, width: _block-width, height: _block-height, zone: none) = {
  _node("process", x, y, body, width: width, height: height, zone: zone)
}
#let predefined(x, y, body, width: _block-width, height: _block-height, zone: none) = {
  _node("predefined", x, y, body, width: width, height: height, zone: zone)
}
#let decision(x, y, body, width: _block-width, height: _block-height, zone: none) = {
  _node("decision", x, y, body, width: width, height: height, zone: zone)
}
#let input-output(x, y, body, width: _block-width, height: _block-height, zone: none) = {
  _node("io", x, y, body, width: width, height: height, zone: zone)
}
#let loop-start(x, y, body, width: _block-width, height: _block-height, zone: none) = {
  _node("loop-start", x, y, body, width: width, height: height, zone: zone)
}
#let loop-end(x, y, body, width: _block-width, height: _block-height, zone: none) = {
  _node("loop-end", x, y, body, width: width, height: height, zone: zone)
}
#let connector(x, y, body, diameter: _connector-diameter, zone: none) = {
  _node("connector", x, y, body, width: diameter, height: diameter, zone: zone)
}

// GOST 2.701 / СТП zone row letters (I and O are omitted).
#let _zone-rows = (
  "A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M",
  "N", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",
)

#let _row-index(row) = {
  if type(row) == int {
    assert(row >= 1, message: "grid row index must be >= 1")
    row
  } else if type(row) == str {
    let idx = _zone-rows.position(r => r == row)
    assert(idx != none, message: "unknown GOST zone row letter: " + row)
    idx + 1
  } else {
    panic("grid row must be an integer >= 1 or a GOST zone letter (A..Z without I, O)")
  }
}

// Coordinate helper for GOST zone-grid-aligned flowcharts.
// Pass the same (col-step, row-step) as drawing-sheet(grid: true, grid-step: ...).
#let grid-layout(col-step: 60mm, row-step: 30mm, unit: _block-height, origin: (0mm, 0mm)) = {
  assert(
    unit >= 10mm and col-step >= 2 * unit and row-step >= unit,
    message: "grid steps must be at least block dimensions (2*unit x unit)",
  )
  let (ox, oy) = origin
  let col-x(col) = ox + (col - 0.5) * col-step
  let row-y(row) = {
    if type(row) == float {
      oy + (row - 0.5) * row-step
    } else {
      oy + (_row-index(row) - 0.5) * row-step
    }
  }
  (
    col-step: col-step,
    row-step: row-step,
    unit: unit,
    block-width: 2 * unit,
    block-height: unit,
    terminal-height: unit / 2,
    connector-diameter: unit / 2,
    origin: origin,
    // Center coordinate (x, y) of cell (col, row).
    cell: (col, row) => {
      assert(type(col) == int and col >= 1, message: "grid column must be an integer >= 1")
      (col-x(col), row-y(row))
    },
    // Vertical coordinate on the grid: integer = column center, x.5 = corridor between columns.
    col-track: col => col-x(col),
    // Horizontal coordinate on the grid: integer/letter = row center, y.5 = corridor between rows.
    row-track: row => row-y(row),
    // Total canvas size (width, height) for cols x rows cells.
    size: (cols, rows) => (cols * col-step, rows * row-step),
    // GOST zone identifier for cell (col, row), e.g. "A01", "C04".
    zone-id: (col, row) => {
      assert(type(col) == int and col >= 1 and col <= 99, message: "grid column must be 1..99")
      let r = _row-index(row)
      assert(r <= _zone-rows.len(), message: "grid row exceeds GOST zone letters (max 24)")
      let letter = _zone-rows.at(r - 1)
      let num = if col < 10 { "0" + str(col) } else { str(col) }
      letter + num
    },
  )
}

// Return a center coordinate for a new block, measured edge to edge.
// Supply the actual width/height of the new block when it differs from defaults.
#let relative-to(node, side, gap: 10mm, width: _block-width, height: _block-height) = {
  assert(
    gap >= 0mm and width > 0mm and height > 0mm,
    message: "gap must be non-negative and dimensions positive",
  )
  if side == "bottom" {
    (node.x, node.y + node.height / 2 + gap + height / 2)
  } else if side == "top" {
    (node.x, node.y - node.height / 2 - gap - height / 2)
  } else if side == "right" {
    (node.x + node.width / 2 + gap + width / 2, node.y)
  } else if side == "left" {
    (node.x - node.width / 2 - gap - width / 2, node.y)
  } else {
    panic("relative-to side must be top, bottom, left or right")
  }
}

// Shared geometry for the slanted sides of the input/output symbol.
#let _io-inset(height) = height / 2

// A port is a point on the boundary, suitable for link() and route().
#let port(node, side) = {
  let (x, y, w, h) = (node.x, node.y, node.width, node.height)
  if side == "top" {
    (x, y - h / 2)
  } else if side == "bottom" {
    (x, y + h / 2)
  } else if side == "left" {
    (x - (if node.kind == "io" { (w / 2 - _io-inset(h) / 2) } else { w / 2 }), y)
  } else if side == "right" {
    (x + (if node.kind == "io" { (w / 2 - _io-inset(h) / 2) } else { w / 2 }), y)
  } else {
    panic("port side must be top, bottom, left or right")
  }
}

// Orthogonal path through explicit points; arrow is drawn at the final point.
#let route(..points, arrow: true) = {
  assert(points.pos().len() >= 2, message: "route needs at least two points")
  (kind: "route", points: points.pos(), arrow: arrow)
}
#let link(from, to, from-side: "bottom", to-side: "top", via: (), bend: none, arrow: true) = {
  let a = port(from, from-side)
  let b = port(to, to-side)
  assert(
    bend in (none, "horizontal", "vertical"),
    message: "bend must be none, horizontal or vertical",
  )
  assert(bend == none or via.len() == 0, message: "use bend or via, not both")
  let points = (a,)
  if bend != none and a.at(0) != b.at(0) and a.at(1) != b.at(1) {
    points.push(if bend == "horizontal" { (b.at(0), a.at(1)) } else { (a.at(0), b.at(1)) })
  }
  points += via
  points.push(b)
  route(..points, arrow: arrow)
}
#let label(x, y, body, width: 24mm) = {
  assert(width > 0mm, message: "label width must be positive")
  (kind: "label", x: x, y: y, body: body, width: width)
}
// x/y identify the center of the bracket and text area. The leader is manual.
#let comment(x, y, body, width: 48mm, height: 24mm, side: "left") = {
  assert(side in ("left", "right"), message: "comment side must be left or right")
  assert(
    width > 6mm and height > 0mm,
    message: "comment width must exceed 6mm and height must be positive",
  )
  (kind: "comment", x: x, y: y, body: body, width: width, height: height, side: side)
}
#let leader(..points) = (kind: "leader", points: points.pos())

// Returns two items; spread them into scheme with ..attached-comment(...).
#let attached-comment(node, body, side: "right", gap: 8mm, width: 48mm, height: 24mm) = {
  assert(side in ("left", "right"), message: "attached-comment side must be left or right")
  assert(
    gap > 0mm and width > 6mm and height > 0mm,
    message: "comment gap and dimensions must be positive",
  )
  let sign = if side == "right" { 1 } else { -1 }
  let edge = port(node, side)
  let bracket-x = edge.at(0) + sign * gap
  let x = bracket-x + sign * width / 2
  (
    leader(edge, (bracket-x, node.y)),
    comment(
      x, node.y, body,
      width: width,
      height: height,
      side: if side == "right" { "left" } else { "right" },
    ),
  )
}


#let _poly(points, stroke, fill: none) = {
  place(top + left, polygon(..points, stroke: stroke, fill: fill))
}
#let _line(a, b, stroke) = {
  place(top + left, line(start: a, end: b, stroke: stroke))
}
#let _path(points, stroke, arrow: false, arrow-size: 2mm) = {
  assert(points.len() >= 2, message: "a path needs at least two points")
  for i in range(points.len() - 1) {
    let (a, b) = (points.at(i), points.at(i + 1))
    assert(a != b, message: "path points must be distinct")
    assert(a.at(0) == b.at(0) or a.at(1) == b.at(1), message: "paths must be orthogonal")
    _line(a, b, stroke)
  }
  if arrow {
    let (a, b) = (points.at(points.len() - 2), points.last())
    let (x, y) = b
    let s = arrow-size
    let wings = if a.at(0) == x {
      let d = if y > a.at(1) { -s } else { s }
      ((x - s / 2, y + d), (x + s / 2, y + d))
    } else {
      let d = if x > a.at(0) { -s } else { s }
      ((x + d, y - s / 2), (x + d, y + s / 2))
    }
    _poly((b, ..wings), none, fill: black)
  }
}

#let _zone-badge(zx, zy, label, size, anchor: left) = {
  let badge = box(
    fill: white,
    inset: (x: 0.7mm, y: 0.2mm),
    text(size: size, label),
  )
  context {
    let m = measure(badge)
    let dx = if anchor == center { zx - m.width / 2 } else { zx }
    place(top + left, dx: dx, dy: zy - m.height / 2, badge)
  }
}

#let _draw-node(n, stroke, zone-size: 7.5pt) = {
  let (x, y, w, h) = (n.x, n.y, n.width, n.height)
  let (x0, y0) = (x - w / 2, y - h / 2)
  if n.kind == "terminal" {
    place(top + left, dx: x0, dy: y0, rect(width: w, height: h, radius: h / 2, stroke: stroke))
  } else if n.kind == "connector" {
    place(top + left, dx: x0, dy: y0, ellipse(width: w, height: h, stroke: stroke))
  } else if n.kind == "decision" {
    _poly(((x, y0), (x + w / 2, y), (x, y + h / 2), (x0, y)), stroke)
  } else if n.kind in ("loop-start", "loop-end") {
    let cut = h * 0.15
    let right = x + w / 2
    let bottom = y + h / 2
    let points = if n.kind == "loop-start" {
      (
        (x0 + cut, y0), (right - cut, y0), (right, y0 + cut),
        (right, bottom), (x0, bottom), (x0, y0 + cut),
      )
    } else {
      (
        (x0, y0), (right, y0), (right, bottom - cut),
        (right - cut, bottom), (x0 + cut, bottom), (x0, bottom - cut),
      )
    }
    _poly(points, stroke)
  } else if n.kind == "io" {
    _poly(
      (
        (x0 + _io-inset(h), y0), (x + w / 2, y0),
        (x + w / 2 - _io-inset(h), y + h / 2), (x0, y + h / 2),
      ),
      stroke,
    )
  } else {
    place(top + left, dx: x0, dy: y0, rect(width: w, height: h, stroke: stroke))
    if n.kind == "predefined" {
      _line((x0 + h * 0.15, y0), (x0 + h * 0.15, y0 + h), stroke)
      _line((x0 + w - h * 0.15, y0), (x0 + w - h * 0.15, y0 + h), stroke)
    }
  }
  let inset = if n.kind == "decision" {
    w / 4
  } else if n.kind == "predefined" {
    calc.min(w / 3, calc.max(w / 10, h * 0.15 + 1mm))
  } else if n.kind == "io" {
    calc.min(w / 3, h / 2)
  } else {
    w / 12
  }
  place(top + left, dx: x0 + inset, dy: y0, box(width: w - 2 * inset, height: h,
    align(center + horizon, n.body)))
  let zone = n.at("zone", default: none)
  if zone != none {
    if n.kind == "decision" {
      _zone-badge(x0 + w * 0.25, y0 + h * 0.25, zone, zone-size, anchor: center)
    } else if n.kind == "terminal" {
      _zone-badge(x0 + h / 2 + 0.5mm, y0, zone, zone-size, anchor: left)
    } else if n.kind == "predefined" {
      _zone-badge(x0 + h * 0.15 + 1.5mm, y0, zone, zone-size, anchor: left)
    } else if n.kind == "io" {
      _zone-badge(x0 + _io-inset(h) + 1.5mm, y0, zone, zone-size, anchor: left)
    } else if n.kind == "loop-start" {
      _zone-badge(x0 + h * 0.15 + 1.5mm, y0, zone, zone-size, anchor: left)
    } else if n.kind == "connector" {
      _zone-badge(x0 + w * 0.25, y0 - 0.6mm, zone, zone-size, anchor: center)
    } else {
      _zone-badge(x0 + 2mm, y0, zone, zone-size, anchor: left)
    }
  }
}

// Optional layout guides: bounding boxes and actual cardinal ports.
#let _debug-node(n) = {
  let guide = (paint: blue, thickness: 0.3pt, dash: "dashed")
  place(top + left, dx: n.x - n.width / 2, dy: n.y - n.height / 2,
    rect(width: n.width, height: n.height, stroke: guide))
  for side in ("top", "bottom", "left", "right") {
    let (x, y) = port(n, side)
    place(top + left, dx: x - 0.7mm, dy: y - 0.7mm,
      ellipse(width: 1.4mm, height: 1.4mm, fill: blue, stroke: none))
  }
}

// The canvas is deliberately fixed-size and does not paginate or route automatically.
#let scheme(
  width: 180mm,
  height: 240mm,
  font: "Arial",
  text-size: 9pt,
  zone-size: auto,
  stroke: 0.35pt,
  arrow-size: 2mm,
  debug: false,
  grid-step: none,
  ..items,
) = {
  assert(
    width > 0mm and height > 0mm and stroke > 0pt and arrow-size > 0mm,
    message: "canvas dimensions, stroke and arrow size must be positive",
  )
  assert(
    zone-size == auto or (type(zone-size) == length and zone-size > 0pt),
    message: "zone-size must be auto or a positive length",
  )
  block(width: width, height: height, breakable: false, {
    set text(font: font, size: text-size)
    set par(justify: false, first-line-indent: 0pt, leading: 0.3em)
    // Explicit layers make the result independent of the order of different kinds.
    let all = items.pos()
    let node-kinds = (
      "terminal", "process", "predefined", "decision", "io",
      "loop-start", "loop-end", "connector",
    )
    let kinds = node-kinds + ("route", "leader", "label", "comment")
    for item in all {
      assert(
        type(item) == dictionary and "kind" in item,
        message: "scheme items must be created by the module",
      )
      assert(item.kind in kinds, message: "unknown scheme item: " + str(item.kind))
      if item.kind in node-kinds {
        _check-node-size(item.kind, item.width, item.height)
      }
    }
    let ordered = (all.filter(it => it.kind in ("route", "leader"))
      + all.filter(it => it.kind in node-kinds)
      + all.filter(it => it.kind in ("label", "comment")))
    let effective-zone-size = if zone-size == auto { text-size * 0.85 } else { zone-size }
    for item in ordered {
      if item.kind in node-kinds {
        _draw-node(item, stroke, zone-size: effective-zone-size)
      } else if item.kind == "route" {
        _path(item.points, stroke, arrow: item.arrow, arrow-size: arrow-size)
      } else if item.kind == "leader" {
        _path(item.points, (paint: black, thickness: stroke, dash: "dashed"))
      } else if item.kind == "label" {
        place(
          top + left,
          dx: item.x - item.width / 2,
          dy: item.y,
          box(width: item.width, align(center, item.body)),
        )
      } else if item.kind == "comment" {
        let (x, y, w, h) = (item.x, item.y, item.width, item.height)
        let edge = if item.side == "left" { x - w / 2 } else { x + w / 2 }
        let tip = if item.side == "left" { edge + 2mm } else { edge - 2mm }
        _path(((tip, y - h / 2), (edge, y - h / 2), (edge, y + h / 2), (tip, y + h / 2)), stroke)
        let inner = if item.side == "right" {
          align(right + horizon, box(align(left, item.body)))
        } else {
          align(left + horizon, item.body)
        }
        place(top + left, dx: x - w / 2 + 3mm, dy: y - h / 2,
          box(width: w - 6mm, height: h, inner))
      } else { panic("unknown scheme item: " + item.kind) }
    }
    if debug {
      if grid-step != none {
        let (gx, gy) = if type(grid-step) == length { (grid-step, grid-step) } else { grid-step }
        let gstroke = (paint: rgb("#999999"), thickness: 0.25pt, dash: "dotted")
        let cols = int(calc.floor(width / gx))
        let rows = int(calc.floor(height / gy))
        for c in range(1, cols + 1) {
          let x = c * gx
          if x < width { _line((x, 0mm), (x, height), gstroke) }
        }
        for r in range(1, rows + 1) {
          let y = r * gy
          if y < height { _line((0mm, y), (width, y), gstroke) }
        }
      }
      place(top + left, rect(width: width, height: height,
        stroke: (paint: blue, thickness: 0.3pt, dash: "dashed")))
      for item in all.filter(it => it.kind in node-kinds) {
        _debug-node(item)
      }
    }
  })
}
