import WebKit
import AVFoundation
import UniformTypeIdentifiers
import GhostbarCore

class WKWebViewWrapper: NSObject, WKScriptMessageHandler {
    let view: WKWebView
    let recorder = AudioRecorder()
    var isRecording = false
    var currentStreamSession: URLSession?
    var storedScreenshot: String? = nil

    init(frame: NSRect = .zero) {
        let config = WKWebViewConfiguration()
        let cc = WKUserContentController()
        config.userContentController = cc
        view = WKWebView(frame: frame, configuration: config)
        view.setValue(false, forKey: "drawsBackground")
        super.init()
        for name in [
            "sendMessage","loadModels","startRecording","stopRecording","stopStream",
            "checkWhisper","closeWindow","captureScreen","clearScreenshot","initModel",
            "openSettings","setOpacity","togglePin","exportChat","saveModel","runSlashCommand"
        ] {
            cc.add(self, name: name)
        }
        loadHTML()
        sendSavedModel()
    }

    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        switch message.name {
        case "sendMessage":
            guard let body = message.body as? [String: Any],
                  let messages = body["messages"] as? [[String: Any]],
                  let model = body["model"] as? String else { return }
            let useScreenshot = (body["screenshot"] as? NSNumber)?.boolValue == true
            let img = useScreenshot ? storedScreenshot : nil
            streamResponse(messages: messages, model: model, image: img)
        case "captureScreen":
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self = self else { return }
                if let b64 = captureScreenBase64() {
                    self.storedScreenshot = b64
                    DispatchQueue.main.async { self.view.evaluateJavaScript("onScreenshotCaptured()", completionHandler: nil) }
                } else {
                    DispatchQueue.main.async { self.view.evaluateJavaScript("onScreenshotError()", completionHandler: nil) }
                }
            }
        case "clearScreenshot":
            storedScreenshot = nil
        case "initModel":
            sendSavedModel()
            sendShortcut()
            sendCaptureShortcut()
            sendScreenshotPrompt()
            sendWindowState()
            sendSlashCommands()
        case "saveModel":
            if let body = message.body as? [String: Any],
               let model = body["model"] as? String, !model.isEmpty {
                UserDefaults.standard.set(model, forKey: "selectedModel")
            }
        case "setOpacity":
            if let body = message.body as? [String: Any],
               let value = (body["opacity"] as? NSNumber)?.doubleValue {
                applyOpacity(value, notify: false)
            }
        case "togglePin":
            togglePin()
        case "exportChat":
            guard let body = message.body as? [String: Any],
                  let rawMessages = body["messages"] as? [[String: Any]] else { return }
            let model = (body["model"] as? String) ?? ""
            let items = rawMessages.compactMap { dict -> ChatMessage? in
                guard let role = dict["role"] as? String,
                      let content = dict["content"] as? String else { return nil }
                return ChatMessage(role: role, content: content)
            }
            DispatchQueue.main.async { [weak self] in
                self?.exportConversation(messages: items, model: model)
            }
        case "runSlashCommand":
            guard let body = message.body as? [String: Any],
                  let input = body["input"] as? String else { return }
            handleSlashCommand(input)
        case "loadModels":   fetchModels()
        case "checkWhisper": checkWhisperInstall()
        case "startRecording":
            guard !isRecording else { return }
            requestMicAndRecord()
        case "closeWindow":
            DispatchQueue.main.async { self.view.window?.orderOut(nil) }
        case "openSettings":
            DispatchQueue.main.async {
                (NSApp.delegate as? AppDelegate)?.configureBackend()
            }
        case "stopStream":
            currentStreamSession?.invalidateAndCancel()
            currentStreamSession = nil
            DispatchQueue.main.async { self.view.evaluateJavaScript("endStream()", completionHandler: nil) }
        case "stopRecording":
            guard isRecording else { return }
            isRecording = false
            recorder.onDone = { [weak self] url in
                guard let self = self, let url = url else {
                    DispatchQueue.main.async { self?.view.evaluateJavaScript("onTranscription(null)", completionHandler: nil) }
                    return
                }
                DispatchQueue.main.async { self.view.evaluateJavaScript("onTranscribing()", completionHandler: nil) }
                transcribe(audioURL: url) { [weak self] text in
                    DispatchQueue.main.async {
                        if let t = text {
                            self?.view.evaluateJavaScript("onTranscription(\(JSBridge.stringLiteral(t)))", completionHandler: nil)
                        } else {
                            self?.view.evaluateJavaScript("onTranscription(null)", completionHandler: nil)
                        }
                    }
                }
            }
            recorder.stop()
        default: break
        }
    }

    private func handleSlashCommand(_ input: String) {
        switch SlashCommand.parse(input) {
        case .notACommand:
            break
        case .clear:
            storedScreenshot = nil
            DispatchQueue.main.async {
                self.view.evaluateJavaScript("onClearChat()", completionHandler: nil)
            }
        case .export:
            DispatchQueue.main.async {
                self.view.evaluateJavaScript("triggerExport()", completionHandler: nil)
            }
        case .setOpacity(let opacity):
            applyOpacity(opacity, notify: true)
        case .togglePin:
            togglePin(notifyMessage: true)
        case .help:
            let md = SlashCommand.helpMarkdown()
            DispatchQueue.main.async {
                self.view.evaluateJavaScript("onInfoMarkdown(\(JSBridge.stringLiteral(md)), 'commands')", completionHandler: nil)
            }
        case .sendPrompt(let expanded):
            DispatchQueue.main.async {
                self.view.evaluateJavaScript("sendText(\(JSBridge.stringLiteral(expanded)))", completionHandler: nil)
            }
        case .error(let msg):
            DispatchQueue.main.async {
                self.view.evaluateJavaScript("onCommandError(\(JSBridge.stringLiteral(msg)))", completionHandler: nil)
            }
        }
    }

    private func applyOpacity(_ opacity: Double, notify: Bool) {
        let clamped: Double
        if let chatWin = (NSApp.delegate as? AppDelegate)?.chatWindow {
            clamped = chatWin.setOpacity(opacity)
        } else {
            clamped = WindowPreferences.saveOpacity(opacity)
            view.window?.alphaValue = CGFloat(clamped)
        }
        let pct = Int((clamped * 100).rounded())
        DispatchQueue.main.async {
            self.view.evaluateJavaScript("setOpacityUI(\(pct))", completionHandler: nil)
            if notify {
                self.view.evaluateJavaScript("showToast('Opacity: \(pct)%')", completionHandler: nil)
            }
        }
    }

    private func togglePin(notifyMessage: Bool = false) {
        let pinned: Bool
        if let chatWin = (NSApp.delegate as? AppDelegate)?.chatWindow {
            pinned = chatWin.togglePinned()
        } else {
            pinned = !WindowPreferences.loadPinned()
            WindowPreferences.savePinned(pinned)
            view.window?.level = pinned ? .floating : .normal
        }
        DispatchQueue.main.async {
            self.view.evaluateJavaScript("setPinUI(\(pinned))", completionHandler: nil)
            if notifyMessage {
                let label = pinned ? "Always-on-top: ON" : "Always-on-top: OFF"
                self.view.evaluateJavaScript("showToast(\(JSBridge.stringLiteral(label)))", completionHandler: nil)
            }
        }
    }

    private func exportConversation(messages: [ChatMessage], model: String) {
        guard !messages.isEmpty else {
            view.evaluateJavaScript("showToast('Nothing to export yet')", completionHandler: nil)
            return
        }
        let markdown = MarkdownExporter.format(messages: messages, model: model)
        let panel = NSSavePanel()
        panel.sharingType = .none
        panel.title = "Export Conversation"
        panel.nameFieldStringValue = MarkdownExporter.suggestedFilename()
        panel.allowedContentTypes = [.init(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try markdown.write(to: url, atomically: true, encoding: .utf8)
            let msg = "Saved \(url.lastPathComponent)"
            view.evaluateJavaScript("showToast(\(JSBridge.stringLiteral(msg)))", completionHandler: nil)
        } catch {
            let msg = "Export failed: \(error.localizedDescription)"
            view.evaluateJavaScript("onCommandError(\(JSBridge.stringLiteral(msg)))", completionHandler: nil)
        }
    }

    func requestMicAndRecord() {
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized: startRecording()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .audio) { [weak self] granted in
                if granted { DispatchQueue.main.async { self?.startRecording() } }
                else { DispatchQueue.main.async {
                    self?.view.evaluateJavaScript("onMicError('Microphone permission denied.')", completionHandler: nil)
                }}
            }
        default:
            view.evaluateJavaScript("onMicError('Microphone denied. Enable in System Settings > Privacy > Microphone.')", completionHandler: nil)
        }
    }

    func startRecording() {
        isRecording = true
        recorder.start()
        view.evaluateJavaScript("onRecordingStarted()", completionHandler: nil)
    }

    func checkWhisperInstall() {
        let hasBin   = findWhisperBin() != nil
        let hasModel = findWhisperModel() != nil
        view.evaluateJavaScript("onWhisperStatus(\(hasBin),\(hasModel))", completionHandler: nil)
    }

    func sendSavedModel() {
        if let saved = UserDefaults.standard.string(forKey: "selectedModel") {
            view.evaluateJavaScript("setSavedModel(\(JSBridge.stringLiteral(saved)))", completionHandler: nil)
        }
    }

    func sendWindowState() {
        let pct = Int((WindowPreferences.loadOpacity() * 100).rounded())
        let pinned = WindowPreferences.loadPinned()
        view.evaluateJavaScript("setOpacityUI(\(pct)); setPinUI(\(pinned));", completionHandler: nil)
    }

    func sendSlashCommands() {
        let json = JSBridge.jsonLiteral(SlashCommand.catalog)
        view.evaluateJavaScript("setSlashCommands(\(json))", completionHandler: nil)
    }

    func sendShortcut() {
        view.evaluateJavaScript("setShortcut(\(RecordingShortcut.current.jsJSON))", completionHandler: nil)
    }

    func sendCaptureShortcut() {
        view.evaluateJavaScript("setCaptureShortcut(\(RecordingShortcut.capture.jsJSON))", completionHandler: nil)
    }

    func sendScreenshotPrompt() {
        let prompt = UserDefaults.standard.string(forKey: "screenshotPrompt") ?? ""
        if prompt.isEmpty {
            view.evaluateJavaScript("setScreenshotPrompt(null)", completionHandler: nil)
        } else {
            view.evaluateJavaScript("setScreenshotPrompt(\(JSBridge.stringLiteral(prompt)))", completionHandler: nil)
        }
    }

    func fetchModels() {
        let cfg = BackendConfig.current
        switch cfg.type {
        case .ollama:      fetchOllamaModels(cfg: cfg)
        case .openai:      fetchOpenAIModels(cfg: cfg)
        case .anthropic:   fetchAnthropicModels(cfg: cfg)
        case .openrouter:  fetchOpenAIModels(cfg: cfg)
        }
    }

    func fetchOllamaModels(cfg: BackendConfig) {
        guard let url = URL(string: "\(cfg.url)/api/tags") else { return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let models = json["models"] as? [[String: Any]] else { return }
            let names = models.compactMap { $0["name"] as? String }
            DispatchQueue.main.async {
                self.view.evaluateJavaScript("receiveModels(\(jsonString(names)),'ollama')", completionHandler: nil)
            }
        }.resume()
    }

    func fetchAnthropicModels(cfg: BackendConfig) {
        let base = cfg.url.isEmpty ? "https://api.anthropic.com/v1" : cfg.url
        guard let url = URL(string: "\(base)/models") else { return }
        var req = URLRequest(url: url)
        req.setValue(cfg.apiKey, forHTTPHeaderField: "x-api-key")
        req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let models = json["data"] as? [[String: Any]] else { return }
            let names = models.compactMap { $0["id"] as? String }.sorted()
            DispatchQueue.main.async {
                self.view.evaluateJavaScript("receiveModels(\(jsonString(names)),'openai')", completionHandler: nil)
            }
        }.resume()
    }

    func fetchOpenAIModels(cfg: BackendConfig) {
        guard let url = URL(string: "\(cfg.url)/models") else { return }
        var req = URLRequest(url: url)
        if !cfg.apiKey.isEmpty { req.setValue("Bearer \(cfg.apiKey)", forHTTPHeaderField: "Authorization") }
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let models = json["data"] as? [[String: Any]] else { return }
            let names = models.compactMap { $0["id"] as? String }.sorted()
            DispatchQueue.main.async {
                self.view.evaluateJavaScript("receiveModels(\(jsonString(names)),'openai')", completionHandler: nil)
            }
        }.resume()
    }

    func streamResponse(messages: [[String: Any]], model: String, image: String? = nil) {
        let cfg = BackendConfig.current
        var msgs = messages
        if let sp = UserDefaults.standard.string(forKey: "systemPrompt"), !sp.isEmpty {
            msgs.insert(["role": "system", "content": sp], at: 0)
        }
        switch cfg.type {
        case .ollama:     streamOllama(messages: msgs, model: model, cfg: cfg, image: image)
        case .openai:     streamOpenAI(messages: msgs, model: model, cfg: cfg, image: image)
        case .anthropic:  streamAnthropic(messages: msgs, model: model, cfg: cfg, image: image)
        case .openrouter: streamOpenAI(messages: msgs, model: model, cfg: cfg, image: image)
        }
    }

    func streamOllama(messages: [[String: Any]], model: String, cfg: BackendConfig, image: String? = nil) {
        guard let url = URL(string: "\(cfg.url)/api/chat") else { return }
        var msgs = messages
        if let img = image, !msgs.isEmpty {
            var last = msgs[msgs.count - 1]
            last["images"] = [img]
            msgs[msgs.count - 1] = last
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONSerialization.data(withJSONObject: ["model": model, "messages": msgs, "stream": true])
        startStream(req: req, parser: OllamaStreamParser())
    }

    func streamOpenAI(messages: [[String: Any]], model: String, cfg: BackendConfig, image: String? = nil) {
        guard let url = URL(string: "\(cfg.url)/chat/completions") else { return }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if !cfg.apiKey.isEmpty { req.setValue("Bearer \(cfg.apiKey)", forHTTPHeaderField: "Authorization") }
        var msgs = messages
        if let img = image, !msgs.isEmpty {
            var last = msgs[msgs.count - 1]
            if let text = last["content"] as? String {
                last["content"] = [
                    ["type": "text", "text": text],
                    ["type": "image_url", "image_url": ["url": "data:image/png;base64,\(img)"]]
                ]
                msgs[msgs.count - 1] = last
            }
        }
        req.httpBody = try? JSONSerialization.data(withJSONObject: ["model": model, "stream": true, "messages": msgs])
        startStream(req: req, parser: OpenAIStreamParser())
    }

    func streamAnthropic(messages: [[String: Any]], model: String, cfg: BackendConfig, image: String? = nil) {
        let base = cfg.url.isEmpty ? "https://api.anthropic.com/v1" : cfg.url
        guard let url = URL(string: "\(base)/messages") else { return }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(cfg.apiKey, forHTTPHeaderField: "x-api-key")
        req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        var userMsgs = messages.filter { ($0["role"] as? String) != "system" }
        let systemText = messages.first(where: { ($0["role"] as? String) == "system" })?["content"] as? String

        if let img = image, !userMsgs.isEmpty {
            var last = userMsgs[userMsgs.count - 1]
            if let text = last["content"] as? String {
                last["content"] = [
                    ["type": "text", "text": text],
                    ["type": "image", "source": ["type": "base64", "media_type": "image/png", "data": img]]
                ]
                userMsgs[userMsgs.count - 1] = last
            }
        }

        var body: [String: Any] = ["model": model, "max_tokens": 8096, "stream": true, "messages": userMsgs]
        if let sys = systemText, !sys.isEmpty { body["system"] = sys }
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        startStream(req: req, parser: AnthropicStreamParser())
    }

    func startStream(req: URLRequest, parser: StreamParser) {
        currentStreamSession?.invalidateAndCancel()
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30  // 30s of silence = hang, abort
        let delegate = StreamDelegate(webView: view, parser: parser)
        let session = URLSession(configuration: config, delegate: delegate, delegateQueue: nil)
        currentStreamSession = session
        session.dataTask(with: req).resume()
    }

    func loadHTML() { view.loadHTMLString(chatHTML(), baseURL: nil) }
}
