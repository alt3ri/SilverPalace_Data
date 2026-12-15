local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Scenario = require(Match3ModulePath .. "Tests/Match3InventoryScenario")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3HUDAnchorPreparation = require(Match3ModulePath .. "Presentation/Match3HUDAnchorPreparation")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3InventoryNativeCase = {}

function Match3InventoryNativeCase.Build(CaseName)
  local Kinds = {
    InventoryReward = "Normal",
    InventorySixItems = "SixItems",
    InventoryPair = "Pair",
    InventoryMoved = "Moved",
    InventoryHidden = "Hidden",
    InventoryDisabled = "Normal",
    InventoryUnbound = "Normal",
    InventoryZeroBudget = "Normal",
    InventoryPartial = "Normal",
    InventoryReplacement = "Normal",
    InventoryPerItem = "Normal",
    InventoryNoGrant = "Normal",
    InventoryMaterial = "Normal",
    InventoryUMG = "Normal"
  }
  local Kind = Kinds[CaseName]
  if not Kind then
    return Match3Failure.Reject("\230\156\170\231\159\165\229\186\147\229\173\152\229\142\159\231\148\159\230\161\136\228\190\139\239\188\154" .. tostring(CaseName))
  end
  local Overrides = {}
  if "InventoryDisabled" == CaseName then
    Overrides.Effects = {
      GiftRewardFlight = {bEnabled = false}
    }
  elseif "InventoryUnbound" == CaseName then
    Overrides.Inventory = {RewardEffectId = ""}
  elseif "InventoryReplacement" == CaseName then
    local Bindings = Match3Util.Copy(Match3ConfigLoader.Load().Inventory.ItemBindings)
    Bindings[2].RewardEffectId = "GoalCollect"
    Overrides.Inventory = {
      FlightDurationSeconds = 0.6,
      FlightArcHeightCells = 0,
      FlightEndScale = 0.6,
      LabelWidgetName = "",
      ItemBindings = Bindings
    }
    Overrides.Effects = {
      GiftRewardFlight = {
        WidgetResourceId = "Match3.Effect.BombExplosion"
      }
    }
  elseif "InventoryPerItem" == CaseName then
    local Bindings = Match3Util.Copy(Match3ConfigLoader.Load().Inventory.ItemBindings)
    Bindings[2].RewardEffectId = ""
    Bindings[5].Tint = {
      0.2,
      1,
      0.2,
      1
    }
    Bindings[5].Label = "\229\165\150\229\138\177\231\129\171\231\174\173"
    Overrides.Inventory = {ItemBindings = Bindings}
  elseif "InventoryMaterial" == CaseName or "InventoryUMG" == CaseName then
    local StyleDemo = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
    local Renderer = "InventoryUMG" == CaseName and "UMG" or "Material"
    local SourceStyle = StyleDemo.GemStyles["UMG" == Renderer and "Gem.Blue" or "Gem.Green"]
    local StyleOverride = {
      Renderer = Renderer,
      ResourceId = SourceStyle.ResourceId,
      Widget = Match3Util.Copy(SourceStyle.Widget),
      Material = Match3Util.Copy(SourceStyle.Material)
    }
    Overrides.GemStyles = {}
    for StyleId in pairs(StyleDemo.GemStyles) do
      Overrides.GemStyles[StyleId] = Match3Util.Copy(StyleOverride)
    end
    Overrides.ObstacleStyles = {
      ["Obstacle.Gift.Green"] = Match3Util.Copy(StyleOverride)
    }
  end
  local Config = Match3ConfigLoader.Load({LevelOverrides = Overrides})
  if "InventoryZeroBudget" == CaseName or "InventoryPartial" == CaseName then
    Config = Match3Util.Copy(Config)
    if "InventoryZeroBudget" == CaseName then
      Config.DecorationDensity = 0
    else
      Config.MaxEffectInstances = 5
    end
  end
  local Level, Command = Match3Scenario.Build(Kind)
  if "InventoryNoGrant" == CaseName then
    Command = {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 1
    }
  end
  local Session = Match3Session.New(Level, Match3Catalog)
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Evidence = {
    kind = Kind,
    command = Match3Util.Copy(Command),
    sources = {},
    initialItems = Match3Util.Copy(Before.items),
    finalItems = Match3Util.Copy(Session.board.items)
  }
  local PreviousItems = Match3Util.Copy(Before.items)
  for _, Record in ipairs(Result.trace.Records) do
    if Record.HUD then
      if Record.Kind == "grantItems" then
        local Source = {
          entityId = Record.Details.SourceEntityId,
          row = Record.Details.Row,
          column = Record.Details.Column,
          sequence = Record.Sequence,
          rewards = {}
        }
        for _, Binding in ipairs(Config.Inventory.ItemBindings) do
          local ItemId = Binding.ItemId
          local Delta = ((Record.HUD.Items or {})[ItemId] or 0) - (PreviousItems[ItemId] or 0)
          if Delta > 0 then
            Source.rewards[#Source.rewards + 1] = {item = ItemId, count = Delta}
          end
        end
        Evidence.sources[#Evidence.sources + 1] = Source
      end
      PreviousItems = Match3Util.Copy(Record.HUD.Items or {})
    end
  end
  local Fixture = {
    Resources = Match3Util.Copy({
      Resources = Config.Resources,
      Effects = Config.Effects,
      Input = Config.Input,
      Styles = Match3StyleResolver.BuildPreparationStyles(Config),
      VisualStates = Config.VisualStates,
      VisualStateBindings = Config.VisualStateBindings,
      ConfigDigest = Config.VersionDigest,
      AnchorTemplates = Match3HUDAnchorPreparation.Preparation(Config)
    }),
    Snapshot = Match3PresentationPlan.Build(Before, nil, nil, Config, "NativeCase." .. CaseName, 0),
    Batch = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "NativeCase." .. CaseName, 1),
    InventoryEvidence = Evidence
  }
  return Fixture
end

return Match3Failure.Expose(Match3InventoryNativeCase)
