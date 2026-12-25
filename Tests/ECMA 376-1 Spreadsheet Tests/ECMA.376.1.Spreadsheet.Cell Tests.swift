import ECMA_376_1_Spreadsheet
import Testing

@Suite
struct `ECMA.376.1.Spreadsheet.Cell Tests` {
    @Test
    func `a cell keeps the value it was given`() {
        let cell = ECMA.`376`.`1`.Spreadsheet.Cell(reference: "A1", value: .number("42"))

        #expect(cell.value == .number("42"))
    }
}
