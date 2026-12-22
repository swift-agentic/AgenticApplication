// core lib
import Agentic
import AgenticPresentation
import Foundation
import Frame
import Milieu

// domains
import AgenticStandard
import AgenticSessions
import AgenticHarness
import AgenticMath
import AgenticBlueprint
import AgenticAssertions
import AgenticIntents
import AgenticLoa
import AgenticTasks
import AgenticIO
import AgenticSwift
import AgenticGit
import AgenticWeb
import AgenticAppleServices
import AgenticUniFi
import AgenticMedia
import AgenticAccounting
import AgenticPDF
import AgenticProcesses
import AgenticDevelopment
import AgenticGeneral
import AgenticBusiness
import AgenticScheduling
import AgenticMail
import AgenticFrame
import AgenticConfiguration
import AgenticContext
import AgenticSensitivity

// models
import AgenticModels

// model providers
import AgenticApple
import AgenticAWS
import AgenticOllama
import AgenticHYAI
import AgenticOpenAI
import AgenticAnthropic

// runtime
import AgenticRuntime
import AgenticHost
import AgenticInterfaces
import AgenticMediaApple

/// Gateways tried, in order, when HYAI is not configured. Apple's on-device
/// model is left out: it serves only when none of these can.
private let fallbackGateways: [AgentModelGatewayIdentifier] = [
    .hyai,
    "anthropic_messages",
    .aws_bedrock,
    "openai_responses",
    .ollama,
]

private let bedrockModel = "us.anthropic.claude-opus-4-6-v1"

private let bedrockProfile = BedrockModelProfiles.profile(
    identifier: "aws_bedrock:claude_opus_4.6",
    model: bedrockModel,
    modelID: KnownModel.anthropic.`claude_opus_4.6`,
    title: "Claude Opus 4.6",
    purposes: [
        .executor,
        .planner,
        .coder,
        .researcher,
        .reviewer,
    ],
    capabilities: [
        .text,
        .tool_use,
        .streaming,
        .structured_output,
        .reasoning,
    ],
    cost: .premium
)

