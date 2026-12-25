public import ECMA_376_1

extension ECMA.`376`.`1`.Wordprocessing.Table {
    public struct Cell: Sendable, Hashable {
        public var blocks: [ECMA.`376`.`1`.Wordprocessing.Block]

        public init(blocks: [ECMA.`376`.`1`.Wordprocessing.Block]) {
            self.blocks = blocks
        }
    }
}
