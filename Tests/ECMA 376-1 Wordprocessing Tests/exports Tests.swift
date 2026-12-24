import ECMA_376_1_Wordprocessing
import Testing

@Suite
struct `exports Tests` {

    @Test
    func `a type of part 1 is read at its path through this module`() {
        let run = ECMA.`376`.`1`.Wordprocessing.Run(content: [.text("Huur"), .tab])

        #expect(run.text == "Huur\t")
    }
}
