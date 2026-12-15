local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3CupboardFixtures = require(Match3ModulePath .. "Tests/Match3CupboardFixtures")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3NativeAdapter = require(Match3ModulePath .. "Presentation/Match3NativeAdapter")
local Match3CupboardLifecycleTests = {}

local function FindNode(Packet, EntityId)
  for _, Node in ipairs(Packet.nodes) do
    if Node.entityId == EntityId then
      return Node
    end
  end
  return Match3Failure.Reject("\230\181\139\232\175\149\231\188\186\229\176\145\233\165\188\229\185\178\231\155\146\230\152\190\231\164\186\232\138\130\231\130\185")
end

local function CheckOldNativeRejection(Config, Board)
  local Widget = {SnapshotCalls = 0}
  
  function Widget:GetCapabilities()
    return "{\"version\":2,\"lifecycle\":true,\"pooledUMG\":true,\"persistentUMG\":true,\"materialTracks\":true,\"visualStateVersion\":1,\"textPresentationVersion\":1,\"imagePresentationVersion\":1,\"screenEffects\":true,\"anchorEffectsVersion\":1}"
  end
  
  function Widget:PrepareResources()
    return true
  end
  
  function Widget:GetLastError()
    return ""
  end
  
  function Widget:SetVisualStateContext()
    return true
  end
  
  function Widget:ApplySnapshot()
    self.SnapshotCalls = self.SnapshotCalls + 1
    return true
  end
  
  local Adapter = Match3NativeAdapter.New(Widget, "old-footprint", Config, function()
  end)
  
  function Widget:SetInteractionPolicy()
  end
  
  local bAccepted, Reason = Adapter:Snapshot(Board)
  if not (not bAccepted and tostring(Reason):find("visualHitRegionsVersion", 1, true)) or 0 ~= Widget.SnapshotCalls then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

