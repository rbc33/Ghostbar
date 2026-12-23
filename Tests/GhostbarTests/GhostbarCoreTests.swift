import XCTest
@testable import GhostbarCore

final class GhostbarCoreTests: XCTestCase {
    // MARK: - SlashCommand

    func testNotACommand() {
        XCTAssertEqual(SlashCommand.parse("hello world"), .notACommand)
        XCTAssertEqual(SlashCommand.parse(""), .notACommand)
        XCTAssertEqual(SlashCommand.parse("   "), .notACommand)
        XCTAssertEqual(SlashCommand.parse("what is /clear?"), .notACommand)
    }

    func testActionCommands() {
        XCTAssertEqual(SlashCommand.parse("/clear"), .clear)
        XCTAssertEqual(SlashCommand.parse("  /NEW  "), .clear)
        XCTAssertEqual(SlashCommand.parse("/export"), .export)
        XCTAssertEqual(SlashCommand.parse("/save"), .export)
        XCTAssertEqual(SlashCommand.parse("/pin"), .togglePin)
        XCTAssertEqual(SlashCommand.parse("/help"), .help)
        XCTAssertEqual(SlashCommand.parse("/?"), .help)
    }

    func testOpacityCommandParsingAndClamping() {
        XCTAssertEqual(SlashCommand.parse("/opacity 65"), .setOpacity(0.65))
        XCTAssertEqual(SlashCommand.parse("/opacity 80%"), .setOpacity(0.8))
        XCTAssertEqual(SlashCommand.parse("/opacity 5"), .setOpacity(WindowPreferences.minOpacity))
        XCTAssertEqual(SlashCommand.parse("/opacity 150"), .setOpacity(WindowPreferences.maxOpacity))

        if case .error(let msg) = SlashCommand.parse("/opacity") {
            XCTAssertTrue(msg.contains("Usage"))
        } else {
            XCTFail("Expected usage error for bare /opacity")
        }

        if case .error(let msg) = SlashCommand.parse("/opacity abc") {
            XCTAssertTrue(msg.contains("Invalid"))
        } else {
            XCTFail("Expected invalid error for non-numeric opacity")
        }
    }

    func testPromptCommandsWithAndWithoutArgs() {
        if case .sendPrompt(let expanded) = SlashCommand.parse("/hint binary search") {
            XCTAssertTrue(expanded.contains("binary search"))
            XCTAssertTrue(expanded.lowercased().contains("hint"))
        } else {
            XCTFail("Expected sendPrompt for /hint")
        }

        if case .sendPrompt(let fallback) = SlashCommand.parse("/complexity") {
            XCTAssertTrue(fallback.lowercased().contains("screenshot"))
            XCTAssertTrue(fallback.lowercased().contains("big-o"))
        } else {
            XCTFail("Expected screenshot fallback prompt for bare /complexity")
        }

        for cmd in ["/review x", "/explain y", "/concise z", "/summarize w"] {
            if case .sendPrompt = SlashCommand.parse(cmd) {
                continue
            }
            XCTFail("Expected sendPrompt for \(cmd)")
        }
    }

    func testUnknownCommand() {
        if case .error(let msg) = SlashCommand.parse("/doesnotexist") {
            XCTAssertTrue(msg.contains("/doesnotexist"))
        } else {
            XCTFail("Expected error for unknown command")
        }
    }

    func testSuggestionsFiltering() {
        XCTAssertEqual(SlashCommand.suggestions(for: "/").count, SlashCommand.catalog.count)
        XCTAssertEqual(SlashCommand.suggestions(for: "/c").map(\.name), ["/clear", "/complexity", "/concise"])
        XCTAssertEqual(SlashCommand.suggestions(for: "/op").map(\.name), ["/opacity"])
        XCTAssertTrue(SlashCommand.suggestions(for: "plain text").isEmpty)
        XCTAssertTrue(SlashCommand.suggestions(for: "/hint two sum").isEmpty)
    }

    // MARK: - WindowPreferences

    func testWindowPreferencesPersistenceAndClamping() {
        let suiteName = "com.local.ghostbar.tests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            XCTFail("Could not create isolated UserDefaults suite")
            return
        }
        defer { defaults.removePersistentDomain(forName: suiteName) }

        XCTAssertEqual(WindowPreferences.loadOpacity(from: defaults), 1.0)
        XCTAssertTrue(WindowPreferences.loadPinned(from: defaults))

