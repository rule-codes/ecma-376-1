#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import ECMA_376_1_Wordprocessing
    import ISO_21320_1
    import Testing

    extension Allocations {
        private static func package() throws -> ECMA.`376`.`2`.Package {
            let types = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/"
            var archive = ISO.`21320`.`1`.Archive()
            let parts = [
                (
                    "_rels/.rels",
                    "<Relationships><Relationship Id=\"rId1\" Type=\"\(types)officeDocument\" Target=\"word/document.xml\"/></Relationships>"
                ),
                ("word/document.xml", "<document><body><p><r><t>Huur</t></r></p></body></document>"),
                ("word/_rels/document.xml.rels", "<Relationships/>"),
            ]
            for (path, content) in parts {
                try archive.add(path: ISO.`21320`.`1`.Name(path), content: content)
            }
            return try ECMA.`376`.`2`.Package(archive.finalize().map(Byte.init(bitPattern:)))
        }

        @Test
        func `Wordprocessing.Document by hand`() throws {
            let package = try Self.package()
            // CEILING: it reads three parts of the archive, each into its elements, and makes the blocks, runs and contents of them.
            Self.record("ECMA.376.1.Wordprocessing.Document.init(_:)", expected: 94) {
                do { Benchmark.consume(try ECMA.`376`.`1`.Wordprocessing.Document(package)) } catch {}
            }
        }
    }
#endif
