// Титульный лист (п. 1.2.6, приложение В) и его варианты для других видов
// работ: курсовых проектов, отчетов по лабораторным работам и т. д.

#import "common.typ": blank-of, config, leading-of, no-page-number
#import "i18n.typ": languages, strings, tr-in

#let default-ministry = "Министерство образования Республики Беларусь"
#let default-institution = (
  "Учреждение образования",
  "БЕЛОРУССКИЙ ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ\nИНФОРМАТИКИ И РАДИОЭЛЕКТРОНИКИ",
)

// Обозначение документа (п. 1.2.6):
//   doc-code("ДП", "6-05-0612-01", 8) → «БГУИР ДП 6-05-0612-01 008 ПЗ»
//   doc-code("ДП", "1-53 01 07", 64, specialization: "01") → «БГУИР ДП 1-53 01 07 01 064 ПЗ»
#let doc-code(kind, specialty, number, specialization: none, suffix: "ПЗ", org: "БГУИР") = {
  let n = if type(number) == int {
    let s = str(number)
    "0" * calc.max(0, 3 - s.len()) + s
  } else { number }
  (org, kind, specialty, specialization, n, suffix).filter(x => x != none and x != "").join(" ")
}

// Виды работ. Любое поле можно переопределить параметрами `title-page`.
//   doc      — вид документа (прописными буквами);
//   work     — строка под видом документа; функция получает номер работы;
//   topic    — "caps" (ПРОПИСНЫМИ полужирным) или "quoted" («в кавычках»);
//   signatures — "table" (роль слева, фамилия справа, как в приложении В)
//                или "block" («Выполнил: ... Проверил: ...» справа);
//   admission  — блок «К защите допустить» (none — не нужен).
#let presets = (
  diploma-project: (
    doc: "Пояснительная записка",
    work: "дипломного проекта",
    topic: "caps",
    signatures: "table",
    admission: (title: "К защите допустить:", position: "Заведующий кафедрой", name: none),
  ),
  diploma-work: (
    doc: "Пояснительная записка",
    work: "дипломной работы",
    topic: "caps",
    signatures: "table",
    admission: (title: "К защите допустить:", position: "Заведующий кафедрой", name: none),
  ),
  course-project: (
    doc: "Пояснительная записка",
    work: "к курсовому проекту",
    topic: "caps",
    signatures: "table",
    admission: none,
  ),
  course-work: (
    doc: "Пояснительная записка",
    work: "к курсовой работе",
    topic: "caps",
    signatures: "table",
    admission: none,
  ),
  lab: (
    doc: "Отчет",
    work: n => if n == none [по лабораторной работе] else [по лабораторной работе №~#n],
    topic: "quoted",
    signatures: "block",
    admission: none,
  ),
  practical: (
    doc: "Отчет",
    work: n => if n == none [по практической работе] else [по практической работе №~#n],
    topic: "quoted",
    signatures: "block",
    admission: none,
  ),
  individual: (
    doc: "Индивидуальная практическая работа",
    work: none,
    number-in-doc: true,
    topic: "quoted",
    signatures: "block",
    admission: none,
  ),
  typical-calc: (
    doc: "Типовой расчет",
    work: none,
    number-in-doc: true,
    topic: "quoted",
    signatures: "block",
    admission: none,
  ),
  rgr: (
    doc: "Расчетно-графическая работа",
    work: none,
    number-in-doc: true,
    topic: "quoted",
    signatures: "block",
    admission: none,
  ),
  control: (
    doc: "Контрольная работа",
    work: none,
    number-in-doc: true,
    topic: "quoted",
    signatures: "block",
    admission: none,
  ),
  essay: (
    doc: "Реферат",
    work: none,
    topic: "quoted",
    signatures: "block",
    admission: none,
  ),
  practice: (
    doc: "Отчет",
    work: "по производственной практике",
    topic: "quoted",
    signatures: "table",
    admission: none,
  ),
  research: (
    doc: "Отчет",
    work: "о научно-исследовательской работе",
    topic: "caps",
    signatures: "table",
    admission: none,
  ),
  custom: (
    doc: none,
    work: none,
    topic: "caps",
    signatures: "table",
    admission: none,
  ),
)

// Тексты видов работ на белорусском языке: поля `doc`, `work` и надписи блока
// «К защите допустить». Остальные поля взяты из `presets`.
#let _be-admission = (title: "Да абароны дапусціць:", position: "Загадчык кафедры", name: none)

#let presets-be = (
  diploma-project: (doc: "Тлумачальная запіска", work: "дыпломнага праекта", admission: _be-admission),
  diploma-work: (doc: "Тлумачальная запіска", work: "дыпломнай работы", admission: _be-admission),
  course-project: (doc: "Тлумачальная запіска", work: "да курсавога праекта"),
  course-work: (doc: "Тлумачальная запіска", work: "да курсавой работы"),
  lab: (
    doc: "Справаздача",
    work: n => if n == none [па лабараторнай рабоце] else [па лабараторнай рабоце №~#n],
  ),
  practical: (
    doc: "Справаздача",
    work: n => if n == none [па практычнай рабоце] else [па практычнай рабоце №~#n],
  ),
  individual: (doc: "Індывідуальная практычная работа"),
  typical-calc: (doc: "Тыпавы разлік"),
  rgr: (doc: "Разлікова-графічная работа"),
  control: (doc: "Кантрольная работа"),
  essay: (doc: "Рэферат"),
  practice: (doc: "Справаздача", work: "па вытворчай практыцы"),
  research: (doc: "Справаздача", work: "аб навукова-даследчай рабоце"),
)

// Пресет вида работы для языка: тексты из `presets-be`, остальное из `presets`.
#let _preset(kind, lang) = {
  let base = presets.at(kind)
  if lang == "be" { base + presets-be.at(kind, default: (:)) } else { base }
}

// Человек задается строкой «И. И. Иванов» или словарем
// (name: "И. И. Иванов", group: "350501", position: "доцент кафедры ЭВМ").
#let _person(p) = if type(p) == dictionary { p } else if p == none { none } else { (name: p) }

#let _people(p) = {
  if p == none { () } else if type(p) == array { p.map(_person) } else { (_person(p),) }
}

