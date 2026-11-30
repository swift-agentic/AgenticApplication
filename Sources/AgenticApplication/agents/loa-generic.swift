import Agentic
import AgenticGeneral
import AgenticLoa

/// Generic in Loa mode: the same capabilities and approvals, reached by writing Loa
/// programs instead of calling tools one at a time. Its instructions are General's
/// without capability discovery and clarification, which the Loa language and catalog
/// replace (`ask(…)` asks the owner).
@Agent
enum LoaGeneric: AgentFork {
    typealias Base = General.Agents.GeneralPurpose

    static let fork = AgentDerivation(
        instructions: .replacing([
            .instruction(General.Instructions.Objective.definition),
            .instruction(General.Instructions.ContextFirst.definition),
            .instruction(General.Instructions.EvidenceDiscipline.definition),
        ]),
        available: .domains(PrimaryApplication.installedDomains),
        exposure: .loa
    )
}
