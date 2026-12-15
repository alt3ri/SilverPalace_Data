local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Scenario = require(Match3ModulePath .. "Tests/Match3InventoryScenario")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3HUDPresentation = require(Match3ModulePath .. "Presentation/Match3HUDPresentation")
local Match3InventoryPresentation = require(Match3ModulePath .. "Presentation/Match3InventoryPresentation")
local Match3HUDAnchorPreparation = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation")
local Match3InventoryPresentationTests = {}

local function RewardFlights(Packet)
  local Flights = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.targetAnchor and Effect.targetAnchor:match("^HUD%.Item%.") then
      Flights[#Flights + 1] = Effect
    end
  end
  return Flights
end

function Match3InventoryPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  for Kind, ExpectedCount in pairs({
    Normal = 2,
    SixItems = 6,
    Pair = 4,
    Moved = 2,
    Hidden = 1
  }) do
    local Level, Command = Match3Scenario.Build(Kind)
    local Session = Match3Session.New(Level, Catalog)
    local Before = Session:Snapshot()
    local Result = Session:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    local Authority, TraceDigest = Match3Util.Encode(Session.board), Match3Util.Encode(Result.trace)
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "Inventory." .. Kind, 1)
    local Flights = RewardFlights(Packet)
    if #Flights ~= ExpectedCount then
      return Match3Failure.Reject(Kind .. "\229\165\150\229\138\177\229\174\158\228\190\139\230\149\176\233\148\153\232\175\175")
    end
    local GiftId = Before.cells[12].content.id
    local ExitTime = 0
    for _, Node in ipairs(Packet.nodes) do
      if Node.entityId == GiftId then
        ExitTime = math.max(ExitTime, Node.death or 0)
      end
    end
    local ExpectedRow = "Moved" == Kind and 1.5 or 2.5
    for _, Flight in ipairs(Flights) do
      if Flight.layer ~= "ScreenEffects" or Flight.duration ~= Config.Inventory.FlightDurationSeconds then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Flight.position[2] ~= ExpectedRow then
        return Match3Failure.Reject("\228\186\164\230\141\162\229\144\142\231\154\132\231\164\188\231\155\146\229\191\133\233\161\187\229\156\168\231\156\159\229\174\158\232\144\189\231\130\185\229\143\145\229\165\150")
      end
      if not (Flight.delay >= ExitTime - 1.0E-6) or not (Flight.delay + Flight.duration <= Packet.duration) then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Flight.labelWidgetName ~= "Text_Label" or not Flight.label:find("+", 1, true) then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    for _, Binding in ipairs(Config.Inventory.ItemBindings) do
      local ItemId = Binding.ItemId
      if Match3HUDPresentation.Sample(Packet, "HUD.Item." .. ItemId, "number", Packet.duration) ~= (Session.board.items[ItemId] or 0) then
        return Match3Failure.Reject("\229\136\176\232\190\190\231\187\136\230\128\129\229\191\133\233\161\187\231\173\137\228\186\142\231\156\159\229\174\158\229\186\147\229\173\152\239\188\154" .. Kind .. "/" .. ItemId)
      end
    end
    local FirstArrival = Flights[1].delay + Flights[1].duration
    if "Hidden" ~= Kind then
      if 20 ~= Match3HUDPresentation.Sample(Packet, "HUD.Item.Hammer", "number", FirstArrival - 1.0E-4) then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local ExpectedHammer = "SixItems" == Kind and 23 or "Pair" == Kind and 25 or 22
      if Match3HUDPresentation.Sample(Packet, "HUD.Item.Hammer", "number", FirstArrival + 1.0E-4) ~= ExpectedHammer then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    else
      if Flights[1].targetAnchor ~= "HUD.Item.RocketH" then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 22 ~= Match3HUDPresentation.Sample(Packet, "HUD.Item.Hammer", "number", FirstArrival - 1.0E-4) then
        return Match3Failure.Reject("\233\154\144\232\151\143\230\167\189\229\143\170\230\140\137\231\156\159\229\174\158\229\165\150\229\138\177\230\155\180\230\150\176\239\188\140\228\184\141\229\144\145\228\184\141\229\143\175\232\167\129\230\142\167\228\187\182\233\163\158\232\161\140")
      end
    end
    if "Normal" == Kind then
      if 19 ~= Match3HUDPresentation.Sample(Packet, "HUD.Item.RocketH", "number", 0) then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 19 ~= Match3HUDPresentation.Sample(Packet, "HUD.Item.RocketH", "number", FirstArrival - 1.0E-4) then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 20 ~= Match3HUDPresentation.Sample(Packet, "HUD.Item.RocketH", "number", FirstArrival + 1.0E-4) then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      for _, Overrides in ipairs({
        {
          Effects = {
            GiftRewardFlight = {bEnabled = false}
          }
        },
        {
          Inventory = {RewardEffectId = ""}
        }
      }) do
        local Disabled = Match3ConfigLoader.Load({LevelOverrides = Overrides})
        local Plain = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Disabled, "Disabled", 1)
        if 0 ~= #RewardFlights(Plain) then
          return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        Match3Harness.Eq(Plain.textTracks, Packet.textTracks, "\229\133\179\233\151\173\232\163\133\233\165\176\228\184\141\230\148\185\229\143\152\229\186\147\229\173\152\229\136\176\232\190\190\232\138\130\229\165\143")
      end
      local ZeroBudget = Match3Util.Copy(Config)
      ZeroBudget.DecorationDensity = 0
      local Basic = Match3PresentationPlan.Build(Session.board, Before, Result.trace, ZeroBudget, "ZeroBudget", 1)
      if 0 ~= #Basic.effects then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local BasicExit = 0
      for _, Node in ipairs(Basic.nodes) do
        if Node.entityId == GiftId then
          BasicExit = math.max(BasicExit, Node.death or 0)
        end
      end
      local BasicArrival = BasicExit + Config.Inventory.FlightDurationSeconds
      if 20 ~= Match3HUDPresentation.Sample(Basic, "HUD.Item.Hammer", "number", BasicArrival - 1.0E-4) then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 22 ~= Match3HUDPresentation.Sample(Basic, "HUD.Item.Hammer", "number", BasicArrival + 1.0E-4) then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local Bindings = Match3Util.Copy(Config.Inventory.ItemBindings)
      Bindings[2].RewardEffectId = ""
      local PerItem = Match3ConfigLoader.Load({
        LevelOverrides = {
          Inventory = {ItemBindings = Bindings}
        }
      })
      if 1 ~= #RewardFlights(Match3PresentationPlan.Build(Session.board, Before, Result.trace, PerItem, "PerItem", 1)) then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local Replaced = Match3ConfigLoader.Load({
        LevelOverrides = {
          Inventory = {
            FlightDurationSeconds = 0.6,
            FlightArcHeightCells = 0,
            FlightEndScale = 0.6,
            LabelWidgetName = "",
            ItemBindings = Bindings
          },
          Effects = {
            GiftRewardFlight = {
              WidgetResourceId = "Match3.Effect.BombExplosion"
            }
          },
          Audio = {
            bEnabled = true,
            Bindings = {
              grantItems = {AudioID = 101}
            }
          }
        }
      })
      local Replacement = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Replaced, "Replacement", 1)
      local Flight = RewardFlights(Replacement)[1]
      if Flight.duration ~= 0.6 or "Match3.Effect.BombExplosion" ~= Flight.resource or 0 ~= Flight.arcHeightCells or Flight.labelWidgetName ~= "" or 0.6 ~= Flight.endScale then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local bArrivalAudio = false
      for _, Marker in ipairs(Replacement.markers) do
        if 101 == Marker.audioId then
          bArrivalAudio = true
          if not (math.abs(Marker.time - Flight.delay - Flight.duration) < 1.0E-6) then
            return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
        end
      end
      if not bArrivalAudio then
        return Match3Failure.Reject("AudioManager\230\160\135\232\174\176\229\191\133\233\161\187\232\183\159\233\154\143\229\165\150\229\138\177\229\136\176\232\190\190\239\188\140\228\184\141\231\148\177UMG\229\143\145\229\165\150\230\136\150\229\143\145\229\163\176")
      end
      Bindings[2].RewardEffectId = "GoalCollect"
      local MixedConfig = Match3ConfigLoader.Load({
        LevelOverrides = {
          Inventory = {LabelWidgetName = "", ItemBindings = Bindings},
          Effects = {
            GiftRewardFlight = {
              WidgetResourceId = "Match3.Effect.BombExplosion"
            }
          }
        }
      })
      local Mixed = Match3PresentationPlan.Build(Session.board, Before, Result.trace, MixedConfig, "MixedResources", 1)
      local MixedFlights = RewardFlights(Mixed)
      if 2 ~= #MixedFlights or MixedFlights[1].resource ~= "Match3.Effect.GoalCollect" or "Match3.Effect.BombExplosion" ~= MixedFlights[2].resource then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if 2 ~= #Match3InventoryPresentation.Preparation(MixedConfig) then
        return Match3Failure.Reject("\233\128\144\233\129\147\229\133\183\232\181\132\230\186\144\229\157\135\233\161\187\233\162\132\230\163\128\230\160\135\231\173\190")
      end
      local Previous = Match3Util.Encode(Before)
      local RejectedBoard, Rejected = Match3CommandExecutor.Execute(Before, {
        kind = "item",
        item = "Hammer",
        r = 9,
        c = 9
      }, Catalog)
      if Rejected.ok or Rejected.trace or RejectedBoard ~= Before or Match3Util.Encode(Before) ~= Previous then
        return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    local Static = Match3PresentationPlan.Build(Session.board, nil, nil, Config, "Static", 0)
    if 0 ~= Static.duration or 0 ~= #RewardFlights(Static) or 0 ~= #Static.textTracks then
      return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local Unrecorded, UnrecordedResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
    if not UnrecordedResult.ok or not not UnrecordedResult.trace then
      return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(Unrecorded, Session.board, "\232\191\135\231\168\139\232\174\176\229\189\149\228\184\141\230\148\185\229\143\152\229\165\150\229\138\177/\229\186\147\229\173\152/\233\154\143\230\156\186")
    Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
    if Match3Util.Encode(Session.board) ~= Authority or Match3Util.Encode(Result.trace) ~= TraceDigest then
      return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Level = Match3Scenario.Build("Normal")
  local Session = Match3Session.New(Level, Catalog)
  local Reordered = {
    initialHUD = {
      Score = 0,
      Moves = 30,
      Items = {Hammer = 20}
    },
    duration = 2,
    markers = {
      {
        time = 1,
        inventoryProgress = {item = "Hammer", delta = 3}
      },
      {
        time = 2,
        inventoryProgress = {item = "Hammer", delta = 2}
      }
    }
  }
  Match3HUDPresentation.Append(Reordered, Session.board, Config)
  if 20 ~= Match3HUDPresentation.Sample(Reordered, "HUD.Item.Hammer", "number", 0.99) then
    return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 23 ~= Match3HUDPresentation.Sample(Reordered, "HUD.Item.Hammer", "number", 1) then
    return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 25 ~= Match3HUDPresentation.Sample(Reordered, "HUD.Item.Hammer", "number", 2) then
    return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= #Match3HUDAnchorPreparation.Preparation(Config) then
    return Match3Failure.Reject("\231\155\174\230\160\135\228\184\142\229\186\147\229\173\152\229\133\177\231\148\168\229\144\140\232\181\132\230\186\144/\230\160\135\231\173\190\230\151\182\229\143\170\233\162\132\230\163\128\228\184\128\230\172\161")
  end
  if 1 ~= #Match3InventoryPresentation.Preparation(Config) then
    return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Overrides in ipairs({
    {
      Inventory = {RewardEffectId = "Missing"}
    },
    {
      Inventory = {
        RewardEffectId = "BombExplosion"
      }
    },
    {
      Inventory = {FlightDurationSeconds = 0}
    },
    {
      Inventory = {LabelWidgetName = "Bad Name"}
    },
    {
      Inventory = {Unknown = true}
    }
  }) do
    if Match3Failure.Try(Match3ConfigLoader.Load, {LevelOverrides = Overrides}) then
      return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, Field in ipairs({
    "ItemId",
    "WidgetName",
    "RewardEffectId"
  }) do
    local Bindings = Match3Util.Copy(Config.Inventory.ItemBindings)
    Bindings[1][Field] = "WidgetName" == Field and "Text_ScoreValue" or "Missing"
    if Match3Failure.Try(Match3ConfigLoader.Load, {
      LevelOverrides = {
        Inventory = {ItemBindings = Bindings}
      }
    }) then
      return Match3Failure.Reject("Tests/Match3InventoryPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3Failure.Expose(Match3InventoryPresentationTests)