#let _signature-line(width) = box(width: width, stroke: (bottom: 0.5pt), height: 0.9em)

#let _admission-block(adm, cfg, year-short: "г.") = {
  set par(first-line-indent: 0pt, justify: false)
  align(right, block(width: 46%, align(left, {
    if adm.at("title", default: none) != none { emph(adm.title) }
    if adm.at("position", default: none) != none {
      linebreak()
      adm.position
    }
    v(blank-of(cfg) - leading-of(cfg), weak: true)
    [#_signature-line(3.2cm) #adm.at("name", default: none)]
    if adm.at("date", default: false) {
      linebreak()
      v(0.3em)
      [«#box(width: 1cm, stroke: (bottom: 0.5pt))» #box(width: 3cm, stroke: (bottom: 0.5pt)) #adm.at("year", default: "") #year-short]
    }
  })))
}

// Подписи в виде таблицы: роль слева, инициалы и фамилия справа.
#let _signature-table(rows, sign-lines, cfg) = {
  set par(first-line-indent: 0pt, justify: false)
  let cells = ()
  for row in rows {
    let (role, name) = (row.at(0), row.at(1))
    let indented = row.at(2, default: false)
    let r = if indented { pad(left: cfg.indent, emph(role)) } else { role }
    cells.push(r)
    if sign-lines { cells.push(if name == none { [] } else { _signature-line(100%) }) }
    cells.push(if name == none { [] } else { name })
  }
  grid(
    columns: if sign-lines { (1fr, 3.5cm, 5cm) } else { (1fr, 5cm) },
    column-gutter: 0.5em,
    row-gutter: blank-of(cfg) - leading-of(cfg),
    align: (x, y) => if sign-lines and x == 1 { left + bottom } else { left + top },
    ..cells,
  )
}

