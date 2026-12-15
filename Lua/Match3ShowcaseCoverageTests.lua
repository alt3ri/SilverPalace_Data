local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3RouteQueueResolver = require(Match3ModulePath .. "Core/Match3RouteQueueResolver")
local Match3ShowcaseCoverageTests = {}

function Match3ShowcaseCoverageTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local Covered = {
    Entities = {},
    Specials = {},
    Mechanisms = {}
  }
  local Colors = {}
  
  local function ObserveEntity(Entity, NodeIds, LevelId)
    if not NodeIds[Entity.id] then
      return Match3Failure.Reject("\229\177\149\231\164\186\229\174\158\228\189\147\230\178\161\230\156\137\229\142\159\231\148\159\232\138\130\231\130\185\239\188\154" .. LevelId .. "/" .. Entity.type)
    end
    Covered.Entities[Entity.type] = LevelId
    if Entity.special then
      Covered.Specials[Entity.special] = LevelId
    end
    if Entity.type == "Animal" then
      Colors[Entity.color] = true
    end
  end
  
  for _, Entry in ipairs(Match3LevelRepository.List()) do
    if Entry.Module then
      local Session = Match3Session.New(Match3LevelRepository.Load(Entry.Id), Catalog)
      if Entry.Id == "MimosaDemo" then
        local Result = Session:Command({
          kind = "swap",
          r = 1,
          c = 2,
          tr = 2,
          tc = 2
        })
        if not Result.ok then
          return Match3Failure.Reject(Result.reason)
        end
      end
      local Board = Session.board
      local Snapshot = Match3PresentationPlan.Build(Board, nil, nil, Config, "showcase." .. Entry.Id, 0)
      if Board.digState then
        if Snapshot.camera.offsetRows ~= Board.digState.topRow - 1 or Snapshot.camera.bAllowManualScroll or 0 ~= #Snapshot.cameraTracks then
          return Match3Failure.Reject("Tests/Match3ShowcaseCoverageTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        Covered.Mechanisms.DigWindow = Entry.Id
      end
      local NodeIds = {}
      for _, Node in ipairs(Snapshot.nodes) do
        if Node.entityId > 0 then
          NodeIds[Node.entityId] = true
        end
      end
      for _, Cell in ipairs(require(Match3ModulePath .. "Core/Match3Playfield").Cells(Board)) do
        for _, Slot in ipairs({
          "underlay",
          "ground",
          "content",
          "cover"
        }) do
          if Cell[Slot] then
            ObserveEntity(Cell[Slot], NodeIds, Entry.Id)
          end
        end
      end
      for _, Edge in pairs(Board.edgeObstacles or {}) do
        if require(Match3ModulePath .. "Core/Match3EdgePlayfield").IsActive(Board, Edge) then
          ObserveEntity(Edge.entity, NodeIds, Entry.Id)
        elseif NodeIds[Edge.entity.id] then
          return Match3Failure.Reject("\233\154\144\232\151\143\232\190\185\231\188\152\228\184\141\229\190\151\229\184\184\233\169\187\239\188\154" .. Entry.Id)
        end
      end
      for _, State in ipairs(Match3RouteQueueResolver.States(Board)) do
        if require(Match3ModulePath .. "Core/Match3Playfield").IsActive(Board, {
          r = State.Row,
          c = State.Column
        }) then
          ObserveEntity(State.Entity, NodeIds, Entry.Id)
        elseif NodeIds[State.Entity.id] then
          return Match3Failure.Reject("\233\154\144\232\151\143\232\183\175\231\186\191\229\155\186\229\174\154\232\138\130\231\130\185\228\184\141\229\190\151\229\184\184\233\169\187\239\188\154" .. Entry.Id)
        end
      end
      for _, Route in ipairs(Board.level.routes or {}) do
        Covered.Mechanisms[Route.kind] = Entry.Id
      end
      for _, Initializer in ipairs(Board.initializationResults or {}) do
        Covered.Mechanisms[Initializer.kind] = Entry.Id
      end
      for Field, MechanismId in pairs({
        ropes = "Rope",
        portals = "Portal",
        producers = "Producer",
        collectors = "Collector"
      }) do
        if next(Board.level[Field] or {}) then
          Covered.Mechanisms[MechanismId] = Entry.Id
        end
      end
      for _, Node in ipairs(Snapshot.nodes) do
        if Node.styleSource == "Mechanism.AttackRestriction" then
          Covered.Mechanisms.AttackRestriction = Entry.Id
        elseif Node.styleSource == "Mechanism.ThrowRestriction" then
          Covered.Mechanisms.ThrowRestriction = Entry.Id
        end
      end
      for _, Producer in pairs(Board.level.producers or {}) do
        for _, QueueEntry in ipairs(Producer.queue or {}) do
          if QueueEntry.aliveMax ~= nil or nil ~= QueueEntry.totalMax then
            Covered.Mechanisms.SpawnLimit = Entry.Id
          end
        end
        if Producer.sharedGroup then
          if not Board.sharedProductionState or not Board.level.sharedProduction.groups[Producer.sharedGroup] then
            return Match3Failure.Reject("\229\133\177\228\186\171\231\148\159\230\136\144\229\143\163\229\191\133\233\161\187\229\156\168\231\156\159\229\174\158Session\228\184\173\229\187\186\231\171\139\231\138\182\230\128\129\229\146\140\230\156\137\230\149\136\229\188\149\231\148\168")
          end
          Covered.Mechanisms.SharedProduction = Entry.Id
        end
      end
    end
  end
  for _, Feature in ipairs(Catalog.List()) do
    local Category = Covered[Feature.category]
    if Category and not Category[Feature.id] then
      return Match3Failure.Reject("\230\179\168\229\134\140\229\138\159\232\131\189\231\188\186\229\176\145\233\161\181\233\157\162\229\143\175\232\190\190\231\156\159\229\174\158\230\161\136\228\190\139\239\188\154" .. Feature.category .. "/" .. Feature.id)
    end
  end
  for ColorId = 1, 6 do
    if not Colors[ColorId] then
      return Match3Failure.Reject("\233\161\181\233\157\162\230\161\136\228\190\139\231\188\186\229\176\145\231\156\159\229\174\158\233\162\156\232\137\178\239\188\154" .. ColorId)
    end
  end
end

return Match3Failure.Expose(Match3ShowcaseCoverageTests)
