local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BirdBirdComboRule = {}

function Match3BirdBirdComboRule.Build(RuleContext)
  local AttackMetadata = {
    LayerPolicy = "CoverAndContentV1",
    AttackClass = "Crush"
  }
  local Targets = {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    if not Cell.hole then
      Targets[#Targets + 1] = Cell
    end
  end
  return RuleContext:Attack(Targets, "special", AttackMetadata)
end

return Match3Failure.Expose(Match3BirdBirdComboRule)
