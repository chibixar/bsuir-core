// Общие константы, состояние и вспомогательные функции шаблона.

// Параметры оформления по СТП 01-2024, п. 2.1.1 и приложение Л.
#let defaults = (
  // Язык документа: "ru" или "be" (словарь строк — в `i18n.typ`).
  lang: "ru",
  // Шрифт основного текста: Times New Roman 14 пт.
  font: "Times New Roman",
  math-font: ("STIX Two Math", "New Computer Modern Math"),
  mono-font: ("Courier New", "DejaVu Sans Mono"),
  text-size: 14pt,
  // Межстрочный интервал «1,0 (18 пунктов)» — расстояние между базовыми линиями.
  line-spacing: 16pt,
  // Абзацный отступ.
  indent: 1.25cm,
  // Поля: левое 30 мм, правое 15 мм, верхнее и нижнее 20 мм.
  margin: (left: 30mm, right: 15mm, top: 20mm, bottom: 20mm),
  // Номер страницы — 10 мм от нижнего края листа.
  page-number-offset: 10mm,
  // Нумерация рисунков, таблиц и формул: "section" — в пределах раздела (2.1),
  // "global" — сквозная (1, 2, 3). В приложениях всегда «А.1».
  numbering: "section",
  // Каждый раздел с новой страницы (п. 2.2.6).
  section-pagebreak: true,
  // Структурные элементы (содержание, введение, заключение, список
  // источников) и приложения с новой страницы.
  structural-pagebreak: true,
  // Размер шрифта в таблицах, листингах и сносках.
  table-text-size: 14pt,
  code-text-size: 12pt,
  footnote-text-size: 14pt,
  // Глубина содержания: разделы, подразделы и пункты с заголовками.
  outline-depth: 3,
  // Сдвиг каждого следующего уровня в содержании («на 2 знака»).
  outline-indent: 1em,
  // Выводить десятичные дроби в формулах с запятой: `$0.16$` → 0,16.
  decimal-comma: true,
  // Греческие буквы в формулах прямым шрифтом (п. 2.4.2).
  upright-greek: true,
)

#let config = state("bsuir-stp:config", defaults)
#let appendix-mode = state("bsuir-stp:appendix", false)

// Межстрочный пробел между строками одного абзаца. Высота строки задается
// равной кеглю (см. `text(top-edge, bottom-edge)`), поэтому шаг строк равен
// `line-spacing`.
#let leading-of(cfg) = cfg.line-spacing - cfg.text-size

// «Пробельная строка» между блоками: одна пустая строка текста.
#let blank-of(cfg) = cfg.line-spacing + leading-of(cfg)

// Обозначения приложений: заглавные буквы русского алфавита, кроме
// Ё, З, Й, О, Ч, Ъ, Ы, Ь (п. 2.7.2).
#let appendix-letters = "АБВГДЕЖИКЛМНПРСТУФХЦШЩЭЮЯ".clusters()

// Строчные буквы для перечислений (ГОСТ 2.105: кроме ё, з, й, о, ч, ъ, ы, ь).
#let enum-letters-list = "абвгдежиклмнпрстуфхцшщэюя".clusters()

#let appendix-letter(n) = {
  if n >= 1 and n <= appendix-letters.len() { appendix-letters.at(n - 1) } else { str(n) }
}

// Нумерация перечислений по умолчанию: «а)», «б)», «в)» (п. 2.3.8).
#let enum-letters(n) = {
  if n >= 1 and n <= enum-letters-list.len() {
    enum-letters-list.at(n - 1) + ")"
  } else {
    str(n) + ")"
  }
}

// Страницы, на которых стоит эта метка, не нумеруются, но учитываются
// в общей нумерации (титульный лист, реферат, задание — п. 2.2.8).
#let no-page-number() = [#metadata("no-page-number") <bsuir-stp-no-number>]

// Префикс номера рисунка, таблицы или формулы: «2.» (номер раздела),
// «А.» (приложение) или пусто при сквозной нумерации. Требует контекста;
// `loc` — место элемента (для ссылок на него из другого места).
#let element-prefix(loc: none) = {
  let at(s) = if loc == none { s.get() } else { s.at(loc) }
  let first = at(counter(heading)).at(0, default: 0)
  if at(appendix-mode) {
    appendix-letter(first) + "."
  } else if at(config).numbering == "section" and first > 0 {
    str(first) + "."
  } else {
    ""
  }
}

// Точка в номере формулы прячется в `box`, чтобы на нее не действовало
// правило замены десятичной точки на запятую.
#let _dot = box[.]

#let figure-numbering(n, loc: none) = element-prefix(loc: loc) + str(n)

#let equation-numbering(n, loc: none) = {
  let p = element-prefix(loc: loc)
  if p == "" { [(#n)] } else { [(#p.slice(0, -1)#_dot#n)] }
}

// Номер заголовка в приложении: «А», «А.1», «А.1.2».
#let appendix-heading-numbering(..nums) = {
  let n = nums.pos()
  (appendix-letter(n.first()), ..n.slice(1).map(str)).join(".")
}

// Грубое извлечение текста из содержимого — нужно для проверки
// знаков препинания в конце расшифровок.
#let plain-text(c) = {
  if c == none { return "" }
  if type(c) == str { return c }
  if type(c) != content { return "" }
  if c.has("text") { return c.text }
  if c.has("children") { return c.children.map(plain-text).sum(default: "") }
  if c.has("body") { return plain-text(c.body) }
  if c.func() == [ ].func() { return " " }
  ""
}

#let ends-with-punct(c) = {
  let t = plain-text(c).trim()
  t.len() > 0 and t.clusters().last() in (".", ",", ";", ":", "!", "?")
}
