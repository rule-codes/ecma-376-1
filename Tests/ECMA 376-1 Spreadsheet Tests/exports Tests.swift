import ECMA_376_1_Spreadsheet
import Testing

@Suite
struct `exports Tests` {

    @Test
    func `a type of part 1 is read at its path through this module`() {
        let cell = ECMA.`376`.`1`.Spreadsheet.Cell(reference: "A1", value: .number("42"))

        #expect(cell.value == .number("42"))
    }
}
