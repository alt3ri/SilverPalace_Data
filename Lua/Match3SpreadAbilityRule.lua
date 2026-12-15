local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ThrowPriorityAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3ThrowPriorityAbilityRule")
local Match3SpreadAbilityRule = {}

function Match3SpreadAbilityRule.Build(RuleContext, TypeId, SourceProperty)
  local Candidates, Seen, Origins = {}, {}, {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    if Cell.content and (SourceProperty and RuleContext:Query(Cell.r, Cell.c, SourceProperty) or not SourceProperty and Cell.content.type == TypeId) then
      for _, Position in ipairs(RuleContext:Neighbors(Cell.r, Cell.c)) do
        local Target = RuleContext:Get(Position.r, Position.c)
        if Target and not Target.hole and not Target.cover and Target.content and not Target.content.special and RuleContext:Query(Position.r, Position.c, "matchable") and RuleContext:Query(Position.r, Position.c, "movable") then
          local Key = Position.r .. "," .. Position.c
          if not Seen[Key] then
            Candidates[#Candidates + 1] = Position
            Seen[Key] = true
            Origins[Key] = {
              id = Cell.content.id,
              type = Cell.content.type,
              r = Cell.r,
              c = Cell.c
            }
          end
        end
      end
    end
  end
  table.sort(Candidates, function(SourceCell, TargetCell)
    return SourceCell.r == TargetCell.r and SourceCell.c < TargetCell.c or SourceCell.r < TargetCell.r
  end)
  Candidates = Match3ThrowPriorityAbilityRule.BestTier(RuleContext, Candidates, TypeId)
  local EffectRequests = {}
  if #Candidates > 0 then
    EffectRequests[1] = {
      kind = "spread",
      candidates = Candidates,
      origins = Origins,
      type = TypeId
    }
  end
  return EffectRequests
end

return Match3Failure.Expose(Match3SpreadAbilityRule)
