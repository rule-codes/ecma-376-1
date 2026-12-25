import ECMA_376_1_Wordprocessing
import Testing

@Suite
struct `ECMA.376.1.Wordprocessing.Run Tests` {
    @Test
    func `a run's text writes its tabs as tab characters`() {
        let run = ECMA.`376`.`1`.Wordprocessing.Run(content: [.text("Huur"), .tab])

        #expect(run.text == "Huur\t")
    }
}