function Match3CupboardLifecycleTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Session = Match3Session.New(Match3CupboardFixtures.Level("OpenOnly", 2, 1), Catalog)
  local Before = Session:Snapshot()
  local HeadId = Before.cells[6].content.id
  local Snapshot = Match3PresentationPlan.Build(Before, nil, nil, Config, "cupboard", 0)
  local HeadNode = FindNode(Snapshot, HeadId)
  Match3Harness.Eq(HeadNode.size, {2, 2})
  Match3Harness.Eq(HeadNode.pointerCells, {
    {1, 1},
    {2, 1},
    {1, 2},
    {2, 2}
  })
  if HeadNode.bDraggable or not HeadNode.bPointerTarget then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  CheckOldNativeRejection(Config, Before)
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 2,
    c = 3
  }
  local Open = Session:Command(Command)
  if not Open.ok then
    return Match3Failure.Reject(Open.reason)
  end
  if 0 ~= Session.board.cells[6].content.state or 2 ~= Session.board.cells[6].content.hp then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 10 ~= Session.board.moves or 98 ~= Session.board.items.Hammer or 0 ~= Session.board.score then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Open.trace, Config, "cupboard", 1)
  local OpenEffects, Versions = 0, {}
  for _, Node in ipairs(Packet.nodes) do
    if Node.entityId == HeadId then
      Versions[Node.styleSource] = true
    end
  end
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == "CupboardOpen" then
      OpenEffects = OpenEffects + 1
      Match3Harness.Eq(Effect.size, {2, 2})
      if 2 ~= Effect.position[1] or 2 ~= Effect.position[2] then
        return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if not (1 == OpenEffects and Versions["Obstacle.CupboardClosed"]) or not Versions["Obstacle.CupboardOpen"] then
    return Match3Failure.Reject("OpenOnly\229\141\179\228\189\191hp\228\184\141\229\143\152\228\185\159\229\191\133\233\161\187\230\156\137\231\156\159\229\174\158\229\188\128\231\155\150\231\137\136\230\156\172\229\146\140\228\184\128\230\172\161\230\149\180\229\157\151\230\149\136\230\158\156")
  end
  local WithoutTrace, Result = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not Result.ok or not not Result.trace then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(WithoutTrace, Session.board, "\232\174\176\229\189\149\229\188\128\229\133\179\228\184\141\229\190\151\230\148\185\229\143\152\229\188\128\231\155\150\231\187\147\230\158\156")
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local HitBefore = Session:Snapshot()
  local Hit = Session:Command(Command)
  if not Hit.ok or 1 ~= Session.board.cells[6].content.hp then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HitPacket = Match3PresentationPlan.Build(Session.board, HitBefore, Hit.trace, Config, "cupboard", 2)
  local HitEffects = 0
  for _, Effect in ipairs(HitPacket.effects) do
    HitEffects = HitEffects + (Effect.effectId == "CupboardHit" and 1 or 0)
  end
  if 1 ~= HitEffects then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ClearBefore = Session:Snapshot()
  local Cleared = Session:Command(Command)
  if not Cleared.ok or 1 ~= Session.board.goals[1].progress or 2 ~= Session.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ClearPacket = Match3PresentationPlan.Build(Session.board, ClearBefore, Cleared.trace, Config, "cupboard", 3)
  local ClearEffects = 0
  for _, Effect in ipairs(ClearPacket.effects) do
    ClearEffects = ClearEffects + (Effect.effectId == "CupboardClear" and 1 or 0)
  end
  if 1 ~= ClearEffects then
    return Match3Failure.Reject("\228\184\137Body\228\184\141\232\131\189\229\144\132\230\146\173\230\148\190\228\184\128\228\184\170\231\162\142\232\163\130\230\149\136\230\158\156")
  end
  local bAtomic = false
  for _, Record in ipairs(Cleared.trace.Records) do
    local RemovedParts = 0
    for _, Change in ipairs(Record.Changes or {}) do
      RemovedParts = RemovedParts + (not (not Change.Before or Change.After) and (Change.Before.Entity.type == "Cupboard" or Change.Before.Entity.type == "Body") and 1 or 0)
    end
    bAtomic = bAtomic or 4 == RemovedParts
  end
  if not bAtomic then
    return Match3Failure.Reject("\229\144\140\228\184\128\231\156\159\229\174\158Capture\229\191\133\233\161\187\229\140\133\229\144\171\229\174\140\230\149\180\229\155\155\233\131\168\228\187\182\233\128\128\229\135\186")
  end
  local Disabled = Match3Util.Copy(Config)
  Disabled.DecorationDensity = 0
  local Encoded = Match3Util.Encode(Session.board)
  local Basic = Match3PresentationPlan.Build(Session.board, ClearBefore, Cleared.trace, Disabled, "cupboard", 3)
  if 0 ~= #Basic.effects or not (#Basic.tracks > 0) then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Session.board), Encoded)
  local Demo = Match3Session.New(Match3LevelRepository.Load("CupboardDemo"), Catalog)
  local DemoBefore = Demo:Snapshot()
  local DemoHeadId = DemoBefore.cells[9].content.id
  local DemoPacket = Match3PresentationPlan.Build(DemoBefore, nil, nil, Config, "demo", 0)
  Match3Harness.Eq(FindNode(DemoPacket, DemoHeadId).pointerCells, {
    {1, 1},
    {2, 1},
    {1, 2},
    {2, 2}
  })
  local CoveredMetadataBoard = Match3Util.Copy(DemoBefore)
  CoveredMetadataBoard.cells[17].cover = {
    type = "Cage",
    hp = 1,
    id = 9999
  }
  local CoveredPacket = Match3PresentationPlan.Build(CoveredMetadataBoard, nil, nil, Config, "covered-metadata", 0)
  Match3Harness.Eq(FindNode(CoveredPacket, DemoHeadId).pointerCells, {
    {1, 1},
    {2, 1},
    {1, 2}
  }, "\233\128\154\231\148\168\230\156\128\233\171\152\232\166\134\231\155\150\230\160\188\228\184\141\232\131\189\231\169\191\233\128\143\229\147\141\229\186\148\230\149\180\229\157\151\230\130\172\230\181\174")
  local Rocket = {
    kind = "item",
    item = "RocketV",
    r = 1,
    c = 2
  }
  if not Demo:Command(Rocket).ok then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= Demo.board.goals[1].progress then
    return Match3Failure.Reject("\229\144\140\229\136\151\230\137\171\232\191\135\229\183\178\229\188\128\231\155\146\228\184\164\233\131\168\228\187\182\229\143\170\230\184\133\228\184\128\228\184\170\229\164\180\233\131\168")
  end
  local bOpened = false
  local Original = Catalog.Get("Entities", "Cupboard")
  local Observed = Match3Util.Copy(Original)
  
  function Observed.Hit(RuleContext, Entity)
    local Outcome = Original.Hit(RuleContext, Entity)
    bOpened = true
    return Outcome
  end
  
  local FailingCatalog = {
    MechanismQueries = Catalog.MechanismQueries
  }
  
  function FailingCatalog.Get(Category, Id)
    if "Entities" == Category and "Cupboard" == Id then
      return Match3Failure.Expose(Observed)
    end
    if "Mechanisms" == Category and "Collector" == Id and bOpened then
      return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\229\164\154\230\160\188\229\188\128\231\155\150\229\144\142\231\154\132\233\135\141\229\138\155\230\149\133\233\154\156")
    end
    return Catalog.Get(Category, Id)
  end
  
  local OriginalBytes = Match3Util.Encode(Before)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(Before, Command, FailingCatalog)
  if not bOpened or Failed.ok or FailedBoard ~= Before or not not Failed.trace then
    return Match3Failure.Reject("Tests/Match3CupboardLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Before), OriginalBytes)
end

return Match3Failure.Expose(Match3CupboardLifecycleTests)
