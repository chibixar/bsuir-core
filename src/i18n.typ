// Языковые строки библиотеки. Язык выбирается параметром `lang` функции
// `stp` («ru» по умолчанию или «be») и хранится в состоянии `config`;
// `title-page` и `drawing-sheet` принимают собственный `lang`.
//
// Тексты сообщений об ошибках (assert) остаются русскими.

#import "common.typ": config

#let languages = ("ru", "be")

#let strings = (
  ru: (
    // Структурные элементы и подписи.
    contents: "Содержание",
    references: "Список использованных источников",
    figure: "Рисунок",
    table: "Таблица",
    listing: "Листинг",
    table-continued: "Продолжение таблицы",
    note: "Примечание",
    notes: "Примечания",
    where: "где",
    // Приложения.
    appendix-upper: "ПРИЛОЖЕНИЕ",
    appendix: "Приложение",
    kind-mandatory: "обязательное",
    kind-recommended: "рекомендуемое",
    kind-reference: "справочное",
    kind-informational: "информационное",
    // Реферат.
    abstract: "Реферат",
    abstract-work: "дипломный проект",
    abstract-city: "Минск",
    abstract-publisher: "БГУИР",
    abstract-posters: "чертежей (плакатов)",
    abstract-sheets-a4: "л. формата А4",
    abstract-explanatory: "п.\u{a0}з.",
    abstract-pages: "с.",
    abstract-figures: "рис.",
    abstract-tables: "табл.",
    abstract-sources: "источн.",
    abstract-appendices: "прил.",
    explanatory-note: "Пояснительная записка",
    // Титульный лист.
    ministry: "Министерство образования Республики Беларусь",
    institution: (
      "Учреждение образования",
      "БЕЛОРУССКИЙ ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ\nИНФОРМАТИКИ И РАДИОЭЛЕКТРОНИКИ",
    ),
    org: "БГУИР",
    city: "Минск",
    faculty: "Факультет",
    department: "Кафедра",
    group-short: "гр.",
    by-discipline: "по дисциплине",
    on-topic: "на тему",
    variant: "Вариант",
    year-short: "г.",
    performer: "Выполнил:",
    performers: "Выполнили:",
    student: "студент",
    students: "студенты",
    checker: "Проверил:",
    student-role: "Студент",
    supervisor-role: "Руководитель",
    consultants-role: "Консультанты:",
    normcontrol-role: "Нормоконтролер",
    reviewer-role: "Рецензент",
    admit-title: "К защите допустить:",
    admit-position: "Заведующий кафедрой",
    // Штамп чертежа.
    stamp-lit: "Лит.",
    stamp-mass: "Масса",
    stamp-scale: "Масштаб",
    stamp-sheet: "Лист",
    stamp-sheets: "Листов",
    stamp-change: "Изм.",
    stamp-sheet-col: "Лист",
    stamp-doc-no: "№ докум.",
    stamp-signature: "Подпись",
    stamp-date: "Дата",
    stamp-author: "Разраб.",
    stamp-reviewer: "Пров.",
    // Ведомость документов.
    vedomost-title: "Ведомость документов",
    vedomost-code: "Обозначение",
    vedomost-name: "Наименование",
    vedomost-note: "Примечание",
    vedomost-graphic: "Графические документы",
    vedomost-text: "Текстовые документы",
  ),
  be: (
    contents: "Змест",
    references: "Спіс выкарыстаных крыніц",
    figure: "Малюнак",
    table: "Табліца",
    listing: "Лістынг",
    table-continued: "Працяг табліцы",
    note: "Заўвага",
    notes: "Заўвагі",
    where: "дзе",
    appendix-upper: "ДАДАТАК",
    appendix: "Дадатак",
    kind-mandatory: "абавязковае",
    kind-recommended: "рэкамендуемае",
    kind-reference: "даведачнае",
    kind-informational: "інфармацыйнае",
    abstract: "Рэферат",
    abstract-work: "дыпломны праект",
    abstract-city: "Мінск",
    abstract-publisher: "БДУІР",
    abstract-posters: "чарцяжоў (плакатаў)",
    abstract-sheets-a4: "л. фармату А4",
    abstract-explanatory: "тлум.\u{a0}зап.",
    abstract-pages: "с.",
    abstract-figures: "мал.",
    abstract-tables: "табл.",
    abstract-sources: "крыніц",
    abstract-appendices: "дад.",
    explanatory-note: "Тлумачальная запіска",
    ministry: "Міністэрства адукацыі Рэспублікі Беларусь",
    institution: (
      "Установа адукацыі",
      "БЕЛАРУСКІ ДЗЯРЖАЎНЫ ЎНІВЕРСІТЭТ\nІНФАРМАТЫКІ І РАДЫЁЭЛЕКТРОНІКІ",
    ),
    org: "БДУІР",
    city: "Мінск",
    faculty: "Факультэт",
    department: "Кафедра",
    group-short: "гр.",
    by-discipline: "па дысцыпліне",
    on-topic: "на тэму",
    variant: "Варыянт",
    year-short: "г.",
    performer: "Выканаў:",
    performers: "Выканалі:",
    student: "студэнт",
    students: "студэнты",
    checker: "Праверыў:",
    student-role: "Студэнт",
    supervisor-role: "Кіраўнік",
    consultants-role: "Кансультанты:",
    normcontrol-role: "Нармакантралёр",
    reviewer-role: "Рэцэнзент",
    admit-title: "Да абароны дапусціць:",
    admit-position: "Загадчык кафедры",
    stamp-lit: "Літ.",
    stamp-mass: "Маса",
    stamp-scale: "Маштаб",
    stamp-sheet: "Аркуш",
    stamp-sheets: "Аркушаў",
    stamp-change: "Зм.",
    stamp-sheet-col: "Аркуш",
    stamp-doc-no: "№ дакум.",
    stamp-signature: "Подпіс",
    stamp-date: "Дата",
    stamp-author: "Распрац.",
    stamp-reviewer: "Правер.",
    vedomost-title: "Ведамасць дакументаў",
    vedomost-code: "Абазначэнне",
    vedomost-name: "Найменне",
    vedomost-note: "Заўвага",
    vedomost-graphic: "Графічныя дакументы",
    vedomost-text: "Тэкставыя дакументы",
  ),
)

