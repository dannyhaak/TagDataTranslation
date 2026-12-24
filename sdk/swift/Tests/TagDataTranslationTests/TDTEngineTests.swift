import XCTest
import TagDataTranslation

final class TDTEngineTests: XCTestCase {
    let engine = TDTEngine()

    private func encode(_ input: String, _ params: String) throws -> String {
        try TDTEngine.binaryToHex(engine.translate(input, to: "BINARY", params: params)).lowercased()
    }

    func testEncodesGrai() throws {
        XCTAssertEqual(try encode("grai=8710398000019400", "gs1companyprefixlength=7;taglength=96;filter=0"),
                       "331613a3f800004000000190")
    }

    func testEncodesDigitalLinkWithAidcData() throws {
        XCTAssertEqual(try encode("https://id.gs1.org/01/00614141123452/21/XYZ-123?10=LOT42", "filter=0;datatoggle=1"),
                       "f7800614141123452675d867ed76dc4194b393e36000")
    }

    func testDecodesHex() throws {
        let binary = try TDTEngine.hexToBinary("30340242201d8840009efdf7")
        XCTAssertEqual(try engine.translate(binary, to: "PURE_IDENTITY", params: "tagLength=96"),
                       "urn:epc:id:sgtin:0037000.030241.10419703")
    }

    func testFillsHexUpAtTheEnd() throws {
        let hex = "3674257bf6b7a659b2c2bf100000000000000000000000000000"
        let binary = String(try TDTEngine.hexToBinary(hex).prefix(198))
        XCTAssertEqual(try TDTEngine.binaryToHex(binary).lowercased(), hex)
    }

    func testReportsInvalidHexAndBinary() {
        XCTAssertThrowsError(try TDTEngine.hexToBinary("30xy"))
        XCTAssertThrowsError(try TDTEngine.hexToBinary("30\0"))
        XCTAssertThrowsError(try TDTEngine.binaryToHex("+101"))
    }

    func testReportsInvalidInput() {
        XCTAssertThrowsError(try engine.translate("not an epc", to: "BINARY"))
        XCTAssertNil(engine.tryTranslate("not an epc", to: "BINARY"))
    }
}
