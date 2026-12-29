import XCTest
@testable import Leipick
final class DomainTests:XCTestCase {
 func testReferenceCalculation(){let p=InspectionCalc(Record(name:"Lamp",numbers:[120,150,15],tags:["Structure","Function"]));XCTAssertGreaterThan(p.percent,0);XCTAssertLessThan(p.percent,100);XCTAssertGreaterThanOrEqual(p.offer,0);XCTAssertLessThanOrEqual(p.offer,150)}
 @MainActor func testRoundTripEditDelete() throws {
 let url=URL.temporaryDirectory.appending(path:UUID().uuidString).appending(path:"store.json")
 let store=Studio(file:url);var record=Record(name:"First",numbers:recordFields.map{$0.initial});XCTAssertTrue(store.save(record));record.name="Second";XCTAssertTrue(store.save(record));store.mark(record.id)
 let read=Studio(file:url);XCTAssertEqual(read.ledger.entries.count,1);XCTAssertEqual(read.ledger.created,1);XCTAssertEqual(read.entry(record.id)?.name,"Second");XCTAssertEqual(read.entry(record.id)?.count,1);read.delete(record.id);XCTAssertTrue(Studio(file:url).ledger.entries.isEmpty);XCTAssertEqual(read.ledger.marked,1)
 }
 @MainActor func testCorruptStorePreserved() throws {let url=URL.temporaryDirectory.appending(path:UUID().uuidString);let corrupt=Data("broken".utf8);try corrupt.write(to:url);let store=Studio(file:url);XCTAssertNotNil(store.warning);XCTAssertFalse(store.save(Record(name:"x",numbers:[])));XCTAssertEqual(try Data(contentsOf:url),corrupt)}
}