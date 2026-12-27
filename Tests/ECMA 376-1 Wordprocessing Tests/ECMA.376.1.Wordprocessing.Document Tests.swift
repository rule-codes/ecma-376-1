import Byte
import ECMA_376_1_Wordprocessing
import ECMA_376_2
import ISO_21320_1
import Testing
import W3C_XML

enum `ECMA.376.1.Wordprocessing.Document Tests` {}

extension `ECMA.376.1.Wordprocessing.Document Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `ECMA.376.1.Wordprocessing.Document Tests`.Test {
    static let namespaces = """
        xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" \
        xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" \
        xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" \
        xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" \
        xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" \
        xmlns:wps="http://schemas.microsoft.com/office/word/2010/wordprocessingShape" \
        xmlns:v="urn:schemas-microsoft-com:vml"
        """

    static let main = """
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\
        <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" \
        Target="word/document.xml"/></Relationships>
        """

    static func document(
        _ body: String,
        relationships: [(id: String, kind: String, target: String)] = [],
        parts: [(path: ISO.`21320`.`1`.Name, content: String)] = []
    ) throws(ECMA.`376`.`2`.Package.Error) -> ECMA.`376`.`1`.Wordprocessing.Document {
        let listed = relationships.map { relationship in
            "<Relationship Id=\"\(relationship.id)\" "
                + "Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/\(relationship.kind)\" "
                + "Target=\"\(relationship.target)\"/>"
        }.joined()
        let entries: [(path: ISO.`21320`.`1`.Name, content: String)] =
            [
                (path: "_rels/.rels", content: Self.main),
                (
                    path: "word/document.xml",
                    content: "<w:document \(Self.namespaces)><w:body>\(body)</w:body></w:document>"
                ),
                (
                    path: "word/_rels/document.xml.rels",
                    content: "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
                        + listed + "</Relationships>"
                ),
            ] + parts
        var archive = ISO.`21320`.`1`.Archive()
        for entry in entries {
            do throws(ISO.`21320`.`1`.Archive.Error) {
                try archive.add(path: entry.path, content: entry.content)
            } catch {
                preconditionFailure("fixture entry \(entry.path) is not archivable: \(error)")
            }
        }
        return try ECMA.`376`.`1`.Wordprocessing.Document(
            ECMA.`376`.`2`.Package(archive.finalize().map(Byte.init(bitPattern:)))
        )
    }

    static func texts(_ blocks: [ECMA.`376`.`1`.Wordprocessing.Block]) -> [String] {
        blocks.flatMap(\.paragraphs).map(\.text)
    }
}

extension `ECMA.376.1.Wordprocessing.Document Tests`.Test.Unit {
    @Test func `a paragraph's text is its runs' text with their tabs and breaks, deleted text and field codes apart`() throws {
        let document = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
            """
            <w:p><w:pPr><w:tabs><w:tab w:val="left" w:pos="720"/></w:tabs></w:pPr><w:r><w:t>Voorbeeld B.V.</w:t></w:r></w:p>
            <w:p><w:r><w:t xml:space="preserve">Factuurdatum: </w:t></w:r><w:r><w:t>3 oktober 2026</w:t></w:r></w:p>
            <w:p><w:r><w:t>Bedrag</w:t><w:tab/><w:t>€ 12,00 &amp; btw</w:t><w:br/><w:t>Betaal vóór 1 november</w:t></w:r></w:p>
            <w:p><w:del><w:r><w:delText>weg</w:delText></w:r></w:del><w:r><w:instrText>PAGE</w:instrText></w:r></w:p>
            """
        )
        #expect(
            `ECMA.376.1.Wordprocessing.Document Tests`.Test.texts(document.body) == [
                "Voorbeeld B.V.",
                "Factuurdatum: 3 oktober 2026",
                "Bedrag\t€ 12,00 & btw\nBetaal vóór 1 november",
                "",
            ]
        )
        #expect(document.body.last?.paragraphs.first?.runs.flatMap(\.content) == [.deletedText("weg"), .fieldCode("PAGE")])
    }

    @Test func `headers and footers are the parts the sections refer to, each once, in the order first referred to`() throws {
        let header = { (text: String) in
            "<w:hdr \(`ECMA.376.1.Wordprocessing.Document Tests`.Test.namespaces)><w:p><w:r><w:t>\(text)</w:t></w:r></w:p></w:hdr>"
        }
        let footer = { (text: String) in
            "<w:ftr \(`ECMA.376.1.Wordprocessing.Document Tests`.Test.namespaces)><w:p><w:r><w:t>\(text)</w:t></w:r></w:p></w:ftr>"
        }
        let document = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
            """
            <w:p><w:pPr><w:sectPr><w:headerReference w:type="default" r:id="rId2"/></w:sectPr></w:pPr>\
            <w:r><w:t>Geachte heer,</w:t></w:r></w:p>
            <w:sectPr><w:headerReference w:type="first" r:id="rId1"/><w:headerReference w:type="default" r:id="rId2"/>\
            <w:footerReference w:type="default" r:id="rId3"/></w:sectPr>
            """,
            relationships: [
                ("rId1", "header", "header1.xml"),
                ("rId2", "header", "header2.xml"),
                ("rId3", "footer", "footer1.xml"),
                ("rId4", "footer", "footer2.xml"),
            ],
            parts: [
                ("word/header1.xml", header("Voorbeeld B.V.")),
                ("word/header2.xml", header("Utrecht")),
                ("word/footer1.xml", footer("KvK 12345678")),
                ("word/footer2.xml", footer("Niet verwezen")),
            ]
        )
        #expect(document.headers.map { `ECMA.376.1.Wordprocessing.Document Tests`.Test.texts($0.blocks) } == [["Utrecht"], ["Voorbeeld B.V."]])
        #expect(document.footers.map { `ECMA.376.1.Wordprocessing.Document Tests`.Test.texts($0.blocks) } == [["KvK 12345678"]])
        #expect(`ECMA.376.1.Wordprocessing.Document Tests`.Test.texts(document.body) == ["Geachte heer,"])
    }

    @Test func `a table's paragraphs are read row by row and cell by cell`() throws {
        let document = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
            """
            <w:tbl><w:tblPr/><w:tblGrid/>\
            <w:tr><w:tc><w:p><w:r><w:t>Omschrijving</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>Bedrag</w:t></w:r></w:p></w:tc></w:tr>\
            <w:tr><w:tc><w:p><w:r><w:t>Huur</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>€ 950</w:t></w:r></w:p></w:tc></w:tr>\
            </w:tbl>
            """
        )
        #expect(`ECMA.376.1.Wordprocessing.Document Tests`.Test.texts(document.body) == ["Omschrijving", "Bedrag", "Huur", "€ 950"])
    }

    @Test func `a text box is read once, from the first alternative, after the paragraph that holds it`() throws {
        let box = "<w:txbxContent><w:p><w:r><w:t>Postbus 1</w:t></w:r></w:p></w:txbxContent>"
        let document = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
            """
            <w:p><w:r><w:t>Aan</w:t></w:r><w:r><mc:AlternateContent>\
            <mc:Choice Requires="wps"><w:drawing><wp:anchor><a:graphic><a:graphicData><wps:wsp><wps:txbx>\(box)\
            </wps:txbx></wps:wsp></a:graphicData></a:graphic></wp:anchor></w:drawing></mc:Choice>\
            <mc:Fallback><w:pict><v:shape><v:textbox>\(box)</v:textbox></v:shape></w:pict></mc:Fallback>\
            </mc:AlternateContent></w:r></w:p>
            """
        )
        #expect(`ECMA.376.1.Wordprocessing.Document Tests`.Test.texts(document.body) == ["Aan", "Postbus 1"])
        #expect(document.body.first?.paragraphs.first?.text == "Aan")
    }

    @Test func `hyperlinks, insertions and content controls are opened to their runs, moved-away runs are not`() throws {
        let document = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
            """
            <w:sdt><w:sdtContent><w:p><w:hyperlink r:id="rId9"><w:r><w:t>Mijn</w:t></w:r></w:hyperlink>\
            <w:ins><w:r><w:t> overzicht</w:t></w:r></w:ins>\
            <w:moveFrom><w:r><w:t> elders</w:t></w:r></w:moveFrom></w:p></w:sdtContent></w:sdt>
            """
        )
        #expect(`ECMA.376.1.Wordprocessing.Document Tests`.Test.texts(document.body) == ["Mijn overzicht"])
    }
}

