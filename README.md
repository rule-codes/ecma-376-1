# ecma-376-1

Use this package when you need the word-processing or spreadsheet markup of Office Open XML, as ECMA-376 Part 1 defines it.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ecma-376-1", branch: "main")`
- `.product(name: "ECMA 376-1", package: "ecma-376-1")`
- `.product(name: "ECMA 376-1 Wordprocessing", package: "ecma-376-1")`
- `.product(name: "ECMA 376-1 Spreadsheet", package: "ecma-376-1")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `ECMA 376-1` (library)
- `ECMA 376-1 Wordprocessing` (library)
- `ECMA 376-1 Spreadsheet` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### ECMA_376_1

- `ECMA.376.1` (enum)

### ECMA_376_1_Spreadsheet

- `ECMA.376.1.Spreadsheet` (enum)
- `ECMA.376.1.Spreadsheet.Cell` (struct)
- `ECMA.376.1.Spreadsheet.Cell.Value` (enum)
- `ECMA.376.1.Spreadsheet.Row` (struct)
- `ECMA.376.1.Spreadsheet.Workbook` (struct)
- `ECMA.376.1.Spreadsheet.Worksheet` (struct)

### ECMA_376_1_Wordprocessing

- `ECMA.376.1.Wordprocessing` (enum)
- `ECMA.376.1.Wordprocessing.Block` (enum)
- `ECMA.376.1.Wordprocessing.Document` (struct)
- `ECMA.376.1.Wordprocessing.Footer` (struct)
- `ECMA.376.1.Wordprocessing.Header` (struct)
- `ECMA.376.1.Wordprocessing.Paragraph` (struct)
- `ECMA.376.1.Wordprocessing.Run` (struct)
- `ECMA.376.1.Wordprocessing.Run.Content` (enum)
- `ECMA.376.1.Wordprocessing.Table` (struct)
- `ECMA.376.1.Wordprocessing.Table.Cell` (struct)
- `ECMA.376.1.Wordprocessing.Table.Row` (struct)
