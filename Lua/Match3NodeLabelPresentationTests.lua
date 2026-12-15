local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3StyleResolver = require(Match3ModulePath .. "Presentation/Match3StyleResolver")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Json = require("Util/Json/dkjson")
local Match3NodeLabelPresentationTests = {}

local function FindLabelNode(Plan, EntityId, Label)
  local FoundNode
  for _, Node in ipairs(Plan.nodes) do
    if Node.entityId == EntityId and Node.label == Label then
      if FoundNode then
        return Match3Failure.Reject("\231\155\184\229\144\140\229\174\158\228\189\147/\230\160\135\231\173\190\228\184\141\229\186\148\233\135\141\229\164\141\231\148\159\230\136\144\230\152\190\231\164\186\229\174\158\228\190\139")
      end
      FoundNode = Node
    end
  end
  if not FoundNode then
    return Match3Failure.Reject("\230\156\170\230\137\190\229\136\176\231\156\159\229\174\158\230\160\135\231\173\190\232\138\130\231\130\185\239\188\154" .. EntityId .. "/" .. Label)
  end
  if FoundNode.renderer ~= "UMG" or FoundNode.widget.labelWidgetName ~= "Text_Label" then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  return FoundNode
end

function Match3NodeLabelPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load({
    ProfileId = "UMGReadoutDemo"
  })
  local SnowState = {
    Entity = {
      id = 777,
      type = "Snow",
      hp = 3
    },
    Row = 2,
    Column = 2,
    Slot = "content"
  }
  local Snow = Match3StyleResolver.Build(SnowState, Config, 1)
  if Snow.label ~= "\233\155\1703" or Snow.widget.labelWidgetName ~= "Text_Label" then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  SnowState.Entity.hp = 2
  local DamagedSnow = Match3StyleResolver.Build(SnowState, Config, 2)
  if DamagedSnow.label ~= "\233\155\1702" or Snow.label ~= "\233\155\1703" then
    return Match3Failure.Reject("\229\142\134\229\143\178\232\138\130\231\130\185\228\184\141\232\131\189\232\162\171\230\150\176\229\177\130\230\149\176\232\166\134\231\155\150")
  end
  local Special = Match3StyleResolver.Build({
    Entity = {
      id = 778,
      type = "Animal",
      color = 1,
      special = "LineV"
    },
    Row = 1,
    Column = 1,
    Slot = "content"
  }, Config, 3)
  if Special.label ~= Config.SpecialStyles["Special.LineV"].Label or Special.widget.labelWidgetName ~= "Text_Label" then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Prepared = Match3StyleResolver.BuildPreparationStyles(Config)
  if "Text_Label" ~= Prepared["Obstacle.Snow.Layer2"].Widget.LabelWidgetName then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if "Text_Label" ~= Prepared["Gem.Blue.Special.LineV"].Widget.LabelWidgetName then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Level = Match3LevelRepository.Load("TurnLifecycleDemo")
  local Session = Match3Session.New(Level, Catalog)
  local ControlSession = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  local BalloonId = Before.cells[22].content.id
  local TileId = Before.cells[19].cover.id
  local OldBalloonLabel = Config.ObstacleStyles["Obstacle.Balloon.Yellow"].Label .. "3"
  local NewBalloonLabel = Config.ObstacleStyles["Obstacle.Balloon.Yellow"].Label .. "2"
  local OldTileLabel = Config.ObstacleStyles["Obstacle.SingleTurnTile.Closed"].Label .. "1"
  local NewTileLabel = Config.ObstacleStyles["Obstacle.SingleTurnTile.Open"].Label .. "3"
  local Snapshot = Match3PresentationPlan.Build(Before, nil, nil, Config, "node-labels", 0)
  FindLabelNode(Snapshot, BalloonId, OldBalloonLabel)
  FindLabelNode(Snapshot, TileId, OldTileLabel)
  local Command = {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }
  local Result, ControlResult = Session:Command(Command), ControlSession:Command(Command)
  if not Result.ok or not ControlResult.ok then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local AuthoritativeState = Match3Util.Encode(Session.board)
  local Batch = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "node-labels", 1)
  local OldBalloon = FindLabelNode(Batch, BalloonId, OldBalloonLabel)
  local NewBalloon = FindLabelNode(Batch, BalloonId, NewBalloonLabel)
  local OldTile = FindLabelNode(Batch, TileId, OldTileLabel)
  local NewTile = FindLabelNode(Batch, TileId, NewTileLabel)
  if not (NewBalloon.birth > 0) or not (math.abs(OldBalloon.death - NewBalloon.birth) < 1.0E-6) then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not (NewTile.birth > 0) or not (math.abs(OldTile.death - NewTile.birth) < 1.0E-6) then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Session.board) ~= AuthoritativeState then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if AuthoritativeState ~= Match3Util.Encode(ControlSession.board) then
    return Match3Failure.Reject("\230\160\135\231\173\190/\231\154\174\232\130\164\228\184\141\232\131\189\230\177\161\230\159\147\230\157\131\229\168\129\231\187\147\230\158\156")
  end
  local LegacyConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      GemStyles = {
        ["Gem.Blue"] = {
          Renderer = "UMG",
          ResourceId = "Match3.Style.GemWidget"
        }
      }
    }
  })
  local LegacyNode = Match3StyleResolver.Build({
    Entity = {
      id = 779,
      type = "Animal",
      color = 1
    },
    Row = 1,
    Column = 1,
    Slot = "content"
  }, LegacyConfig, 4)
  if LegacyNode.widget.labelWidgetName ~= "" then
    return Match3Failure.Reject("\231\188\186\231\156\129\228\184\141\230\142\165\231\174\161UMG\232\174\190\232\174\161\230\150\135\230\156\172\239\188\140\229\133\188\229\174\185\229\142\159\233\133\141\231\189\174")
  end
  for _, InvalidName in ipairs({
    "Wrong.Name",
    "None",
    "none",
    string.rep("A", 129)
  }) do
    local bSuccess, Reason = Match3Failure.Try(Match3ConfigLoader.Load, {
      ProfileId = "UMGReadoutDemo",
      LevelOverrides = {
        GemStyles = {
          ["Gem.Blue"] = {
            Widget = {LabelWidgetName = InvalidName}
          }
        }
      }
    })
    if bSuccess or not tostring(Reason):find("LabelWidgetName", 1, true) then
      return Match3Failure.Reject(tostring(Reason))
    end
  end
  local Capabilities = {
    version = 2,
    lifecycle = true,
    pooledUMG = true,
    persistentUMG = true,
    visualStateVersion = 1,
    textPresentationVersion = 1,
    imagePresentationVersion = 1,
    screenEffects = true,
    anchorEffectsVersion = 1
  }
  local Widget = {}
  
  function Widget:GetCapabilities()
    return Json.encode(Capabilities)
  end
  
  function Widget:SetVisualStateContext()
    return true
  end
  
  function Widget:PrepareResources()
    self.bPrepared = true
    return true
  end
  
  function Widget:GetLastError()
    return ""
  end
  
  local bSuccess, Reason = Match3Failure.Try(Match3NativeAdapter.New, Widget, "labels", Config)
  if not (not bSuccess and tostring(Reason):find("LabelWidgetName", 1, true)) or not not Widget.bPrepared then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Capabilities.nodeLabelVersion = 1
  local Adapter = Match3NativeAdapter.New(Widget, "labels", Config)
  if not Widget.bPrepared or "labels" ~= Adapter.SessionId then
    return Match3Failure.Reject("Tests/Match3NodeLabelPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3Failure.Expose(Match3NodeLabelPresentationTests)
