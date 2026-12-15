local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ThrowPriorityAbilityRule = {}

local function GroupCandidates(RuleContext, Candidates, SourceType)
  local Tiers = {
    {},
    {}
  }
  for _, Position in ipairs(Candidates) do
    local Priority = SourceType and RuleContext:GetThrowPriority(Position.r, Position.c, SourceType) or 0
    if 0 ~= Priority and 1 ~= Priority then
      return Match3Failure.Reject("\230\138\149\230\148\190\228\188\152\229\133\136\229\177\130\229\191\133\233\161\187\228\184\1860\230\136\1501")
    end
    local Tier = Tiers[Priority + 1]
    Tier[#Tier + 1] = Position
  end
  return Tiers
end

function Match3ThrowPriorityAbilityRule.Order(RuleContext, Candidates, SourceType)
  local Tiers = GroupCandidates(RuleContext, Candidates, SourceType)
  local OrderedCandidates = {}
  for _, Tier in ipairs(Tiers) do
    for _, Position in ipairs(Tier) do
      OrderedCandidates[#OrderedCandidates + 1] = Position
    end
  end
  return OrderedCandidates
end

function Match3ThrowPriorityAbilityRule.BestTier(RuleContext, Candidates, SourceType)
  local Tiers = GroupCandidates(RuleContext, Candidates, SourceType)
  return #Tiers[1] > 0 and Tiers[1] or Tiers[2]
end

return Match3Failure.Expose(Match3ThrowPriorityAbilityRule)
