public import ECMA_376_1

extension ECMA.`376`.`1`.Wordprocessing {
    public enum Block: Sendable, Hashable {
        case paragraph(ECMA.`376`.`1`.Wordprocessing.Paragraph)
        case table(ECMA.`376`.`1`.Wordprocessing.Table)
    }
}

extension ECMA.`376`.`1`.Wordprocessing.Block {
    public var paragraphs: [ECMA.`376`.`1`.Wordprocessing.Paragraph] {
        switch self {
        case .paragraph(let paragraph):
            [paragraph] + paragraph.textboxes.flatMap { $0.flatMap({ $0.paragraphs }) }

        case .table(let table):
            table.rows.flatMap { $0.cells.flatMap { $0.blocks.flatMap({ $0.paragraphs }) } }
        }
    }
}
