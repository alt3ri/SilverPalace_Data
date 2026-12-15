local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3SpawnResolver = require(Match3ModulePath .. "Core/Match3SpawnResolver")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3CoverResolver = {}

local function Neighbors(Board, Catalog, Origin)
  local Targets = {}
  local Rope = Catalog.Get("Mechanisms", "Rope")
  for _, Offset in ipairs({
    {-1, 0},
    {0, -1},
    {0, 1},
    {1, 0}
  }) do
    local Target = Match3BoardModel.Get(Board, Origin.r + Offset[1], Origin.c + Offset[2])
    if Target and not Target.hole and not Target.cover and Match3BoardModel.Query(Board, Target, "coverHost", Catalog) and not Rope.Blocks(Board.level, Origin.r, Origin.c, Target.r, Target.c) and not require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").Blocks(Board, Catalog, Origin.r, Origin.c, Target.r, Target.c, "blocksCover") then
      Targets[#Targets + 1] = Target
    end
  end
  return Targets
end

function Match3CoverResolver.Hop(Board, Catalog, Effect)
  local Origin = Match3BoardModel.Get(Board, Effect.r, Effect.c)
  local Entity = Origin and Origin.cover
  if not Entity or Entity.id ~= Effect.id then
    return false
  end
  local Targets = Neighbors(Board, Catalog, Origin)
  if 0 == #Targets then
    return false
  end
  local Target = Targets[Match3Random.Index(Board.rng, #Targets)]
  local FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
    FeedbackKind = "Move",
    Source = Effect.source,
    State = {
      Entity = Entity,
      Row = Origin.r,
      Column = Origin.c,
      Slot = "cover"
    }
  })
  Origin.cover, Target.cover = nil, Entity
  Match3GoalTracker.Emit(Board, Catalog, {
    kind = "coverMoved",
    id = Entity.id,
    type = Entity.type,
    r = Origin.r,
    c = Origin.c,
    tr = Target.r,
    tc = Target.c
  })
  Match3ResolveTrace.Capture(Board, "hopCover", {
    EntityId = Entity.id,
    FeedbackSequence = FeedbackSequence
  })
  return true
end

function Match3CoverResolver.Split(Board, Catalog, Effect)
  Match3EntitySpecValidator.Check(Effect.spec, "cover", Catalog)
  local Origin = Match3BoardModel.Get(Board, Effect.r, Effect.c)
  local Entity = Origin and Origin.cover
  if not (Entity and Entity.id == Effect.id and Origin.content) or Origin.content.id ~= Effect.hostId then
    return 0
  end
  if not Match3BoardModel.Query(Board, Origin, "coverHost", Catalog) then
    return Match3Failure.Reject("\229\136\134\232\163\130\230\157\165\230\186\144\229\174\191\228\184\187\228\184\141\229\133\188\229\174\185")
  end
  Origin.cover = nil
  Match3GoalTracker.Emit(Board, Catalog, {
    kind = "removed",
    id = Entity.id,
    type = Entity.type,
    r = Origin.r,
    c = Origin.c,
    source = Effect.source
  })
  Match3ResolveTrace.Capture(Board, "release", {
    EntityId = Entity.id,
    Source = Effect.source
  })
  if not Match3SpawnResolver.PlaceCover(Board, Catalog, Origin, Effect.spec, Effect) then
    return Match3Failure.Reject("\229\142\159\230\160\188\232\189\172\230\141\162\229\164\177\232\180\165")
  end
  local Count = 1
  local Targets = Neighbors(Board, Catalog, Origin)
  if #Targets > 0 then
    local Target = Targets[Match3Random.Index(Board.rng, #Targets)]
    if not Match3SpawnResolver.PlaceCover(Board, Catalog, Target, Effect.spec, Effect) then
      return Match3Failure.Reject("\233\130\187\230\160\188\232\189\172\230\141\162\229\164\177\232\180\165")
    end
    Count = Count + 1
  end
  return Count
end

return Match3Failure.Expose(Match3CoverResolver)
