// Оформление текстовых документов по СТП 01-2024 БГУИР
// «Дипломные проекты (работы). Общие требования».

#import "src/style.typ": stp
#import "src/common.typ": enum-letters, no-page-number
#import "src/title.typ": doc-code, presets as title-presets, title-page
#import "src/structure.typ": appendices, appendix, clause, subclause
#import "src/figures.typ": table-note
#import "src/parts.typ": abstract, insert-page, note, notes, where

// Независимый модуль блок-схем; импортируется как отдельное пространство имен.
#import "src/block-schemes/lib.typ" as block-schemes

#import "src/drawing-sheet.typ": drawing-sheet
#import "src/vedomost.typ": vedomost, vedomost-section
