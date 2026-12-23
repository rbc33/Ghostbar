import Foundation

public struct ChatMessage: Equatable, Codable {
    public let role: String
    public let content: String

    public init(role: String, content: String) {
        self.role = role
        self.content = content
    }
}

public enum MarkdownExporter {
    public static func format(
        messages: [ChatMessage],
        model: String,
        date: Date = Date()
    ) -> String {
        let modelLabel = model.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayModel = modelLabel.isEmpty ? "Unknown" : modelLabel

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        let timestamp = formatter.string(from: date)

        var lines: [String] = [
            "# Ghostbar Conversation",
            "",
            "- **Model:** \(displayModel)",
            "- **Exported:** \(timestamp)",
            "",
            "---",
            ""
        ]

        if messages.isEmpty {
            lines.append("_No messages._")
            return lines.joined(separator: "\n")
        }

        for (index, msg) in messages.enumerated() {
            let heading: String
            switch msg.role.lowercased() {
            case "user":
                heading = "You"
            case "assistant":
                heading = "Assistant (\(displayModel))"
            case "system":
                heading = "System"
            default:
                heading = msg.role.capitalized
            }

            lines.append("## \(heading)")
            lines.append("")
            lines.append(msg.content)
            if index < messages.count - 1 {
                lines.append("")
            }
        }

        return lines.joined(separator: "\n") + "\n"
    }

    public static func suggestedFilename(date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd-HHmmss"
        return "ghostbar-chat-\(formatter.string(from: date)).md"
    }
}
