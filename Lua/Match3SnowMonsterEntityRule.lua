local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3IndependentPartTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3IndependentPartTraitRule")
local Match3SnowMonsterEntityRule = {
  traits = {
    "AdjacentHit",
    "IndependentPart"
  },
  attackTarget = true,
  segmentedFootprintDamage = true,
  footprints = {
    [0] = {rows = 2, cols = 2}
  },
  configFields = {targetPolicy = true},
  runtimeFields = {partCleared = true}
}

function Match3SnowMonsterEntityRule.Validate(Entity)
  if Entity.targetPolicy ~= "SeededLegalV1" then
    return Match3Failure.Reject("SnowMonster.targetPolicy\229\191\133\233\161\187\230\152\190\229\188\143SeededLegalV1\239\188\155\229\142\159\231\137\136\233\128\137\231\130\185\230\157\131\233\135\141\230\156\170\231\161\174\232\174\164")
  end
  if Entity.partCleared ~= nil and Entity.partCleared ~= true then
    return Match3Failure.Reject("SnowMonster.partCleared\228\187\133\232\191\144\232\161\140\230\128\129true")
  end
  if nil ~= Entity.hp or nil ~= Entity.color or nil ~= Entity.special or nil ~= Entity.throwCount then
    return Match3Failure.Reject("SnowMonster\230\151\160\229\133\177\231\148\168\232\128\144\228\185\133/\229\138\168\231\137\169\233\162\156\232\137\178/\231\137\185\230\174\138/\230\138\149\230\148\190")
  end
end

function Match3SnowMonsterEntityRule.Query(Property, PartEntity)
  if "attackTarget" == Property then
    return PartEntity.partCleared ~= true
  end
end

function Match3SnowMonsterEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  return Match3IndependentPartTraitRule.Hit(Entity)
end

function Match3SnowMonsterEntityRule.HitPart(RuleContext, HeadEntity, PartEntity, Cell, HitRequest)
  return Match3IndependentPartTraitRule.Hit(PartEntity)
end

function Match3SnowMonsterEntityRule.Stable(RuleContext, Entity, Cell)
  local Sources = {}
  for _, Candidate in ipairs(RuleContext:Cells()) do
    local Head = Candidate.content
    if Head and Head.type == Entity.type then
      local Parts = RuleContext:Footprint(Candidate.r, Candidate.c, "content")
      local bReady = true
      local Identities = {}
      for _, Part in ipairs(Parts) do
        bReady = bReady and Part.entity.partCleared == true
        Identities[#Identities + 1] = {
          r = Part.r,
          c = Part.c,
          id = Part.entity.id
        }
      end
      if bReady then
        Sources[#Sources + 1] = {
          r = Candidate.r,
          c = Candidate.c,
          id = Head.id,
          parts = Identities
        }
      end
    end
  end
  local Requests = {}
  if #Sources > 0 and Sources[1].id == Entity.id then
    Requests[1] = {
      kind = "footprintAbility",
      r = Cell.r,
      c = Cell.c,
      id = Entity.id,
      sources = Sources,
      ability = #Sources > 1 and "FullBoardAttack" or "AreaVolley",
      parameters = 1 == #Sources and {
        count = 4,
        rows = 2,
        cols = 3,
        targetPolicy = Entity.targetPolicy
      } or nil
    }
  end
  return Requests
end

return Match3Failure.Expose(Match3SnowMonsterEntityRule)