// Подписи блоком справа: «Выполнил: студент гр. ... / Проверил: ...».
#let _signature-block(students, supervisors, labels, cfg) = {
  set par(first-line-indent: 0pt, justify: false)
  let lines = ()
  if students.len() > 0 {
    let many = students.len() > 1
    lines.push(if many { labels.performers } else { labels.performer })
    let groups = students.map(s => s.at("group", default: none)).dedup()
    if groups.len() == 1 {
      let g = groups.first()
      let who = if many { labels.students } else { labels.student }
      if g != none { lines.push[#who #labels.group~#g] }
      for s in students { lines.push(s.name) }
    } else {
      for s in students {
        let g = s.at("group", default: none)
        lines.push(if g == none { s.name } else [#s.name, #labels.group~#g])
      }
    }
  }
  let body = lines.join(linebreak())
  let checks = supervisors.map(s => {
    let l = (s.at("label", default: labels.checker),)
    if s.at("position", default: none) != none { l.push(s.position) }
    l.push(s.name)
    l.join(linebreak())
  })
  align(right, block(width: 46%, align(left, {
    body
    for c in checks {
      v(blank-of(cfg) - leading-of(cfg) + cfg.line-spacing, weak: true)
      c
    }
  })))
}

#let _title-body(
  kind: none, ministry: auto, institution: auto, faculty: none, department: none,
  discipline: none, header-rows: (), number: none, topic: none, variant: none,
  code: none, subtitle: none, doc: auto, work: auto, topic-style: auto,
  signature-style: auto, admission: auto, student: none, supervisor: none,
  consultants: (), normcontrol: none, reviewer: none, signatures: auto,
  sign-lines: false, labels: (:), city: none, year: auto, lang: auto,
) = {
  let cfg = config.get()
  let lang = if lang == auto { cfg.lang } else { lang }
  assert(lang in languages, message: "lang: " + languages.map(l => "\"" + l + "\"").join(" или "))
  let t(key) = tr-in(lang, key)
  let ministry = if ministry == auto { t("ministry") } else { ministry }
  let institution = if institution == auto { t("institution") } else { institution }
  let city = if city == auto { t("city") } else { city }
  assert(kind in presets, message: "Неизвестный вид работы «" + kind + "». Доступны: " + presets.keys().join(", "))
  let preset = _preset(kind, lang)
  let blank = blank-of(cfg)
  let gap = blank - leading-of(cfg)

  let doc = if doc == auto { preset.doc } else { doc }
  let work = if work == auto { preset.work } else { work }
  if type(work) == function { work = work(number) }
  let topic-style = if topic-style == auto { preset.topic } else { topic-style }
  let signature-style = if signature-style == auto { preset.signatures } else { signature-style }
  let admission = if admission == auto {
    preset.admission
  } else if type(admission) == dictionary and preset.admission != none {
    preset.admission + admission
  } else { admission }
  let year = if year == auto { datetime.today().year() } else { year }
  let labels = (
    performer: t("performer"),
    performers: t("performers"),
    student: t("student"),
    students: t("students"),
    checker: t("checker"),
    student-role: t("student-role"),
    supervisor-role: t("supervisor-role"),
    consultants-role: t("consultants-role"),
    normcontrol-role: t("normcontrol-role"),
    reviewer-role: t("reviewer-role"),
    group: t("group-short"),
  ) + labels

  let students = _people(student)
  let supervisors = _people(supervisor)

  set par(first-line-indent: 0pt, justify: false)
  set text(hyphenate: false)

  // Шапка
  align(center, {
    if ministry != none { ministry }
    if institution != none {
      v(gap + cfg.line-spacing, weak: true)
      let inst = if type(institution) == array { institution } else { (institution,) }
      inst.map(l => if type(l) == str { l.split("\n").join(linebreak()) } else { l }).join(linebreak())
    }
  })

  // «Факультет компьютерных систем и сетей», но «Инженерно-экономический
  // факультет» — если название уже содержит слово, подпись не добавляется.
  let labeled(label, value) = {
    if type(value) == str and lower(value).contains(lower(label)) {
      (grid.cell(colspan: 2, value),)
    } else { ([#label], value) }
  }
  let rows = ()
  if faculty != none { rows.push(labeled(t("faculty"), faculty)) }
  if department != none { rows.push(labeled(t("department"), department)) }
  for r in header-rows { rows.push(r) }
  if rows.len() > 0 {
    v(gap + cfg.line-spacing, weak: true)
    grid(columns: (auto, 1fr), column-gutter: 1em, row-gutter: gap, ..rows.flatten())
  }

  if admission != none {
    v(gap + cfg.line-spacing, weak: true)
    _admission-block((year: year) + admission, cfg, year-short: t("year-short"))
  }

  v(1fr)

  // Название работы
  align(center, {
    if doc != none { upper(doc) }
    if preset.at("number-in-doc", default: false) and number != none [ №~#number]
    if work != none and work != [] {
      linebreak()
      work
    }
    if discipline != none {
      linebreak()
      [#t("by-discipline") «#discipline»]
    }
    if topic != none {
      linebreak()
      [#t("on-topic")]
      if topic-style == "caps" {
        v(gap, weak: true)
        strong(upper(topic))
      } else {
        linebreak()
        [«#topic»]
      }
    }
    if subtitle != none {
      linebreak()
      subtitle
    }
    if variant != none {
      v(gap, weak: true)
      [#t("variant") #variant]
    }
    if code != none {
      v(gap, weak: true)
      code
    }
  })

  v(1fr)

  // Подписи
  if signature-style == "table" {
    let rows = if signatures != auto {
      signatures
    } else {
      let r = ()
      for s in students {
        let g = s.at("group", default: none)
        r.push((if g == none { labels.student-role } else [#labels.student-role #labels.group~#g], s.name))
      }
      for s in supervisors { r.push((s.at("label", default: labels.supervisor-role), s.name)) }
      if consultants.len() > 0 {
        r.push((labels.consultants-role, none))
        for (what, who) in consultants { r.push((what, who, true)) }
      }
      if normcontrol != none { r.push((labels.normcontrol-role, normcontrol)) }
      if reviewer != none { r.push((labels.reviewer-role, reviewer)) }
      r
    }
    _signature-table(rows, sign-lines, cfg)
  } else {
    _signature-block(students, supervisors, labels, cfg)
  }

  v(1fr)
  align(center)[#city #year]
}

/// Титульный лист.
///
///   #title-page(
///     kind: "course-project",
///     faculty: "компьютерных систем и сетей",
///     department: "программного обеспечения информационных технологий",
///     discipline: "Основы алгоритмизации и программирования",
///     topic: [Программное средство учета книг],
///     code: doc-code("КП", "6-05-0612-01", 15),
///     student: (name: "И. И. Иванов", group: "351001"),
///     supervisor: "П. П. Петров",
///   )
#let title-page(
  kind: "course-project",
  ministry: auto,
  institution: auto,
  faculty: none,
  department: none,
  // Дисциплина: выводится строкой «по дисциплине «...»» в названии работы.
  discipline: none,
  // Дополнительные строки шапки слева, например ("Специальность", "6-05-0612-01 ...").
  header-rows: (),
  number: none,
  topic: none,
  variant: none,
  code: none,
  // Место прохождения практики и т. п. — строка под названием.
  subtitle: none,
  doc: auto,
  work: auto,
  topic-style: auto,
  signature-style: auto,
  // Словарь (title:, position:, name:, date:) или none.
  admission: auto,
  student: none,
  supervisor: none,
  // Консультанты: массив пар ("по экономическому разделу", "К. Г. Маркс").
  consultants: (),
  normcontrol: none,
  reviewer: none,
  // Полная замена списка подписей: массив пар (роль, фамилия).
  signatures: auto,
  sign-lines: false,
  labels: (:),
  city: auto,
  year: auto,
  // Язык титульного листа: auto — брать из `stp(lang: ...)`; «ru» или «be».
  lang: auto,
) = {
  no-page-number()
  context block(width: 100%, height: 100%, breakable: false, _title-body(
    kind: kind, ministry: ministry, institution: institution, faculty: faculty,
    department: department, discipline: discipline, header-rows: header-rows,
    number: number, topic: topic, variant: variant, code: code, subtitle: subtitle,
    doc: doc, work: work, topic-style: topic-style, signature-style: signature-style,
    admission: admission, student: student, supervisor: supervisor,
    consultants: consultants, normcontrol: normcontrol, reviewer: reviewer,
    signatures: signatures, sign-lines: sign-lines, labels: labels, city: city, year: year, lang: lang,
  ))
  pagebreak(weak: true)
}
