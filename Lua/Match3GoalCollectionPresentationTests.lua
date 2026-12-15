local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3HUDPresentation = require(Match3ModulePath .. "Presentation/Match3HUDPresentation")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3GoalCollectionPresentationTests = {}

local function Flights(Packet)
  local Result = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.targetAnchor then
      Result[#Result + 1] = Effect
    end
  end
  return Result
end

local function GoalBoard()
  local Board = Match3Harness.Board(1, 1, {
    {
      content = {type = "Snow", hp = 2}
    }
  })
  Board.goals = {
    {
      definition = {
        kind = "LayerClear",
        type = "Snow",
        count = 9
      },
      progress = 0
    },
    {
      definition = {
        kind = "EntityClear",
        type = "Snow",
        count = 1
      },
      progress = 0
    }
  }
  return Board
end

function Match3GoalCollectionPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Session = Match3Session.New(require(Match3ModulePath .. "Data/Match3HUDDemoLevel"), Catalog)
  local Before = Session:Snapshot()
  local Command = {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local UntracedBoard, UntracedResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not UntracedResult.ok or not not UntracedResult.trace then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(UntracedBoard, Session.board, "\229\188\128\229\144\175\231\155\174\230\160\135\230\157\165\230\186\144\232\174\176\229\189\149\228\184\141\232\131\189\230\148\185\229\143\152\230\157\131\229\168\129\231\138\182\230\128\129/\228\186\139\228\187\182/\233\154\143\230\156\186")
  local DemoConfig = Match3ConfigLoader.Load({
    LevelOverrides = Session.board.level.presentationOverrides
  })
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, DemoConfig, "goals", 1)
  local FlightList = Flights(Packet)
  if 6 ~= #FlightList then
    return Match3Failure.Reject("\228\184\137\229\143\170\229\138\168\231\137\169\229\144\140\230\151\182\230\187\161\232\182\179\228\184\164\228\184\170\229\138\168\231\137\169\231\155\174\230\160\135\239\188\155\229\136\134\230\149\176\231\155\174\230\160\135\228\184\141\232\131\189\228\188\170\233\128\160\233\163\158\232\161\140")
  end
  local Arrivals = {}
  for _, Flight in ipairs(FlightList) do
    if Flight.targetAnchor ~= "HUD.Goal.1" and Flight.targetAnchor ~= "HUD.Goal.2" then
      return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Flight.duration ~= 0.65 or Flight.layer ~= "ScreenEffects" then
      return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Arrivals[Flight.targetAnchor] = math.max(Arrivals[Flight.targetAnchor] or 0, Flight.delay + Flight.duration)
  end
  for TargetId, Arrival in pairs(Arrivals) do
    if 0 ~= Match3HUDPresentation.Sample(Packet, TargetId, "number", 0) then
      return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 3 ~= Match3HUDPresentation.Sample(Packet, TargetId, "number", Arrival) then
      return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (Arrival <= Packet.duration) then
      return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3HUDPresentation.Sample(Packet, "HUD.Goal.3", "number", Packet.duration) ~= Session.board.score then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local NoDecorations = Match3Util.Copy(DemoConfig)
  NoDecorations.Effects.GoalCollect.bEnabled = false
  local Plain = Match3PresentationPlan.Build(Session.board, Before, Result.trace, NoDecorations, "plain", 1)
  if 0 ~= #Flights(Plain) then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Plain.textTracks, Packet.textTracks, "\229\133\179\233\151\173\232\163\133\233\165\176\228\184\141\230\148\185\229\143\152\231\155\174\230\160\135\230\149\176\229\173\151/\229\136\176\232\190\190\232\138\130\229\165\143")
  NoDecorations.DecorationDensity = 0
  NoDecorations.Effects.GoalCollect.bEnabled = true
  if 0 ~= #Flights(Match3PresentationPlan.Build(Session.board, Before, Result.trace, NoDecorations, "budget", 1)) then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SnowBoard = GoalBoard()
  local SnowAfter, First = Match3CommandExecutor.Execute(SnowBoard, {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }, Catalog)
  if not First.ok then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local FirstPacket = Match3PresentationPlan.Build(SnowAfter, SnowBoard, First.trace, Config, "snow", 1)
  if 1 ~= #Flights(FirstPacket) or Flights(FirstPacket)[1].targetAnchor ~= "HUD.Goal.1" then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= SnowAfter.goals[1].progress or 0 ~= SnowAfter.goals[2].progress then
    return Match3Failure.Reject("\230\156\170\231\167\187\233\153\164\233\155\170\229\157\151\228\184\141\231\187\159\232\174\161\230\149\180\229\157\151")
  end
  local Final, Second = Match3CommandExecutor.Execute(SnowAfter, {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 1
  }, Catalog)
  if not Second.ok then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local SecondPacket = Match3PresentationPlan.Build(Final, SnowAfter, Second.trace, Config, "snow", 2)
  if 2 ~= #Flights(SecondPacket) then
    return Match3Failure.Reject("\230\156\128\229\144\142\228\184\128\229\177\130\229\136\134\229\136\171\230\187\161\232\182\179\229\177\130\230\149\176/\230\149\180\229\157\151\231\155\174\230\160\135\239\188\140\229\144\132\230\156\137\231\156\159\229\174\158\230\157\165\230\186\144")
  end
  if 2 ~= Match3HUDPresentation.Sample(SecondPacket, "HUD.Goal.1", "number", SecondPacket.duration) then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Match3HUDPresentation.Sample(SecondPacket, "HUD.Goal.2", "number", SecondPacket.duration) then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local CreditBoard = GoalBoard()
  CreditBoard.goals = {
    {
      definition = {
        kind = "EntityClear",
        type = "Snow",
        count = 1
      },
      progress = 0
    }
  }
  local CreditBefore = Match3Util.Copy(CreditBoard)
  Match3ResolveTrace.Begin(CreditBoard, {kind = "test"})
  Match3GoalTracker.Emit(CreditBoard, Catalog, {
    kind = "credited",
    type = "Snow",
    amount = 3
  })
  local CreditTrace = Match3ResolveTrace.Finish(CreditBoard, true)
  local CreditPacket = Match3PresentationPlan.Build(CreditBoard, CreditBefore, CreditTrace, Config, "credit", 1)
  if 0 ~= #Flights(CreditPacket) or 3 ~= CreditBoard.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Match3HUDPresentation.Sample(CreditPacket, "HUD.Goal.1", "number", CreditPacket.duration) then
    return Match3Failure.Reject("\230\152\190\231\164\186\229\176\129\233\161\182\228\184\141\231\175\161\230\148\185\230\157\131\229\168\129\232\182\133\233\162\157\232\191\155\229\186\166")
  end
  if CreditTrace.Records[#CreditTrace.Records].GoalProgress[1].SourceState ~= nil then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Static = Match3PresentationPlan.Build(Final, nil, nil, Config, "static", 0)
  if 0 ~= Static.duration or 0 ~= #Flights(Static) or 0 ~= #Static.textTracks then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local _, Failure = Match3CommandExecutor.Execute(SnowBoard, {
    kind = "item",
    item = "Hammer",
    r = 8,
    c = 8
  }, Catalog)
  if Failure.ok or not not Failure.trace then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Reordered = {
    initialHUD = {
      Score = 0,
      Moves = 10,
      Goals = {
        {
          definition = {
            kind = "AnimalCollect",
            count = 10
          },
          progress = 0
        }
      }
    },
    duration = 2,
    markers = {
      {
        time = 1,
        goalProgress = {
          index = 1,
          value = 3,
          delta = 1
        }
      },
      {
        time = 2,
        goalProgress = {
          index = 1,
          value = 2,
          delta = 2
        }
      }
    }
  }
  Match3HUDPresentation.Append(Reordered, Before, Config)
  if 0 ~= Match3HUDPresentation.Sample(Reordered, "HUD.Goal.1", "number", 0.999) then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Match3HUDPresentation.Sample(Reordered, "HUD.Goal.1", "number", 1) then
    return Match3Failure.Reject("\230\153\154\228\186\139\228\187\182\230\151\169\229\136\176\228\185\159\229\143\170\232\131\189\231\180\175\232\174\161\232\135\170\232\186\171delta")
  end
  if 3 ~= Match3HUDPresentation.Sample(Reordered, "HUD.Goal.1", "number", 2) then
    return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Overrides in ipairs({
    {GoalCollectEffectId = "Missing"},
    {
      GoalWidgetNames = {
        "Text_ScoreValue",
        "Goal2",
        "Goal3"
      }
    },
    {GoalFlyArcHeightCells = -1},
    {GoalFlyLabelWidgetName = "Bad Widget"}
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {
      LevelOverrides = {HUD = Overrides}
    }) then
      return Match3Failure.Reject("Tests/Match3GoalCollectionPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3Failure.Expose(Match3GoalCollectionPresentationTests)
