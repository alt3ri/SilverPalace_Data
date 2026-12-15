local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3EdgeObstacleResolver = require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver")
local Match3Playfield = require(Match3ModulePath .. "Core/Match3Playfield")
local Match3GravityResolver = {}

function Match3GravityResolver.Resolve(Board, Catalog, RuleContext)
  local bChanged = false
  Board.production = Board.production or {}
  local Portal, Rope, Collector = Catalog.Get("Mechanisms", "Portal"), Catalog.Get("Mechanisms", "Rope"), Catalog.Get("Mechanisms", "Collector")
  for Iteration = 1, #Board.cells * 4 + 16 do
    local bDirty = false
    local Incoming = {}
    for _, Cell in ipairs(Board.cells) do
      local TargetRowIndex, TargetColumnIndex = Portal.Destination(Board.level, Cell.r, Cell.c)
      local Target = Match3BoardModel.GetPlayable(Board, TargetRowIndex, TargetColumnIndex)
      if Target and not Target.hole and not Cell.hole and Match3Playfield.IsActive(Board, Cell) and not Rope.Blocks(Board.level, Cell.r, Cell.c, TargetRowIndex, TargetColumnIndex) then
        Incoming[(TargetRowIndex - 1) * Board.cols + TargetColumnIndex] = true
      end
    end
    for Index = #Board.cells, 1, -1 do
      local Cell = Board.cells[Index]
      local Entity = Cell.content
      if Entity and Match3BoardModel.Query(Board, Cell, "collectible", Catalog) and Collector.Accepts(Board.level, Cell, Entity) then
        Cell.content = nil
        bDirty = true
        Match3GoalTracker.Emit(Board, Catalog, {
          kind = "collected",
          type = Entity.type,
          id = Entity.id,
          r = Cell.r,
          c = Cell.c
        })
        Match3GoalTracker.AddScore(Board, Catalog, 100)
        Match3ResolveTrace.Capture(Board, "collect", {
          EntityId = Entity.id
        })
      end
      Entity = Cell.content
      if Entity and Match3BoardModel.Query(Board, Cell, "movable", Catalog) then
        local TargetRowIndex, TargetColumnIndex = Portal.Destination(Board.level, Cell.r, Cell.c)
        local Target = Match3BoardModel.Get(Board, TargetRowIndex, TargetColumnIndex)
        local bPortal = nil ~= (Board.level.portals or {})[Cell.r .. "," .. Cell.c]
        if Target and Match3BoardModel.CanMoveContent(Board, Cell, Target, Catalog) and not Rope.Blocks(Board.level, Cell.r, Cell.c, TargetRowIndex, TargetColumnIndex) and not Match3EdgeObstacleResolver.Blocks(Board, Catalog, Cell.r, Cell.c, TargetRowIndex, TargetColumnIndex, "blocksFall") and (not bPortal or not Match3EdgeObstacleResolver.BlocksEntry(Board, Target)) then
          local FollowingCover = Match3BoardModel.MoveContent(Board, Cell, Target, Catalog)
          bDirty = true
          Match3GoalTracker.Emit(Board, Catalog, {
            kind = "moved",
            id = Entity.id,
            r = Cell.r,
            c = Cell.c,
            tr = TargetRowIndex,
            tc = TargetColumnIndex
          })
          if FollowingCover then
            Match3GoalTracker.Emit(Board, Catalog, {
              kind = "moved",
              id = FollowingCover.id,
              slot = "cover",
              r = Cell.r,
              c = Cell.c,
              tr = TargetRowIndex,
              tc = TargetColumnIndex,
              followsEntityId = Entity.id
            })
          end
          Match3ResolveTrace.Capture(Board, "move", {
            EntityId = Entity.id,
            bPortal = TargetRowIndex ~= Cell.r + 1 or TargetColumnIndex ~= Cell.c
          })
        end
      end
    end
    if Board.level.refill ~= false then
      for Index, Cell in ipairs(Board.cells) do
        local Producer = (Board.level.producers or {})[Cell.r .. "," .. Cell.c]
        if Match3BoardModel.CanReceiveContent(Board, Cell, Catalog) and (Producer or not Incoming[Index] and Board.level.producerPolicy ~= "ExplicitMouthsV1") and not Match3EdgeObstacleResolver.BlocksGeneration(Board, Catalog, Cell) and not require(Match3ModulePath .. "Core/Match3RouteQueueResolver").BlocksGeneration(Board, Cell) then
          local Spec, Index, SharedRuleId
          if Producer then
            local Key = Cell.r .. "," .. Cell.c
            local bPrefixFinished = nil == Producer.queue
            if Producer.queue then
              local State = Board.production[Key] or {
                cursor = 1,
                counts = {}
              }
              Board.production[Key] = State
              Spec, Index = Catalog.Get("Mechanisms", "Producer").Choose(RuleContext, Producer, State)
              if Spec then
                Spec = require(Match3ModulePath .. "Rules/Mechanisms/Match3ProducerColorSelectionRule").Resolve(Board, Producer.queue[Index], Catalog)
                Catalog.Get("Mechanisms", "Producer").Commit(Producer, State, Index)
              end
              bPrefixFinished = Producer.queuePolicy == "FiniteSequenceV1" and (State.completedCycles or 0) >= Producer.cycleTimes
            end
            if not Spec and Producer.sharedGroup and bPrefixFinished then
              SharedRuleId = require(Match3ModulePath .. "Core/Match3SharedProductionResolver").Choose(Board, Producer.sharedGroup)
              if SharedRuleId then
                Spec = require(Match3ModulePath .. "Rules/Mechanisms/Match3ProducerColorSelectionRule").Resolve(Board, Board.level.sharedProduction.rules[SharedRuleId].recipe, Catalog)
              end
            end
          end
          if not Spec then
            local Weights = Board.level.colorWeights or {
              1,
              1,
              1,
              1,
              1,
              1
            }
            local Total = 0
            for _, Weight in ipairs(Weights) do
              Total = Total + Weight
            end
            local Pick = Match3Random.Index(Board.rng, Total)
            local Color = 1
            while Pick > Weights[Color] do
              Pick = Pick - Weights[Color]
              Color = Color + 1
            end
            Spec = {type = "Animal", color = Color}
          end
          Cell.content = Match3BoardModel.Entity(Board, Match3Util.Copy(Spec))
          if SharedRuleId then
            require(Match3ModulePath .. "Core/Match3SharedProductionResolver").Commit(Board, Cell.r .. "," .. Cell.c, SharedRuleId, Cell.content.id)
          end
          bDirty = true
          Match3GoalTracker.Emit(Board, Catalog, {
            kind = "spawned",
            id = Cell.content.id,
            r = Cell.r,
            c = Cell.c,
            type = Cell.content.type,
            productionRuleId = SharedRuleId
          })
          Match3ResolveTrace.Capture(Board, "spawn", {
            EntityId = Cell.content.id
          })
        end
      end
    end
    bChanged = bChanged or bDirty
    if not bDirty then
      return bChanged
    end
  end
  return Match3Failure.Reject("\230\142\137\232\144\189/\230\148\182\233\155\134/\231\148\159\228\186\167\230\156\170\231\168\179\229\174\154\239\188\140\230\163\128\230\159\165\230\139\147\230\137\145\228\184\142\230\138\149\230\148\190\228\184\138\233\153\144")
end

return Match3Failure.Expose(Match3GravityResolver)
