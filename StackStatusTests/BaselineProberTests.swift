import XCTest
@testable import StackStatus

final class BaselineProberTests: XCTestCase {
    private let gatewaySpec = ProbeSpec.tcp(host: "192.168.1.1", port: 80)
    private let internetSpec = ProbeSpec.httpsHead(url: URL(string: "https://www.apple.com/library/test/success.html")!)

    func testBlockedGatewayWithWorkingInternetNamesThePermission() {
        let gateway = ProbeResult(spec: gatewaySpec, ok: false, detail: "Network is down", blocked: true)
        let internet = ProbeResult(spec: internetSpec, ok: true, latency: 0.05)
        let result = BaselineProber.interpret(gateway: gateway, internet: internet)
        XCTAssertFalse(result.ok)
        XCTAssertTrue(result.blocked)
        XCTAssertEqual(result.detail, BaselineProber.localNetworkDeniedDetail)
    }

    func testBlockedGatewayWithDeadInternetIsLeftAlone() {
        let gateway = ProbeResult(spec: gatewaySpec, ok: false, detail: "Network is down", blocked: true)
        let internet = ProbeResult(spec: internetSpec, ok: false, detail: "Timed out")
        let result = BaselineProber.interpret(gateway: gateway, internet: internet)
        XCTAssertEqual(result, gateway)
    }

    func testOrdinaryGatewayFailureIsLeftAlone() {
        let gateway = ProbeResult(spec: gatewaySpec, ok: false, detail: "Timed out")
        let internet = ProbeResult(spec: internetSpec, ok: true, latency: 0.05)
        XCTAssertEqual(BaselineProber.interpret(gateway: gateway, internet: internet), gateway)
    }

    func testHealthyGatewayIsLeftAlone() {
        let gateway = ProbeResult(spec: gatewaySpec, ok: true, latency: 0.006, detail: "Connected")
        let internet = ProbeResult(spec: internetSpec, ok: true, latency: 0.05)
        XCTAssertEqual(BaselineProber.interpret(gateway: gateway, internet: internet), gateway)
    }

    func testBlockedTCPOutcomeMapsToBlockedResult() async {
        // ENETDOWN surfaces as the blocked outcome; make sure run() carries the flag through.
        let result = TCPProbe.result(for: .blocked, spec: gatewaySpec, refusedCountsAsUp: true)
        XCTAssertFalse(result.ok)
        XCTAssertTrue(result.blocked)
        let refused = TCPProbe.result(for: .refused(0.01), spec: gatewaySpec, refusedCountsAsUp: true)
        XCTAssertTrue(refused.ok)
        XCTAssertFalse(refused.blocked)
    }
}
