# Question diagrams

Chapter files live in `assets/grade3_math/`. A normal entry in `questions`
can specify a `type` and a `visualSpec`. Each alternate has its own
`visualSpec` and answer.

```json
{
  "id": "clock_example",
  "type": "clock",
  "prompt": "این ساعت چند است؟",
  "visualSpec": {"type": "clock", "hour": 3, "minute": 30},
  "hint": "به هر دو عقربه نگاه کن.",
  "explanation": "ساعت سه و نیم است.",
  "choices": ["۳:۳۰", "۶:۱۵", "۳:۰۰", "۲:۳۰"],
  "answer": 0
}
```

Diagram types include `clock` (hour, minute), `pie` (parts, filled),
`array` (rows, columns, symbol), `assortment` (groups with label, count,
symbol), `pattern`, `machine`, `rectangle`, `symmetry`, `pieCompare`
and `text`. Symbols include apple, star, red, blue and dot.

For interactive exercises, add an entry to `practiceItems` with a `type`
and a `variants` array. Existing examples in the chapter files use
`pizza`, `apples`, `connectors`, `order` and `color`. Connector variants
have `words`, `degrees` (the correct pie for each word) and `shapeOrder`
(the displayed pie order). These exercises use the design's three pairs.
Each question supports at most five alternates.

Bump the chapter's `version` when shipping changes so installed packs update.
Keep `progressVersion` unchanged for wording or diagram-only edits that
preserve question order and answers.