        XCTAssertEqual(WindowPreferences.saveOpacity(0.1, to: defaults), 0.2)
        XCTAssertEqual(WindowPreferences.loadOpacity(from: defaults), 0.2)

        XCTAssertEqual(WindowPreferences.saveOpacity(1.9, to: defaults), 1.0)
        XCTAssertEqual(WindowPreferences.loadOpacity(from: defaults), 1.0)

        XCTAssertEqual(WindowPreferences.saveOpacity(.nan, to: defaults), 1.0)
        XCTAssertEqual(WindowPreferences.saveOpacity(0.72, to: defaults), 0.72)
        XCTAssertEqual(WindowPreferences.loadOpacity(from: defaults), 0.72, accuracy: 0.0001)

        WindowPreferences.savePinned(false, to: defaults)
        XCTAssertFalse(WindowPreferences.loadPinned(from: defaults))
    }

    // MARK: - MarkdownExporter

    func testMarkdownExporterFormatsConversation() {
        let fixedDate = Date(timeIntervalSince1970: 1_700_000_000)
        let messages = [
            ChatMessage(role: "user", content: "What is Big-O of binary search?"),
            ChatMessage(role: "assistant", content: "O(log n) time and O(1) iterative space.")
        ]
        let md = MarkdownExporter.format(messages: messages, model: "llama3.2:3b", date: fixedDate)
        XCTAssertTrue(md.contains("# Ghostbar Conversation"))
        XCTAssertTrue(md.contains("- **Model:** llama3.2:3b"))
        XCTAssertTrue(md.contains("## You"))
        XCTAssertTrue(md.contains("What is Big-O of binary search?"))
        XCTAssertTrue(md.contains("## Assistant (llama3.2:3b)"))
        XCTAssertTrue(md.contains("O(log n) time and O(1) iterative space."))

        let filename = MarkdownExporter.suggestedFilename(date: fixedDate)
        XCTAssertTrue(filename.hasPrefix("ghostbar-chat-"))
        XCTAssertTrue(filename.hasSuffix(".md"))
    }

    func testMarkdownExporterEmptyMessagesAndBlankModel() {
        let md = MarkdownExporter.format(messages: [], model: "   ")
        XCTAssertTrue(md.contains("- **Model:** Unknown"))
        XCTAssertTrue(md.contains("_No messages._"))
    }

    // MARK: - JSBridge

    func testJSBridgeStringLiteralEscaping() {
        let tricky = "he's \"quoted\" `code` ${x}\nline2\\end\u{2028}sep"
        let literal = JSBridge.stringLiteral(tricky)
        XCTAssertTrue(literal.hasPrefix("\""))
        XCTAssertTrue(literal.hasSuffix("\""))
        XCTAssertTrue(literal.contains("\\n"))
        XCTAssertTrue(literal.contains("\\\""))
        XCTAssertTrue(literal.contains("\\\\"))
        XCTAssertFalse(literal.contains("\u{2028}"))

        let decoded = try? JSONSerialization.jsonObject(with: Data("[\(literal)]".utf8)) as? [String]
        XCTAssertEqual(decoded?.first, tricky)
    }

    // MARK: - StreamParsers

    func testOllamaStreamParser() {
        let p = OllamaStreamParser()
        XCTAssertEqual(p.token(from: #"{"message":{"content":"hello"}}"#), "hello")
        XCTAssertEqual(p.token(from: "{\"response\":\"world\"}\r"), "world")
        XCTAssertNil(p.token(from: "not json"))
    }

    func testOpenAIStreamParser() {
        let p = OpenAIStreamParser()
        XCTAssertEqual(
            p.token(from: "data: {\"choices\":[{\"delta\":{\"content\":\"hi\"}}]}\r"),
            "hi"
        )
        XCTAssertEqual(
            p.token(from: "data: {\"choices\":[{\"delta\":{\"content\":\"\",\"reasoning_content\":\"think\"}}]}"),
            "think"
        )
        XCTAssertNil(p.token(from: "data: [DONE]"))
        XCTAssertNil(p.token(from: ""))
    }

    func testAnthropicStreamParser() {
        let p = AnthropicStreamParser()
        XCTAssertEqual(
            p.token(from: "data: {\"type\":\"content_block_delta\",\"delta\":{\"type\":\"text_delta\",\"text\":\"yo\"}}\r"),
            "yo"
        )
        XCTAssertNil(p.token(from: "data: {\"type\":\"message_start\"}"))
    }
}
