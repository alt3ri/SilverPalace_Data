local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Level = require(Match3ModulePath .. "Data/Match3GemFeedbackDemoLevel")
local Match3OfficialSpineTests = {}

function Match3OfficialSpineTests.BuildNativeCase(Catalog)
  local Configuration = Match3ConfigLoader.Load({
    ProfileId = "OfficialSpine"
  })
  local Session = Match3Session.New(Match3Level, Catalog)
  local PreviousBoard = Session:Snapshot()
  local CommandResult = Session:Command({
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 1
  })
  if not CommandResult.ok then
    return Match3Failure.Reject(CommandResult.reason)
  end
  local NativeCase = {
    Resources = Match3Util.Copy({
      Resources = Configuration.Resources,
      Effects = Configuration.Effects,
      Input = Configuration.Input,
      Styles = Match3StyleResolver.BuildPreparationStyles(Configuration),
      VisualStates = Configuration.VisualStates,
      VisualStateBindings = Configuration.VisualStateBindings,
      ConfigDigest = Configuration.VersionDigest,
      AnchorTemplates = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation").Preparation(Configuration)
    }),
    Snapshot = Match3PresentationPlan.Build(PreviousBoard, nil, nil, Configuration, "OfficialSpine", 0),
    Batch = Match3PresentationPlan.Build(Session.board, PreviousBoard, CommandResult.trace, Configuration, "OfficialSpine", 1)
  }
  return NativeCase
end

function Match3OfficialSpineTests.Run(Catalog)
  local Configuration = Match3ConfigLoader.Load({
    ProfileId = "OfficialSpine"
  })
  local TechnicalConfiguration = Match3ConfigLoader.Load({ProfileId = "Technical"})
  local AnimalNames = {
    "Hippo",
    "Frog",
    "Bear",
    "Owl",
    "Fox",
    "Chicken"
  }
  local ColorNames = {
    "Blue",
    "Green",
    "Brown",
    "Purple",
    "Red",
    "Yellow"
  }
  for ColorId, AnimalName in ipairs(AnimalNames) do
    local Style = Configuration.GemStyles["Gem." .. ColorNames[ColorId]]
    Match3Harness.Eq(Style.Renderer, "UMG", "\229\174\152\230\150\185\231\154\174\232\130\164\228\189\191\231\148\168\230\177\160\229\140\150UMG")
    Match3Harness.Eq(Style.ResourceId, "Match3.Spine.Style." .. AnimalName, "\233\162\156\232\137\178\230\152\160\229\176\132\228\184\141\232\131\189\230\148\185\229\143\152")
    Match3Harness.Eq(Style.Widget.AnimationName, "", "\229\184\184\233\169\187\230\163\139\229\173\144\228\191\157\230\140\129\233\166\150\229\184\167")
    Match3Harness.Eq(Configuration.Effects[ColorNames[ColorId] .. "GemClear"].WidgetResourceId, "Match3.Spine.Clear." .. AnimalName, "\230\184\133\233\153\164\229\188\149\231\148\168\229\144\140\232\167\146\232\137\178\233\170\168\230\158\182")
    Match3Harness.Eq(TechnicalConfiguration.GemStyles["Gem." .. ColorNames[ColorId]].Renderer, "Sprite", "\230\138\128\230\156\175\231\154\174\232\130\164\228\184\141\232\131\189\232\162\171\229\174\152\230\150\185\232\166\134\231\155\150\230\177\161\230\159\147")
    local Node = Match3StyleResolver.Build({
      Entity = {
        id = ColorId,
        type = "Animal",
        color = ColorId,
        special = "LineH"
      },
      Row = 1,
      Column = ColorId,
      Slot = "content"
    }, Configuration, ColorId)
    Match3Harness.Eq(Node.label, "H", "\231\155\180\231\186\191\231\137\185\230\174\138\230\160\135\232\174\176\228\187\141\229\143\175\232\175\134\229\136\171")
  end
  local BirdNode = Match3StyleResolver.Build({
    Entity = {
      id = 100,
      type = "Animal",
      special = "Bird"
    },
    Row = 1,
    Column = 1,
    Slot = "content"
  }, Configuration, 100)
  Match3Harness.Eq(BirdNode.resource, "Match3.Spine.Style.MagicBird", "\230\151\160\232\137\178\233\173\148\229\138\155\233\184\159\233\128\137\230\139\169\231\139\172\231\171\139\233\170\168\230\158\182")
  Match3Harness.Eq(BirdNode.label, "", "\229\174\152\230\150\185\233\173\148\229\138\155\233\184\159\228\184\141\229\143\160\230\138\128\230\156\175O\230\160\135\231\173\190")
  local NativeCase = Match3OfficialSpineTests.BuildNativeCase(Catalog)
  local ClearCount = 0
  for _, Effect in ipairs(NativeCase.Batch.effects) do
    if 1 == Effect.resource:find("Match3.Spine.Clear.", 1, true) then
      ClearCount = ClearCount + 1
    end
  end
  Match3Harness.Eq(ClearCount, 6, "\231\156\159\229\174\158\231\186\181\229\144\145\231\129\171\231\174\173\230\146\173\230\148\190\229\133\173\229\143\170\231\139\172\231\171\139\229\138\168\231\137\169\231\154\132\230\184\133\233\153\164")
  local FirstSession = Match3Session.New(Match3Level, Catalog)
  local SecondSession = Match3Session.New(Match3Level, Catalog)
  local FirstPrevious = FirstSession:Snapshot()
  local SecondPrevious = SecondSession:Snapshot()
  local Command = {
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 1
  }
  local FirstResult = FirstSession:Command(Command)
  local SecondResult = SecondSession:Command(Command)
  Match3PresentationPlan.Build(FirstSession.board, FirstPrevious, FirstResult.trace, Configuration, "official", 1)
  Match3PresentationPlan.Build(SecondSession.board, SecondPrevious, SecondResult.trace, TechnicalConfiguration, "technical", 1)
  Match3Harness.Eq(FirstSession.board, SecondSession.board, "\231\154\174\232\130\164\228\184\141\230\182\136\232\128\151\231\142\169\230\179\149\233\154\143\230\156\186\227\128\129\228\184\141\230\148\185\229\143\152\229\145\189\228\187\164\231\187\147\230\158\156")
end

return Match3Failure.Expose(Match3OfficialSpineTests)
