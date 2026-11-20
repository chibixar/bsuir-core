# Text inside blocks and comments

## General style

- Use one language consistently throughout the scheme: Russian or Belarusian. Keep identifiers and function names exactly as they appear in the code, including case, pointer notation, and parentheses.
- Write concise, specific descriptions of the action, data, or result. Show the algorithm at a useful level of detail rather than copying whole code fragments into blocks.
- Use consistent terms for the same data and operation throughout the scheme. Introduce an abbreviation only when its meaning is clear from the surrounding text or a comment.
- Keep text readable. Break a long description into lines; if it still does not fit, reword it, add a comment, or adjust the text size while keeping it readable. Do not replace important logic with an ellipsis.
- Center text in most shapes. Left alignment is useful for a list of variable descriptions in a comment.

## What to write in each shape

The examples below use Russian, as in the approved schemes; use equivalent Belarusian wording when the scheme is in Belarusian.

| Shape | Content | Example |
|---|---|---|
| Terminal | A clear start or end label | `Начало`, `Конец` |
| Variables | Relevant input, intermediate, and output data | `Вх.: current, x`; `Пр.: *stack`; `Вых.: result` |
| Process | What changes and, where useful, its new value | `Присвоение i = 0`; `Увеличение count на 1` |
| Predefined process | `ф. name()` followed by a short purpose or result | `ф. tree_create_node()` / `Создание новой вершины` |
| Decision | The condition being tested, without the answer inside the shape | `current не равно NULL` |
| Input/output | The data being read or written, and the destination if useful | `Вывод сообщения об ошибке` |
| Loop start/end | The same loop identifier on both halves; put initialization, increment, or termination information in the relevant half | `Цикл i: i = 1…15`; `Конец цикла i` |
| Connector | The same unique letter on both ends of a continuation | `А` … `А` |

For a function call, distinguish the function name from its purpose: `ф. read_string()` identifies the call, while `Ввод строки statement` says what it does. Keep meaningful results in the description when they are needed to follow later steps.

Write a decision as a condition, not as an action. Place the answers beside their outgoing lines: `Да`/`Нет`, `Так`/`Не`, or specific values such as `'a'` and `'x'`. Make it clear which line each label belongs to and cover all outcomes represented in the code.

When a function has several exit paths, bring them to one `Конец`. If a returned value matters, label the relevant path with it. A separate process block for `return` is usually unnecessary.

## Comments

Place a comment near its associated block for information that would make the block crowded: a variable's purpose and type, the meanings of menu values, or an explanation of a special case. A useful pattern is `name — meaning, type`. For example:

```text
current — адрес указателя на узел, TreeNode**
x — данные нового товара, Product
```

Describe only what helps the reader understand the scheme. For menu values, list the actual choices and their actions, for example `'a' — добавить товар`. Keep pointer depth and data types accurate; do not introduce variables or behavior absent from the code.

Connect a comment to its block with a dashed line. It explains the block and is not a control-flow branch. Lab-work headers and task statements are not part of the scheme.

## Review

Compare identifiers, conditions, results, calls, and loop bounds against the source code. Check that each decision branch is labeled, the same connector letters refer to the same continuation, and explanations are unambiguous. Include only data relevant to the algorithm; when a variable list is needed, it usually follows the start. Finally, verify that text is readable, does not touch a border, and is not clipped.
