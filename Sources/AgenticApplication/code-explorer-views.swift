import AgenticBlueprint
import AgenticPresentation
import Blueprint
import BlueprintTerminal
import BlueprintViews
import Foundation
import Surface

/// A code neighbourhood attachment (from `code_tool_expand`) opens as the
/// explorer `blueprint explore` draws, rooted at that symbol, over the index
/// the tool call just built.
struct CodeExplorerViews: AgenticInteractiveViewProviding {
    func view(for structured: AgenticConversationStructured) -> (any AgenticInteractiveView)? {
        guard case .document(let document) = structured.content,
              let anchor = BlueprintViews.anchor(of: document),
              let index = Code.Runtime.cachedIndex(root: anchor.root),
              let focus = index.symbol(key: anchor.focus)
        else { return nil }
        return CodeExplorerView(
            ExploreSession(index: index, root: focus.id, direction: anchor.incoming ? .incoming : .outgoing)
        )
    }
}

/// One open explorer; used from the interface's thread, locked for Sendable.
final class CodeExplorerView: AgenticInteractiveView, @unchecked Sendable {
    private let lock = NSLock()
    private var session: ExploreSession

    init(_ session: ExploreSession) {
        self.session = session
    }

    func lines(rows: Int, columns: Int) -> [String] {
        lock.withLock { session.lines(rows: rows, columns: columns) }
    }

    func handle(_ key: SurfaceInput.Key) -> AgenticInteractiveOutcome {
        lock.withLock {
            switch session.handle(key) {
            case .handled: .handled
            case .ignored: .ignored
            case .close: .close
            }
        }
    }
}