extension `ECMA.376.1.Wordprocessing.Document Tests`.Test.`Edge Case` {
    @Test func `a reference to a relationship the document does not have is refused`() {
        #expect(throws: ECMA.`376`.`2`.Package.Error.unexpected("headerReference")) {
            try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
                "<w:sectPr><w:headerReference w:type=\"default\" r:id=\"rId9\"/></w:sectPr>"
            )
        }
    }

    @Test func `a main part that is no document is refused by its root element`() throws {
        var archive = ISO.`21320`.`1`.Archive()
        let entries: [(path: ISO.`21320`.`1`.Name, content: String)] = [
            (path: "_rels/.rels", content: `ECMA.376.1.Wordprocessing.Document Tests`.Test.main),
            (path: "word/document.xml", content: "<w:styles xmlns:w=\"urn:w\"/>"),
        ]
        for entry in entries {
            do throws(ISO.`21320`.`1`.Archive.Error) {
                try archive.add(path: entry.path, content: entry.content)
            } catch {
                preconditionFailure("fixture entry \(entry.path) is not archivable: \(error)")
            }
        }
        let package = try ECMA.`376`.`2`.Package(archive.finalize().map(Byte.init(bitPattern:)))
        #expect(throws: ECMA.`376`.`2`.Package.Error.unexpected("w:styles")) {
            try ECMA.`376`.`1`.Wordprocessing.Document(package)
        }
    }
}

