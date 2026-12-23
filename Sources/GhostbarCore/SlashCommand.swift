import Foundation

public struct SlashCommandDescriptor: Equatable, Codable {
    public let name: String
    public let usage: String
    public let summary: String
    public let category: String

    public init(name: String, usage: String, summary: String, category: String) {
        self.name = name
        self.usage = usage
        self.summary = summary
        self.category = category
    }
}

public enum SlashCommandResult: Equatable {
    case notACommand
    case clear
    case export
    case setOpacity(Double)
    case togglePin
    case help
    case sendPrompt(String)
    case error(String)
}

public enum SlashCommand {
    public static let catalog: [SlashCommandDescriptor] = [
        SlashCommandDescriptor(
            name: "/clear",
            usage: "/clear",
            summary: "Clear conversation and reset context (⌘K)",
            category: "action"
        ),
        SlashCommandDescriptor(
            name: "/export",
            usage: "/export",
            summary: "Save conversation as a Markdown file",
            category: "action"
        ),
        SlashCommandDescriptor(
            name: "/opacity",
            usage: "/opacity <20-100>",
            summary: "Set stealth window opacity percentage",
            category: "action"
        ),
        SlashCommandDescriptor(
            name: "/pin",
            usage: "/pin",
            summary: "Toggle always-on-top floating mode",
            category: "action"
        ),
        SlashCommandDescriptor(
            name: "/help",
            usage: "/help",
            summary: "Show available commands and shortcuts",
            category: "action"
        ),
        SlashCommandDescriptor(
            name: "/hint",
            usage: "/hint [problem]",
            summary: "Give a progressive hint without spoiling the full solution",
            category: "prompt"
        ),
        SlashCommandDescriptor(
            name: "/complexity",
            usage: "/complexity [code]",
            summary: "Analyze time and space complexity with a short explanation",
            category: "prompt"
        ),
        SlashCommandDescriptor(
            name: "/review",
            usage: "/review [code]",
            summary: "Find bugs, edge cases, and cleaner approaches",
            category: "prompt"
        ),
        SlashCommandDescriptor(
            name: "/explain",
            usage: "/explain [topic or code]",
            summary: "Explain clearly and step by step",
            category: "prompt"
        ),
        SlashCommandDescriptor(
            name: "/concise",
            usage: "/concise [question]",
            summary: "Answer in at most 3 tight bullet points",
            category: "prompt"
        ),
        SlashCommandDescriptor(
            name: "/summarize",
            usage: "/summarize [text]",
            summary: "Summarize key takeaways concisely",
            category: "prompt"
        )
    ]

    public static func suggestions(for input: String) -> [SlashCommandDescriptor] {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("/") else { return [] }
        // Only suggest while typing the command token itself.
        if trimmed.contains(where: { $0.isWhitespace }) { return [] }
        let query = trimmed.lowercased()
        if query == "/" { return catalog }
        return catalog.filter { $0.name.hasPrefix(query) }
    }

    public static func parse(_ input: String) -> SlashCommandResult {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("/") else { return .notACommand }

        let parts = trimmed.split(maxSplits: 1, whereSeparator: { $0.isWhitespace })
        guard let rawCmd = parts.first else { return .notACommand }
        let cmd = rawCmd.lowercased()
        let arg = parts.count > 1 ? parts[1].trimmingCharacters(in: .whitespacesAndNewlines) : ""

        switch cmd {
        case "/clear", "/new":
            return .clear

        case "/export", "/save":
            return .export

        case "/pin":
            return .togglePin

        case "/help", "/?":
            return .help

        case "/opacity":
            guard !arg.isEmpty else {
                return .error("Usage: /opacity <20-100> (example: /opacity 65)")
            }
            let cleaned = arg.hasSuffix("%") ? String(arg.dropLast()).trimmingCharacters(in: .whitespaces) : arg
            guard let pct = Double(cleaned), pct.isFinite else {
                return .error("Invalid opacity \"\(arg)\". Enter a number from 20 to 100.")
            }
            let normalized = WindowPreferences.clampOpacity(pct / 100.0)
            return .setOpacity(normalized)

        case "/hint":
            return prompt(
                prefix: "Give me a concise, progressive hint without revealing the complete solution:",
                arg: arg,
                screenshotFallback: "Look at the attached screenshot and give me a concise, progressive hint without revealing the complete solution."
            )

        case "/complexity":
            return prompt(
                prefix: "Analyze the time and space complexity (Big-O) with a concise explanation and note any possible optimization:",
                arg: arg,
                screenshotFallback: "Analyze the time and space complexity (Big-O) of the code in this screenshot with a concise explanation."
            )

        case "/review":
            return prompt(
                prefix: "Review this carefully for bugs, edge cases, and practical improvements:",
                arg: arg,
                screenshotFallback: "Review the code in this screenshot for bugs, edge cases, and practical improvements."
            )

        case "/explain":
            return prompt(
                prefix: "Explain this clearly and concisely step by step:",
                arg: arg,
                screenshotFallback: "Explain what is shown in this screenshot clearly and concisely step by step."
            )

        case "/concise":
            return prompt(
                prefix: "Answer in at most 3 short bullet points with no filler:",
                arg: arg,
                screenshotFallback: "Summarize the answer to what is shown in this screenshot in at most 3 short bullet points."
            )

        case "/summarize":
            return prompt(
                prefix: "Summarize the key takeaways concisely:",
                arg: arg,
                screenshotFallback: "Summarize the key takeaways from this screenshot concisely."
            )

        default:
            return .error("Unknown command \"\(cmd)\". Type /help to see available commands.")
        }
    }

    public static func helpMarkdown() -> String {
        var lines = ["### Slash Commands", ""]
        for item in catalog {
            lines.append("- `\(item.usage)` — \(item.summary)")
        }
        lines.append("")
        lines.append("### Shortcuts")
        lines.append("")
        lines.append("- `⌘K` — Clear conversation")
        lines.append("- `↑ / ↓ / Tab` — Navigate slash command suggestions")
        return lines.joined(separator: "\n")
    }

    private static func prompt(prefix: String, arg: String, screenshotFallback: String) -> SlashCommandResult {
        if arg.isEmpty {
            return .sendPrompt(screenshotFallback)
        }
        return .sendPrompt("\(prefix)\n\n\(arg)")
    }
}
