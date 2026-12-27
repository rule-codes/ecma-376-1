#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import ECMA_376_1_Spreadsheet
    import ISO_21320_1
    import Testing

    extension Allocations {
        private static func package() throws -> ECMA.`376`.`2`.Package {
            let types = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/"
            var archive = ISO.`21320`.`1`.Archive()
            let parts = [
                (
                    "_rels/.rels",
                    "<Relationships><Relationship Id=\"rId1\" Type=\"\(types)officeDocument\" Target=\"xl/workbook.xml\"/></Relationships>"
                ),
                ("xl/workbook.xml", "<workbook><sheets><sheet name=\"Blad1\" id=\"rId1\"/></sheets></workbook>"),
                (
                    "xl/_rels/workbook.xml.rels",
                    "<Relationships><Relationship Id=\"rId1\" Type=\"\(types)worksheet\" Target=\"sheet1.xml\"/>"
                        + "<Relationship Id=\"rId2\" Type=\"\(types)sharedStrings\" Target=\"strings.xml\"/></Relationships>"
                ),
                ("xl/strings.xml", "<sst><si><t>Huur</t></si></sst>"),
                ("xl/sheet1.xml", "<worksheet><sheetData><row><c r=\"A1\" t=\"s\"><v>0</v></c></row></sheetData></worksheet>"),
            ]
            for (path, content) in parts {
                try archive.add(path: ISO.`21320`.`1`.Name(path), content: content)
            }
            return try ECMA.`376`.`2`.Package(archive.finalize().map(Byte.init(bitPattern:)))
        }

        @Test
        func `Spreadsheet.Workbook by hand`() throws {
            let package = try Self.package()
            // CEILING: it reads five parts of the archive, each into its elements, and makes the sheets, rows and cells of them.
            Self.record("ECMA.376.1.Spreadsheet.Workbook.init(_:)", expected: 192) {
                do { Benchmark.consume(try ECMA.`376`.`1`.Spreadsheet.Workbook(package)) } catch {}
            }
        }
    }
#endif