// Строка для явно заданного языка (вне `context`).
#let tr-in(lang, key) = {
  assert(lang in strings, message: "Язык «" + str(lang) + "» не поддерживается. Доступны: " + languages.join(", "))
  strings.at(lang).at(key)
}

// Строка для текущего языка документа; нужен `context`.
// `lang: auto` — взять язык из `stp`.
#let tr(key, lang: auto) = {
  let l = if lang == auto { config.get().lang } else { lang }
  tr-in(l, key)
}

// Строка из словаря любого языка: для распознавания заголовков.
#let all-variants(key) = languages.map(l => strings.at(l).at(key)).dedup()

// Нормализация вида приложения: принимает слова обоих языков и возвращает
// ключ вида (`kind-mandatory`, ...) либо `none`.
#let kind-keys = ("kind-mandatory", "kind-recommended", "kind-reference", "kind-informational")

#let kind-key(word) = {
  for k in kind-keys {
    if word in all-variants(k) { return k }
  }
  none
}

// Заголовки структурных элементов без номера (п. 2.1.1) на каждом языке.
// Записанные так заголовки первого уровня распознаются независимо от
// выбранного `lang`.
#let structural-titles = (
  ru: (
    "Реферат",
    "Содержание",
    "Введение",
    "Предисловие",
    "Заключение",
    "Список использованных источников",
    "Список использованной литературы",
    "Перечень условных обозначений",
    "Перечень условных обозначений, символов и терминов",
    "Перечень сокращений",
    "Перечень сокращений и обозначений",
    "Список сокращений",
    "Определения",
    "Термины и определения",
    "Обозначения и сокращения",
    "Ведомость документов",
  ),
  be: (
    "Рэферат",
    "Змест",
    "Уводзіны",
    "Прадмова",
    "Заключэнне",
    "Спіс выкарыстаных крыніц",
    "Спіс выкарыстанай літаратуры",
    "Пералік умоўных абазначэнняў",
    "Пералік умоўных абазначэнняў, сімвалаў і тэрмінаў",
    "Пералік скарачэнняў",
    "Пералік скарачэнняў і абазначэнняў",
    "Спіс скарачэнняў",
    "Азначэнні",
    "Тэрміны і азначэнні",
    "Абазначэнні і скарачэнні",
    "Ведамасць дакументаў",
  ),
)