extension `ECMA.376.1.Wordprocessing.Document Tests`.Test.`Edge Case` {
    @Test func `content controls without content and alternates without a choice are read as far as they go`() throws {
        let box = "<w:txbxContent><w:p><w:r><w:t>Postbus 1</w:t></w:r></w:p></w:txbxContent>"
        let document = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
            """
            <w:sdt/><w:p><w:sdt/><w:sdt><w:sdtContent><w:r><w:t>Aan</w:t></w:r></w:sdtContent></w:sdt>\
            <w:r><mc:AlternateContent><mc:Fallback><w:pict><v:shape><v:textbox>\(box)</v:textbox></v:shape></w:pict></mc:Fallback>\
            </mc:AlternateContent></w:r><w:r><mc:AlternateContent/></w:r></w:p>
            """
        )
        #expect(`ECMA.376.1.Wordprocessing.Document Tests`.Test.texts(document.body) == ["Aan", "Postbus 1"])
        #expect(document.body.first?.paragraphs.first?.runs.first?.text == "Aan")
    }

    @Test func `the first relationship with an id wins and a reference without an id is passed over`() throws {
        let header = { (text: String) in
            "<w:hdr \(`ECMA.376.1.Wordprocessing.Document Tests`.Test.namespaces)><w:p><w:r><w:t>\(text)</w:t></w:r></w:p></w:hdr>"
        }
        let document = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
            "<w:sectPr><w:headerReference w:type=\"first\"/><w:headerReference w:type=\"default\" r:id=\"rId1\"/></w:sectPr>",
            relationships: [("rId1", "header", "header1.xml"), ("rId1", "header", "header2.xml")],
            parts: [("word/header1.xml", header("Eerste")), ("word/header2.xml", header("Tweede"))]
        )
        #expect(document.headers.map { `ECMA.376.1.Wordprocessing.Document Tests`.Test.texts($0.blocks) } == [["Eerste"]])
    }
}