/// The application every interface runs: the terminal (`agentic`) and the
/// macOS app install the same domains, agents, models and session services.
public struct PrimaryApplication:
    AgenticApplicationProviding,
    AgenticVoiceInputProviding,
    AgenticInteractiveViewsProviding,
    AgenticSessionServicesProviding,
    AgenticFrameModulesProviding
{
    /// Code neighbourhoods open as the code explorer in conversations.
    public static var interactiveViews: (any AgenticInteractiveViewProviding)? {
        CodeExplorerViews()
    }

    public static func services(for sessionID: String?) throws -> CapabilityServices {
        var services = try CapabilityServices().inserting(
            Scheduling.ConfigurationStore.apple()
        )
        // Mail grants live for one session, starting empty: mail_tool_request_access fills them.
        services = try services.inserting(Email.SessionAccess())
        // Code map indexes per package, reused until a source file changes.
        services = try services.inserting(AgenticBlueprint.Code.Runtime())
        // loa_program_run: goals as page files under the home's workspaces/, shared with
        // the CLI and the pane; runs of a goal build on each other across sessions.
        services = try services.inserting(
            LoaGoals(directory: AgentHomeLocator().resolveHome().layout.runtimeStorage.workspacesdir)
        )
        // frame_tool_check reads what this program decodes, not a stale file.
        services = try services.inserting(
            FrameLang.Modules(compiled: [FrameAgenticModule.module, ContextFrame.module, SensitivityFrame.module] + frameModules)
        )
        // The home's context/ files; `.always` entries reach every agent.
        services = try services.inserting(
            Context.Store(home: AgentHomeLocator().resolveHome())
        )
        // shell_run: plain invocations of `shell.programs` (settings.frame) are
        // bounded; every other command stays privileged. Unreadable settings
        // leave the list empty.
        services = try services.inserting(
            Shell.CommandPolicy(
                boundedPrograms: Set(
                    (try? AgentHomeLocator().resolveHome().settings().shell.programs) ?? []
                )
            )
        )
        // Sensitive values reach models and session records as handles; the
        // values stay in the vault domains/sensitivity.frame configures.
        let privacy = Privacy.session(sessionID)
        services = try services.inserting(privacy.guarding)
        if let lease = privacy.lease {
            services = try services.inserting(lease)
        }

        // standard_tool_check_environment_symbol reports which names the dev env file declares, never values.
        if let devEnv = EnvironmentExtractor.optional("DEV_ENV") {
            services = try services.inserting(
                EnvironmentSymbolSources([
                    .init(label: "$DEV_ENV", url: URL(fileURLWithPath: devEnv)),
                ])
            )
        }

        let address = EnvironmentExtractor.optional("UNIFI_GATEWAY") ?? "https://unifi.lan"

        if let gateway = URL(string: address) {
            let reader = try LocalFunc.unifi.reader(gateway: gateway)
            services = try services.inserting(
                AgenticUniFi.UniFi.Runtime(reader: reader)
            )
        }

        return services
    }

    public static let frameModules: [Frame.Module] = [
        SchedulingFrame.module,
    ]

    public static let frameExamples: [AgenticFrameExample] = [
        .init(
            name: "scheduling",
            path: "domains/\(SchedulingFrame.fileName)",
            summary: "Scheduling: participants, calendars, places and defaults.",
            text: SchedulingFrame.example
        ),
    ]

    /// Every domain the application installs. `Generic` has all of them
    /// available, so whatever the application can do, it can discover.
    public static let installedDomains: [any Domain.Type] = [
        Standard.self,
        Capabilities.self,
        Harness.self,
        Math.self,
        Assertions.self,
        Tasks.self,
        Intents.self,
        LoaLang.self,
        AgenticBlueprint.Code.self,
        Accounting.self,

        SystemIO.self,
        SwiftLang.self,
        Git.self,
        Web.self,
        AppleServices.self,
        AgenticUniFi.UniFi.self,
        Media.self,
        PDF.self,
        Shell.self,
        Sessions.self,
        General.self,
        Development.self,
        Business.self,
        Scheduling.self,
        Email.self,
        FrameLang.self,
        Context.self,
        Privacy.self,
    ]

    public static let voiceInputProvider: (any VoiceInputProvider)? = AppleVoiceInputProvider()

    public static let application = Agentic.application(
        "agentic",
        title: "Agentic",
        metadata: [
            "source": "agentic-cli",
        ]
    ) {
        for domain in installedDomains {
            install(domain)
        }

        install(Generic.self)
        install(LoaGeneric.self)
        install(Developer.self)

        launches {
            agent(
                Generic.self,
                title: "Generic"
            )
            agent(
                LoaGeneric.self,
                title: "Loa"
            )
            // agent(
            //     Developer.self,
            //     // Math.Agents.Mathematician.self,
            //     // Accounting.Agents.Analyst.self,
            //     title: "Developer"
            // )
        }

        // install(PrimaryDeveloper.self)

        // AgenticApplicationComponent.launches(
        //     [
        //         agent(
        //             PrimaryDeveloper.self,
        //             title: "Primary Agent"
        //         ),
        //     ]
        // )

        // install(
        //     CoreSkillProvider()
        // )

        // Agents declare a purpose; models are bound here, per purpose.
        // A purpose without a binding falls back to the default. Bindings
        // allow fallback along `fallbackGateways`, so a missing HYAI_API_KEY
        // routes to another configured provider instead of stopping the runtime.
        modelSelection(
            default: .init(
                preferredModelID: KnownModel.claude.latest.opus,
                gateways: fallbackGateways,
                allowsFallback: true
            ),
            purposes: [
                // Orchestrator, SwiftLang Planner: decomposition and acceptance.
                .planner: .init(
                    preferredModelID: KnownModel.claude.latest.opus,
                    gateways: fallbackGateways,
                    allowsFallback: true
                ),
                // Worker, SwiftLang Implementer and Renamer: bounded implementation.
                .coder: .init(
                    preferredModelID: KnownModel.claude.latest.sonnet,
                    gateways: fallbackGateways,
                    allowsFallback: true
                ),
                // Scout, SwiftLang Explorer: high-volume reading.
                .researcher: .init(
                    preferredModelID: KnownModel.claude.latest.sonnet,
                    gateways: fallbackGateways,
                    allowsFallback: true
                ),
                // Reviewers and SwiftLang Verifier: acceptance judgment; strong.
                .reviewer: .init(
                    preferredModelID: KnownModel.claude.latest.opus,
                    gateways: fallbackGateways,
                    allowsFallback: true
                ),
            ],
            precedence: .default
        )

        modelProvider(
            HYAIModelProvider()
        )

        modelProvider(
            // AppleFoundationModelProfileProvider()
            AppleFoundationModelProvider()
        )

        modelProvider(
            OllamaModelProvider()
        )

        modelProvider(
            BedrockModelProvider(
                profiles: [
                    bedrockProfile,
                ]
            )
        )

        modelProvider(
            OpenAIModelProvider()
        )

        modelProvider(
            AnthropicModelProvider()
        )
    }
}
