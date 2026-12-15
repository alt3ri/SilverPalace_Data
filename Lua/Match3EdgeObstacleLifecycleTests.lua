local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3GravityResolver = require(Match3ModulePath .. "Core/Match3GravityResolver")
local Match3EdgeObstacleResolver = require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3EdgeObstacleLifecycleTests = {}

local function Level(Rows, Columns, Key, Hp)
  local Result = Match3Util.Copy(Match3Harness.Board(Rows, Columns).level)
  for RowIndex = 1, Rows do
    for ColumnIndex = 1, Columns do
      Result.cells[(RowIndex - 1) * Columns + ColumnIndex] = {
        content = Match3Harness.Animal((RowIndex + ColumnIndex * 2) % 6 + 1)
      }
    end
  end
  Result.edgeObstacles = {
    [Key] = {
      entity = {type = "Icicle", hp = Hp}
    }
  }
  return Result
end

local function Hit(Board, Catalog, RowIndex, ColumnIndex)
  local Context = Match3Context.New(Board, Catalog)
  Match3DamageResolver.Apply(Board, Catalog, Context, Context:Attack({
    {r = RowIndex, c = ColumnIndex}
  }, "item"), Match3DamageResolver.NewRuntime())
end

local function Effects(Packet, Id)
  local Result = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == Id then
      Result[#Result + 1] = Effect
    end
  end
  return Result
end

local function CheckSwapAndLine(Catalog)
  local Initial = Match3Session.New(Level(3, 3, "1,1:1,2", 2), Catalog):Snapshot()
  local Bytes = Match3Util.Encode(Initial)
  for _, Command in ipairs({
    {
      kind = "swap",
      r = 1,
      c = 1,
      tr = 1,
      tc = 2
    },
    {
      kind = "item",
      item = "ForceSwap",
      r = 1,
      c = 1,
      tr = 1,
      tc = 2
    }
  }) do
    local Unchanged, Failed = Match3CommandExecutor.Execute(Initial, Command, Catalog)
    if Failed.ok or Unchanged ~= Initial or not not Failed.trace then
      return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Failed.reason:find("\232\190\185\231\188\152\233\154\156\231\162\141\233\152\187\230\173\162\228\186\164\230\141\162", 1, true) then
      return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3Util.Encode(Initial) ~= Bytes then
      return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local LineBoard = Match3BoardModel.New(Level(1, 4, "1,2:1,3", 1))
  local Context = Match3Context.New(LineBoard, Catalog)
  Match3ResolveTrace.Begin(LineBoard, {kind = "test-line"})
  local Requests = Catalog.Get("Abilities", "Line").Build(Context, 1, 1, true, true)
  if 2 ~= #Requests or 2 ~= Requests[2].c then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(LineBoard, Catalog, Context, Requests, Match3DamageResolver.NewRuntime())
  local Trace = Match3ResolveTrace.Finish(LineBoard, true)
  if not (not next(LineBoard.edgeObstacles) and LineBoard.cells[3].content) or not LineBoard.cells[4].content then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Trace.Records[1].Kind ~= "attack" or 2 ~= #Trace.Records[1].Details.Cells then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RocketBoard = Match3BoardModel.New(Level(1, 4, "1,2:1,3", 3))
  local RocketContext = Match3Context.New(RocketBoard, Catalog)
  local RocketRequests = Catalog.Get("Abilities", "Line").Build(RocketContext, 1, 1, true, false)
  if 4 ~= #RocketRequests then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3DamageResolver.Apply(RocketBoard, Catalog, RocketContext, RocketRequests, Match3DamageResolver.NewRuntime())
  if 2 ~= RocketBoard.edgeObstacles["1,2:1,3"].entity.hp then
    return Match3Failure.Reject("\232\180\175\231\169\191\228\184\164\231\171\175\228\187\141\228\184\186\229\144\140\230\148\187\229\135\187\228\184\128\230\172\161\229\135\143\229\177\130")
  end
  for _, Cell in ipairs(RocketBoard.cells) do
    if Cell.content then
      return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

local function CheckGravityAndProduction(Catalog)
  local Falling = Level(2, 1, "1,1:2,1", 1)
  Falling.cells[2] = {}
  local Board = Match3BoardModel.New(Falling)
  local AnimalId = Board.cells[1].content.id
  if Match3GravityResolver.Resolve(Board, Catalog, Match3Context.New(Board, Catalog)) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Board.cells[1].content.id ~= AnimalId or not not Board.cells[2].content then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hit(Board, Catalog, 2, 1)
  if not Match3GravityResolver.Resolve(Board, Catalog, Match3Context.New(Board, Catalog)) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Board.cells[2].content.id ~= AnimalId then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Refill = Match3Util.Copy(Falling)
  Refill.refill = true
  Refill.cells[1] = {}
  local RefillBoard = Match3BoardModel.New(Refill)
  Match3GravityResolver.Resolve(RefillBoard, Catalog, Match3Context.New(RefillBoard, Catalog))
  if not RefillBoard.cells[1].content or not not RefillBoard.cells[2].content then
    return Match3Failure.Reject("\229\134\133\233\131\168\229\134\187\232\190\185\228\184\141\232\131\189\229\143\152\230\136\144\228\184\139\230\150\185\232\153\154\229\129\135\232\161\165\230\163\139\230\160\185")
  end
  local Top = Level(1, 1, "0,1:1,1", 1)
  Top.refill, Top.cells = true, {
    {}
  }
  local TopBoard = Match3BoardModel.New(Top)
  local RandomBefore = Match3Util.Encode(TopBoard.rng)
  if Match3GravityResolver.Resolve(TopBoard, Catalog, Match3Context.New(TopBoard, Catalog)) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if TopBoard.cells[1].content or RandomBefore ~= Match3Util.Encode(TopBoard.rng) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hit(TopBoard, Catalog, 1, 1)
  if not Match3GravityResolver.Resolve(TopBoard, Catalog, Match3Context.New(TopBoard, Catalog)) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Side = Level(1, 2, "1,1:1,2", 1)
  Side.edgeObstacles["1,1:1,2"].blockGenerationB = true
  Side.refill, Side.cells = true, {
    {},
    {}
  }
  local SideBoard = Match3BoardModel.New(Side)
  Match3GravityResolver.Resolve(SideBoard, Catalog, Match3Context.New(SideBoard, Catalog))
  if not SideBoard.cells[1].content or not not SideBoard.cells[2].content then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local PortalLevel = Level(2, 2, "1,2:2,2", 1)
  PortalLevel.cells = {
    {},
    {},
    {
      content = Match3Harness.Animal(1)
    },
    {}
  }
  PortalLevel.portals = {
    ["2,1"] = {r = 1, c = 2}
  }
  PortalLevel.edgeObstacles["1,2:2,2"].blockGenerationA = true
  local PortalBoard = Match3Session.New(PortalLevel, Catalog).board
  local PortalAnimalId = PortalBoard.cells[3].content.id
  if Match3GravityResolver.Resolve(PortalBoard, Catalog, Match3Context.New(PortalBoard, Catalog)) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if PortalBoard.cells[3].content.id ~= PortalAnimalId then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hit(PortalBoard, Catalog, 1, 2)
  Match3GravityResolver.Resolve(PortalBoard, Catalog, Match3Context.New(PortalBoard, Catalog))
  if PortalBoard.cells[4].content.id ~= PortalAnimalId then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Rope = Level(2, 1, "1,1:2,1", 1)
  Rope.cells[2] = {}
  Rope.ropes = {
    ["1,1:2,1"] = true
  }
  local RopeBoard = Match3BoardModel.New(Rope)
  Hit(RopeBoard, Catalog, 2, 1)
  if Match3GravityResolver.Resolve(RopeBoard, Catalog, Match3Context.New(RopeBoard, Catalog)) then
    return Match3Failure.Reject("\231\160\180\229\134\176\228\184\141\232\131\189\231\167\187\233\153\164\231\139\172\231\171\139\231\187\179\232\190\185")
  end
end

local function CheckOtherMotion(Catalog)
  local CoverLevel = Level(1, 2, "1,1:1,2", 1)
  CoverLevel.cells[1].cover = {
    type = "GreyCuteBall"
  }
  CoverLevel.cells[2].cover = {type = "Cage"}
  local Board = Match3BoardModel.New(CoverLevel)
  local CoverId = Board.cells[1].cover.id
  local Request = {
    id = CoverId,
    r = 1,
    c = 1,
    source = "coverHop"
  }
  local CoverResolver = require(Match3ModulePath .. "Core/Match3CoverResolver")
  local RandomBefore = Match3Util.Encode(Board.rng)
  if CoverResolver.Hop(Board, Catalog, Request) or RandomBefore ~= Match3Util.Encode(Board.rng) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hit(Board, Catalog, 1, 2)
  if not Board.cells[2].content or not not Board.cells[2].cover then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not CoverResolver.Hop(Board, Catalog, Request) or Board.cells[2].cover.id ~= CoverId then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Mimosa = require(Match3ModulePath .. "Tests/Match3MimosaFixtures")
  local MimosaBoard = Mimosa.Direct(Catalog)
  MimosaBoard.level.edgeObstacles = {
    ["4,2:4,3"] = {
      entity = {type = "Icicle", hp = 1}
    }
  }
  Match3EdgeObstacleResolver.Initialize(MimosaBoard)
  Mimosa.Grow(MimosaBoard, Catalog, Match3Context.New(MimosaBoard, Catalog), Match3DamageResolver.NewRuntime())
  if 1 ~= Mimosa.Count(MimosaBoard) or not not MimosaBoard.cells[24].cover then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BeltLevel = Level(1, 3, "1,1:1,2", 1)
  BeltLevel.cells[3] = {}
  BeltLevel.routes = {
    {
      id = "IceBelt",
      kind = "Transmission",
      bLoop = false,
      carryPolicy = "MovableContents",
      nodes = {
        {r = 1, c = 1},
        {r = 1, c = 2},
        {r = 1, c = 3}
      }
    }
  }
  local BeltBoard = Match3Session.New(BeltLevel, Catalog).board
  local FirstId, SecondId = BeltBoard.cells[1].content.id, BeltBoard.cells[2].content.id
  local Moved = require(Match3ModulePath .. "Core/Match3RouteMotionResolver").Advance(BeltBoard, Catalog, {routeId = "IceBelt"}, {})
  if 1 ~= Moved or BeltBoard.cells[1].content.id ~= FirstId or BeltBoard.cells[3].content.id ~= SecondId then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

local function CheckSessionAndPresentation(Catalog)
  local Source = Level(3, 3, "1,1:1,2", 2)
  local Session = Match3Session.New(Source, Catalog)
  local Config = Match3ConfigLoader.Load()
  local Before = Session:Snapshot()
  local EdgeId = Before.edgeObstacles["1,1:1,2"].entity.id
  local Initial = Match3PresentationPlan.Build(Before, nil, nil, Config, "edge", 0)
  local bFoundEdge = false
  for _, Node in ipairs(Initial.nodes) do
    if Node.entityId == EdgeId then
      bFoundEdge = true
      if 5 ~= Node.layer or Node.bPointerTarget or not not Node.bDraggable then
        return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      Match3Harness.Eq(#Node.position, 2)
      for Index, Expected in ipairs({0.92, 0.04}) do
        local Actual = Node.position[Index]
        if type(Actual) ~= "number" or not (math.abs(Actual - Expected) <= 1.0E-12) then
          return Match3Failure.Reject("\229\134\176\232\190\185\230\152\190\231\164\186\229\157\144\230\160\135\232\182\133\229\135\1861e-12\229\174\185\229\183\174\239\188\140\229\136\134\233\135\143=" .. Index)
        end
      end
      Match3Harness.Eq(Node.cell, {0, 0})
      if Node.label ~= "\229\134\1762" then
        return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if not bFoundEdge then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Inspection = require(Match3ModulePath .. "Diagnostics/Match3Inspector").Describe(Before, 1, 2, Catalog)
  if not Inspection:find("\232\190\185 1,1:1,2", 1, true) or not Inspection:find("blocksCover=true", 1, true) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local StyleDemo = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local AlternateConfig = Match3Util.Copy(Config)
    local Style = AlternateConfig.ObstacleStyles["Obstacle.Icicle.Vertical"]
    local Template = "UMG" == Renderer and StyleDemo.GemsByColor[1] or "Material" == Renderer and StyleDemo.GemsByColor[2] or Style
    Style.Renderer, Style.ResourceId = Renderer, Template.ResourceId
    Style.Material, Style.Widget = Match3Util.Copy(Template.Material), Match3Util.Copy(Template.Widget)
    local Alternate = Match3PresentationPlan.Build(Before, nil, nil, AlternateConfig, "edge-renderer", 0)
    local bFoundAlternate = false
    for _, Node in ipairs(Alternate.nodes) do
      if Node.entityId == EdgeId then
        bFoundAlternate = true
        if Node.renderer ~= Renderer or 5 ~= Node.layer or not not Node.bPointerTarget then
          return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
    if not bFoundAlternate then
      return Match3Failure.Reject("\228\184\137\231\167\141\230\184\178\230\159\147\229\153\168\233\131\189\229\191\133\233\161\187\229\174\158\233\153\133\232\190\147\229\135\186\232\190\185\231\188\152\232\138\130\231\130\185")
    end
  end
  local Probe = Match3Util.Copy(Before)
  Match3ResolveTrace.Begin(Probe, {kind = "test-idle"})
  Match3ResolveTrace.Capture(Probe, "inventory")
  local IdleTrace = Match3ResolveTrace.Finish(Probe, true)
  for _, Record in ipairs(IdleTrace.Records) do
    if 0 ~= #Record.Changes then
      return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Commands = {
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 1
    },
    {
      kind = "item",
      item = "Hammer",
      r = 1,
      c = 2
    }
  }
  local First = Session:Command(Commands[1])
  if not First.ok then
    return Match3Failure.Reject(First.reason)
  end
  local FirstPacket = Match3PresentationPlan.Build(Session.board, Before, First.trace, Config, "edge", 1)
  if 1 ~= #Effects(FirstPacket, "IcicleHit") or 0 ~= #Effects(FirstPacket, "IcicleClear") then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HitPosition = Effects(FirstPacket, "IcicleHit")[1].position
  if 1 ~= HitPosition[1] or 0.5 ~= HitPosition[2] then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Layers = {}
  for _, Node in ipairs(FirstPacket.nodes) do
    if Node.entityId == EdgeId then
      Layers[Node.label] = true
    end
  end
  if not Layers["\229\134\1762"] or not Layers["\229\134\1761"] then
    return Match3Failure.Reject("\230\151\167/\230\150\176\232\128\144\228\185\133\229\191\133\233\161\187\228\191\157\231\149\153\228\184\141\229\144\140\231\148\159\229\145\189\229\145\168\230\156\159\230\160\183\229\188\143")
  end
  local ChangedEdges = 0
  for _, Record in ipairs(First.trace.Records) do
    for _, Change in ipairs(Record.Changes or {}) do
      if Change.Id == EdgeId then
        ChangedEdges = ChangedEdges + 1
      end
    end
  end
  if 1 ~= ChangedEdges then
    return Match3Failure.Reject("\228\184\128\230\172\161\229\135\143\229\177\130\229\143\170\229\186\148\230\156\137\228\184\128\230\172\161\230\157\131\229\168\129\229\143\152\229\140\150")
  end
  local SecondBefore = Session:Snapshot()
  local Second = Session:Command(Commands[2])
  if not Second.ok then
    return Match3Failure.Reject(Second.reason)
  end
  local SecondPacket = Match3PresentationPlan.Build(Session.board, SecondBefore, Second.trace, Config, "edge", 2)
  if 1 ~= #Effects(SecondPacket, "IcicleClear") or not not next(Session.board.edgeObstacles) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Disabled = Match3Util.Copy(Config)
  Disabled.DecorationDensity = 0
  local Basic = Match3PresentationPlan.Build(Session.board, SecondBefore, Second.trace, Disabled, "edge-basic", 2)
  if 0 ~= #Basic.effects or not (#Basic.tracks > 0) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ReboundConfig = Match3ConfigLoader.Load({
    LevelOverrides = {
      Bindings = {
        EntityFeedbackEffectBindings = {
          Icicle = {
            HitEffectId = "ObstacleHit",
            ClearEffectId = "ObstacleClear"
          }
        }
      }
    }
  })
  local Rebound = Match3PresentationPlan.Build(SecondBefore, Before, First.trace, ReboundConfig, "edge-config", 1)
  if 0 ~= #Effects(Rebound, "IcicleHit") or not (#Effects(Rebound, "ObstacleHit") >= 1) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local ReboundClear = Match3PresentationPlan.Build(Session.board, SecondBefore, Second.trace, ReboundConfig, "edge-config", 2)
  if 0 ~= #Effects(ReboundClear, "IcicleClear") or not (#Effects(ReboundClear, "ObstacleClear") >= 1) then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local Unrecorded = Match3Session.New(Source, Catalog)
  for _, Command in ipairs(Commands) do
    local Final, Result = Match3CommandExecutor.Execute(Unrecorded.board, Command, Catalog, false)
    if not Result.ok or not not Result.trace then
      return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Unrecorded.board = Final
  end
  Match3Harness.Eq(Unrecorded:Snapshot(), Session:Snapshot())
  local bMutationObserved = false
  local Animal = Catalog.Get("Entities", "Animal")
  local FailingAnimal = Match3Util.Copy(Animal)
  
  function FailingAnimal.Hit(RuleContext, Entity, Cell, HitRequest)
    bMutationObserved = RuleContext:HasEvent("damaged", "Icicle")
    return Match3Failure.Reject("\230\181\139\232\175\149\239\188\154\232\190\185\231\188\152\231\156\159\229\174\158\229\135\143\229\177\130\228\185\139\229\144\142\229\138\168\231\137\169\229\143\151\229\135\187\230\149\133\233\154\156")
  end
  
  local FailureCatalog = {
    MechanismQueries = Catalog.MechanismQueries,
    MechanismRules = Catalog.MechanismRules
  }
  
  function FailureCatalog.Get(Category, Id)
    if "Entities" == Category and "Animal" == Id then
      return Match3Failure.Expose(FailingAnimal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local Bytes = Match3Util.Encode(Before)
  local Rollback, Failed = Match3CommandExecutor.Execute(Before, Commands[1], FailureCatalog)
  if not bMutationObserved or Failed.ok or Failed.trace or Rollback ~= Before then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Before) ~= Bytes then
    return Match3Failure.Reject("\232\190\185\229\183\178\230\148\185\229\143\152/\229\143\141\233\166\136\229\183\178\232\174\176\229\189\149\229\144\142\228\185\159\229\191\133\233\161\187\229\174\140\230\149\180\229\155\158\230\187\154")
  end
  local LastMoveLevel = Level(1, 3, "1,1:1,2", 1)
  LastMoveLevel.moves = 1
  LastMoveLevel.allowInitialMatches = true
  LastMoveLevel.goals = {
    {
      kind = "EntityClear",
      type = "Icicle",
      count = 1
    }
  }
  for _, Cell in ipairs(LastMoveLevel.cells) do
    Cell.content.color = 1
  end
  local LastMove = Match3Session.New(LastMoveLevel, Catalog)
  local Won = LastMove:Command({
    kind = "swap",
    r = 1,
    c = 2,
    tr = 1,
    tc = 3
  })
  if not Won.ok or LastMove.board.status ~= "won" or 0 ~= LastMove.board.moves then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= LastMove.board.goals[1].progress or 40 ~= LastMove.board.score then
    return Match3Failure.Reject("Tests/Match3EdgeObstacleLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

function Match3EdgeObstacleLifecycleTests.Run(Catalog)
  CheckSwapAndLine(Catalog)
  CheckGravityAndProduction(Catalog)
  CheckOtherMotion(Catalog)
  CheckSessionAndPresentation(Catalog)
end

return Match3Failure.Expose(Match3EdgeObstacleLifecycleTests)