extension `ECMA.376.1.Wordprocessing.Document Tests`.Test.Unit {
    @Test func `paragraphs inside custom markup are read in their place`() throws {
        let document = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
            """
            <w:p><w:r><w:t>Voor</w:t></w:r></w:p>\
            <w:customXml w:element="adres"><w:p><w:r><w:t>Postbus 1</w:t></w:r></w:p></w:customXml>\
            <w:p><w:r><w:t>Na</w:t></w:r></w:p>
            """
        )
        #expect(`ECMA.376.1.Wordprocessing.Document Tests`.Test.texts(document.body) == ["Voor", "Postbus 1", "Na"])
    }

    @Test func `a carriage return ends the line, and a run's formatting is no content`() throws {
        let document = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
            "<w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Boven</w:t><w:cr/><w:t>Onder</w:t></w:r></w:p>"
        )
        #expect(document.body.first?.paragraphs.first?.runs.map(\.content) == [[.text("Boven"), .carriageReturn, .text("Onder")]])
        #expect(`ECMA.376.1.Wordprocessing.Document Tests`.Test.texts(document.body) == ["Boven\nOnder"])
    }

    @Test func `of a choice and its fallback, only the choice is read`() throws {
        let box = { (text: String) in
            "<v:textbox><w:txbxContent><w:p><w:r><w:t>\(text)</w:t></w:r></w:p></w:txbxContent></v:textbox>"
        }
        let document = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
            """
            <w:p><w:r><mc:AlternateContent><mc:Choice Requires="wps"><w:pict>\(box("Keuze"))</w:pict></mc:Choice>\
            <mc:Fallback><w:pict>\(box("Terugval"))</w:pict></mc:Fallback></mc:AlternateContent></w:r></w:p>
            """
        )
        #expect(`ECMA.376.1.Wordprocessing.Document Tests`.Test.texts(document.body) == ["", "Keuze"])
    }
}

extension `ECMA.376.1.Wordprocessing.Document Tests`.Test.`Edge Case` {
    @Test func `a header part with another root element is refused by that element`() {
        #expect(throws: ECMA.`376`.`2`.Package.Error.unexpected("w:ftr")) {
            try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(
                "<w:sectPr><w:headerReference w:type=\"default\" r:id=\"rId1\"/></w:sectPr>",
                relationships: [("rId1", "header", "header1.xml")],
                parts: [("word/header1.xml", "<w:ftr \(`ECMA.376.1.Wordprocessing.Document Tests`.Test.namespaces)/>")]
            )
        }
    }
}

extension `ECMA.376.1.Wordprocessing.Document Tests`.Test.`Edge Case` {
    struct Shape: CustomTestStringConvertible {
        let testDescription: String
        let prefix: String
        let open: String
        let inner: String
        let close: String
        let suffix: String
        let most: Int
        var deep = 9_900

        func body(_ count: Int) -> String {
            prefix + String(repeating: open, count: count) + inner + String(repeating: close, count: count) + suffix
        }
    }

    static let shapes = [
        Shape(testDescription: "custom XML", prefix: "", open: "<w:customXml>", inner: "<w:p/>", close: "</w:customXml>", suffix: "", most: 253),
        Shape(testDescription: "insertions", prefix: "<w:p>", open: "<w:ins>", inner: "<w:r/>", close: "</w:ins>", suffix: "</w:p>", most: 252),
        Shape(testDescription: "a picture", prefix: "<w:p><w:r><w:pict>", open: "<v:group>", inner: "", close: "</v:group>", suffix: "</w:pict></w:r></w:p>", most: 251),
        Shape(testDescription: "unknown elements", prefix: "", open: "<w:unknown>", inner: "", close: "</w:unknown>", suffix: "", most: 254),
        Shape(testDescription: "tables", prefix: "", open: "<w:tbl><w:tr><w:tc>", inner: "<w:p/>", close: "</w:tc></w:tr></w:tbl>", suffix: "", most: 84, deep: 3_300),
    ]

    @Test(arguments: shapes)
    func `markup nested to the depth limit is read`(shape: Shape) throws {
        _ = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(shape.body(shape.most))
    }

    @Test(arguments: shapes)
    func `markup nested past the depth limit is refused`(shape: Shape) throws {
        for count in [shape.deep, shape.most + 1] {
            let refusal = #expect(throws: ECMA.`376`.`2`.Package.Error.self) {
                _ = try `ECMA.376.1.Wordprocessing.Document Tests`.Test.document(shape.body(count))
            }
            guard case .markup(let error) = refusal else {
                Issue.record("\(count) refused as \(String(describing: refusal))")
                return
            }
            #expect(error.reason == .depthExceeded(limit: 256))
        }
    }
}
