// Титульные листы для разных видов работ.
// Сборка: typst compile --root . examples/title-pages.typ
#import "../lib.typ": *
#show: stp

#let common = (
  faculty: "компьютерных систем и сетей",
  department: "программного обеспечения информационных технологий",
)

// Курсовой проект
#title-page(
  kind: "course-project",
  ..common,
  discipline: "Основы алгоритмизации и программирования",
  topic: [Программное средство учета книжного фонда библиотеки],
  code: doc-code("КП", "6-05-0612-01", 15),
  student: (name: "И. И. Иванов", group: "351001"),
  supervisor: "П. П. Петров",
  admission: (title: "К защите допустить:", position: "Руководитель курсового проекта", name: "П. П. Петров", date: true),
)

// Курсовая работа (старый шифр специальности, с линиями для подписей)
#title-page(
  kind: "course-work",
  ..common,
  discipline: "Арифметические и логические основы цифровых устройств",
  topic: [Проектирование и логический синтез сумматора-умножителя двоично-четверичных чисел],
  code: doc-code("КР", "1-40 02 01", 517, specialization: "01"),
  student: (name: "И. И. Иванов", group: "350501"),
  supervisor: "Е. И. Ковшер",
  sign-lines: true,
)

// Отчет по лабораторной работе
#title-page(
  kind: "lab",
  ..common,
  discipline: "Теория электрических цепей",
  number: 3,
  topic: [Исследование простых цепей синусоидального тока],
  student: (name: "И. И. Иванов", group: "350501"),
  supervisor: (name: "Н. Н. Сидорова", position: "ассистент кафедры ТЭЦ"),
  labels: (checker: "Проверила:"),
)

// Лабораторная работа, выполненная бригадой
#title-page(
  kind: "lab",
  ..common,
  number: 1,
  topic: [Исследование цепи постоянного тока методом наложения],
  student: (
    (name: "Иванов И. И.", group: "350501"),
    (name: "Петров П. П.", group: "350501"),
  ),
  supervisor: "Сидоров С. С.",
)

// Практическая работа
#title-page(
  kind: "practical",
  ..common,
  discipline: "Метрология, стандартизация и сертификация",
  number: 2,
  topic: [Метрологические параметры в цифровых системах],
  student: (name: "И. М. Каптюг", group: "550503"),
  supervisor: "А. В. Доронина",
)

// Типовой расчет с вариантом
#title-page(
  kind: "typical-calc",
  ..common,
  discipline: "Теория электрических цепей",
  number: 2,
  variant: 17,
  student: (name: "И. И. Иванов", group: "350501"),
  supervisor: "С. С. Сидоров",
)

// Реферат
#title-page(
  kind: "essay",
  ..common,
  discipline: "Философия",
  topic: [Проблема сознания в философии XX века],
  student: (name: "И. И. Иванов", group: "350501"),
  supervisor: (name: "О. О. Орлова", position: "доцент кафедры философии"),
)

// Контрольная работа (заочная форма)
#title-page(
  kind: "control",
  faculty: "Инженерно-экономический факультет",
  department: "экономики",
  header-rows: (([Специальность], [6-05-0611-01 «Информационные системы и технологии»]),),
  discipline: "Экономика организации",
  variant: 4,
  student: (name: "И. И. Иванов", group: "382401"),
  supervisor: "Н. Н. Николаев",
)

// Отчет по практике
#title-page(
  kind: "practice",
  ..common,
  work: "по преддипломной практике",
  subtitle: [в ООО «Программные системы»],
  student: (name: "И. И. Иванов", group: "051001"),
  supervisor: (
    (label: "Руководитель практики от организации", name: "К. К. Кузнецов"),
    (label: "Руководитель практики от университета", name: "П. П. Петров"),
  ),
)

// Отчет о НИР
#title-page(
  kind: "research",
  ..common,
  topic: [Методы сжатия изображений на основе нейронных сетей],
  student: (name: "И. И. Иванов", group: "051001"),
  supervisor: (name: "П. П. Петров", label: "Научный руководитель"),
)

// Дипломная работа (старый шифр)
#title-page(
  kind: "diploma-work",
  ..common,
  admission: (position: "Заведующий кафедрой ПОИТ", name: "Л. П. Лапицкая"),
  topic: [Методы и алгоритмы распознавания рукописного текста],
  code: doc-code("ДР", "1-40 01 01", 64),
  student: "И. И. Иванов",
  supervisor: "П. П. Петров",
  consultants: (("по экономическому разделу", "К. Г. Маркс"),),
  normcontrol: "А. Я. Волк",
  reviewer: "И. И. Васечкин",
)

// Произвольный титульный лист
#title-page(
  kind: "custom",
  ..common,
  doc: "Индивидуальное задание",
  work: [по учебной (ознакомительной) практике],
  topic: [Разработка консольного приложения],
  student: (name: "И. И. Иванов", group: "351001"),
  supervisor: "П. П. Петров",
  signature-style: "block",
)
