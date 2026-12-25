public import ECMA_376_1

extension ECMA.`376`.`1`.Wordprocessing.Table {
    public struct Row: Sendable, Hashable {
        public var cells: [ECMA.`376`.`1`.Wordprocessing.Table.Cell]

        public init(cells: [ECMA.`376`.`1`.Wordprocessing.Table.Cell]) {
            self.cells = cells
        }
    }
}
