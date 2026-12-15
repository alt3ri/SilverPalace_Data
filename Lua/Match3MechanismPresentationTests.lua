local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Inspector = require(Match3ModulePath .. "Diagnostics/Match3Inspector")
local Match3NodeBuilder = require(Match3ModulePath .. "Presentation/Match3MechanismNodeBuilder")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3MechanismPresentationTests = {}
local ExpectedCounts = {
  Rope = 2,
  Portal = 2,
  Producer = 2,
  Collector = 1,
  SpawnLimit = 1,
  ThrowRestriction = 2
}

local function MechanismNodes(Nodes)
  local ByKind, SeenIds = {}, {}
  for _, Node in ipairs(Nodes) do
    if SeenIds[Node.id] then
      return Match3Failure.Reject("\230\156\186\229\136\182\232\167\146\230\160\135\228\184\141\232\131\189\229\164\141\231\148\168\229\183\178\230\156\137\230\152\190\231\164\186ID")
    end
    SeenIds[Node.id] = true
    for Kind in pairs(ExpectedCounts) do
      if Node.styleSource == "Mechanism." .. Kind then
        ByKind[Kind] = ByKind[Kind] or {}
        ByKind[Kind][#ByKind[Kind] + 1] = Node
        if 0 ~= Node.entityId or Node.bPointerTarget or Node.bDraggable or not not Node.bCellFeedback then
          return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if not Node.visualStates.Normal or Node.visualStates.Hovered or not not Node.visualStates.Pressed then
          return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if Node.visualStates.Selected or Node.visualStates.Hinted or not not Node.visualStates.Locked then
          return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
  end
  return ByKind
end

function Match3MechanismPresentationTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Level = Match3LevelRepository.Load("ProductionTopologyDemo")
  local Session = Match3Session.New(Level, Catalog)
  local Before = Session:Snapshot()
  local SemanticState = Match3Util.Encode(Session.board)
  local Snapshot = Match3PresentationPlan.Build(Before, nil, nil, Config, "mechanism-snapshot", 0)
  local ByKind = MechanismNodes(Snapshot.nodes)
  local Json = require("Util/Json/dkjson")
  local WirePacket = Json.decode(Json.encode(Snapshot))
  for _, Node in ipairs(WirePacket.nodes) do
    if Node.styleSource and ExpectedCounts[Node.styleSource:gsub("^Mechanism%.", "")] and Node.visualStates.Normal ~= Config.VisualStateBindings.Entity.Normal then
      return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for Kind, Count in pairs(ExpectedCounts) do
    if not ByKind[Kind] or #ByKind[Kind] ~= Count then
      return Match3Failure.Reject("\231\188\186\229\176\145\231\156\159\229\174\158\230\156\186\229\136\182\230\160\135\232\175\134\239\188\154" .. Kind)
    end
  end
  Match3Harness.Eq(ByKind.Rope[1].position, {1.96, 2.02}, "\229\144\140\230\142\146\228\184\164\230\160\188\229\133\172\229\133\177\232\190\185\228\184\186\231\171\150\230\157\161")
  Match3Harness.Eq(ByKind.Rope[1].size, {0.08, 0.96})
  Match3Harness.Eq(ByKind.Rope[2].position, {3.02, 3.96}, "\228\184\138\228\184\139\228\184\164\230\160\188\229\133\172\229\133\177\232\190\185\228\184\186\230\168\170\230\157\161")
  Match3Harness.Eq(ByKind.Rope[2].size, {0.96, 0.08})
  if ByKind.Portal[1].label ~= "\229\133\1651" or ByKind.Portal[2].label ~= "\229\135\1861" then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(ByKind.Portal[1].cell, {1, 5})
  Match3Harness.Eq(ByKind.Portal[2].cell, {5, 0})
  if ByKind.ThrowRestriction[1].label ~= "\231\166\129\231\137\185" or ByKind.ThrowRestriction[2].label ~= "\231\166\129\230\159\147" then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3NodeBuilder.PositionKeys({
    ["10,1"] = true,
    ["2,3"] = true,
    ["2,1"] = true
  }), {
    "2,1",
    "2,3",
    "10,1"
  })
  Match3Harness.Eq(Match3Util.Encode(Session.board), SemanticState)
  Match3Harness.Eq(Match3PresentationPlan.Build(Before, nil, nil, Config, "mechanism-snapshot", 0), Snapshot)
  local Command = {
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 1
  }
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  if 2 ~= Session.board.production["1,1"].counts[1] or 1 ~= Session.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "mechanism-production", 1)
  for _, Nodes in ipairs({
    Packet.nodes,
    Packet.finalNodes
  }) do
    local Found = MechanismNodes(Nodes)
    for Kind, Count in pairs(ExpectedCounts) do
      if #Found[Kind] ~= Count then
        return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      for Index, Node in ipairs(Found[Kind]) do
        Match3Harness.Eq(Node.position, ByKind[Kind][Index].position, "\229\155\186\229\174\154\230\156\186\229\136\182\228\184\141\232\183\159\233\154\143\229\134\133\229\174\185\230\142\137\232\144\189/\230\148\182\233\155\134")
      end
    end
  end
  local ProducerDescription = Match3Inspector.Describe(Session.board, 1, 1, Catalog)
  if not ProducerDescription:find("aliveMax", 1, true) or not ProducerDescription:find("\231\148\159\228\186\167\232\191\144\232\161\140\232\174\161\230\149\176", 1, true) then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Inspector.Describe(Before, 4, 3, Catalog):find("specialConvertible", 1, true) then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Inspector.Describe(Before, 3, 2, Catalog):find("\231\187\179\232\190\185", 1, true) then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Inspector.Describe(Before, 1, 6, Catalog):find("6,2 -> 1,6", 1, true) then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Catalog.Get("Mechanisms", "Rope").Blocks(Level, 3, 2, 3, 3) then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Catalog.Get("Mechanisms", "Rope").Blocks(Level, 3, 1, 3, 2) then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Unrecorded, WithoutTrace = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not WithoutTrace.ok or not not WithoutTrace.trace then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Unrecorded, Session.board)
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local FollowUp = Session:Command(Command)
  if not FollowUp.ok or 2 ~= Session.board.production["1,1"].counts[1] or 2 ~= Session.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local TechnicalStyles = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local Skinned = Match3Util.Copy(Config)
    local Source = "UMG" == Renderer and TechnicalStyles.GemStyles["Gem.Blue"] or "Material" == Renderer and TechnicalStyles.GemStyles["Gem.Green"] or nil
    for Kind in pairs(ExpectedCounts) do
      local Style = Skinned.ObstacleStyles["Mechanism." .. Kind]
      Style.Renderer = Renderer
      if Source then
        Style.ResourceId = Source.ResourceId
        Style.Material, Style.Widget = Match3Util.Copy(Source.Material), Match3Util.Copy(Source.Widget)
      end
    end
    local SkinSnapshot = Match3PresentationPlan.Build(Before, nil, nil, Skinned, "mechanism-skin", 0)
    for Kind, Nodes in pairs(MechanismNodes(SkinSnapshot.nodes)) do
      if #Nodes ~= ExpectedCounts[Kind] then
        return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      for _, Node in ipairs(Nodes) do
        if Node.renderer ~= Renderer then
          return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if "UMG" == Renderer and (not Node.widget or not Node.widget.referenceSize) then
          return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if "Material" == Renderer and (not Node.material or Node.resource ~= Source.ResourceId) then
          return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
  end
  Match3Harness.Eq(Match3Util.Encode(Before), SemanticState)
  local bValid, Reason = Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      ObstacleStyles = {
        ["Mechanism.Portal"] = {EntityType = "Rope"}
      }
    }
  })
  if bValid or not tostring(Reason):find("\230\156\186\229\136\182\230\160\183\229\188\143EntityType\228\184\141\229\140\185\233\133\141", 1, true) then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  bValid, Reason = Match3Failure.Try(Match3ConfigLoader.Load, {
    LevelOverrides = {
      ObstacleStyles = {
        ["Mechanism.Rope"] = {
          Layers = {}
        }
      }
    }
  })
  if bValid or not tostring(Reason):find("\229\167\191\230\128\129\229\177\130\230\149\176\233\135\143\233\148\153\232\175\175", 1, true) then
    return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local EmptyLevel = Match3Util.Copy(Level)
  EmptyLevel.ropes, EmptyLevel.portals, EmptyLevel.producers, EmptyLevel.collectors, EmptyLevel.restrictions = nil, nil, nil, nil, nil
  EmptyLevel.cells[36] = {hole = true}
  local EmptySession = Match3Session.New(EmptyLevel, Catalog)
  local EmptyPacket = Match3PresentationPlan.Build(EmptySession.board, nil, nil, Config, "no-mechanisms", 0)
  if nil ~= next(MechanismNodes(EmptyPacket.nodes)) then
    return Match3Failure.Reject("\230\178\161\230\156\137\230\156\186\229\136\182\228\184\141\231\148\187\229\129\135\230\160\135\232\174\176\239\188\140\231\169\186\230\180\158\228\185\159\228\184\141\231\148\187\229\186\149\230\157\191")
  end
  for _, Node in ipairs(EmptyPacket.nodes) do
    if Node.bCellFeedback and 5 == Node.cell[1] and 5 == Node.cell[2] then
      return Match3Failure.Reject("Tests/Match3MechanismPresentationTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3Failure.Expose(Match3MechanismPresentationTests)
