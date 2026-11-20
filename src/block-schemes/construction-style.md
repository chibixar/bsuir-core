# Constructing a flowchart

1. Read the complete code and identify inputs, outputs, important actions, conditions, loops, and calls. Plan one start and one common end.
2. Outline the sequence before choosing coordinates. Record each condition's outcomes, merge points, and loop returns. Make sure every path matches the code.
3. Lay out the main flow from top to bottom. Leave room at the sides for branches, return lines, and comments. For large schemes, split the drawing at logical boundaries and use matching lettered connectors; avoid splitting a loop across pages where possible.
4. Choose the shapes: a rounded terminal, a rectangle for an action or variables, a rectangle with two internal vertical lines for a call, a decision diamond, an input/output parallelogram, paired loop start and end symbols, and a circular connector. The module fixes ordinary shapes at 40 × 20 mm, terminals at 40 × 10 mm, and connectors at 10 mm in diameter. Keep these dimensions consistent throughout the scheme.
5. Connect shapes with straight horizontal and vertical segments. Usually enter at the top and leave at the bottom; use the side vertices of a diamond as well. The approved examples also use horizontal connections between calls when they make the sequence clear. Point arrows toward their destinations; at a merge, an arrow on the shared segment is sufficient.
6. Label each decision branch next to its line. A shared return can use a separate side line and T-junctions. Avoid crossings and lines through shapes or text; move a branch or use paired connectors when needed. Bridge arcs over crossings are unnecessary.
7. Add comments as open brackets connected to their blocks by dashed lines. In the prioritized SVG examples the bracket is solid and only the connecting line is dashed; the side facing the free text is open. Do not confuse a comment with a control-flow line.
8. Check every path from start to end and every loop, all branch labels and matching connector letters, readability, margins, and crossings. Export and inspect the actual page, especially after scaling.

## Automation limits

The module provides shapes, ports, lines, labels, and comments. It does not automatically lay out elements or verify the correctness of a scheme. Choose the canvas size and routes, place the scheme in the document, and split it across pages when necessary. The user's examples do not require copying lab headers, task statements, boxes containing structure declarations, or author signatures.

## Notes from the textbook

On pages 4–5 of Kovalchuk's textbook, an ordinary symbol has height `a` and width `b = 1.5a` or `2a`; both the connector diameter and terminal height are `0.5a`. The module selects `a = 20mm` and `b = 2a` consistently, with `a` a multiple of 5. These values are fixed: ordinary symbols are 40 × 20 mm, terminals 40 × 10 mm, and connectors 10 mm in diameter. Give both loop symbols the same identifier and place the condition and parameter change in the appropriate half.

In the image provided by the user, the stored-data, manual-input, display, and direct-access symbols are crossed out as unsuitable for this task. Some appear in the textbook's examples, so do not copy them automatically: use the available data parallelogram or another shape accepted by the teacher. These markings do not establish the current legal status of any standard.
