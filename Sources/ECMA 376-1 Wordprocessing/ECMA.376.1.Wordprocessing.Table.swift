public import ECMA_376_1

extension ECMA.`376`.`1`.Wordprocessing {
    public struct Table: Sendable, Hashable {
        public var rows: [ECMA.`376`.`1`.Wordprocessing.Table.Row]

        public init(rows: [ECMA.`376`.`1`.Wordprocessing.Table.Row]) {
            self.rows = rows
        }
    }
}
