local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AreaVolleyAbilityRule = {}

function Match3AreaVolleyAbilityRule.Validate(Parameters)
  if type(Parameters) ~= "table" then
    return Match3Failure.Reject("AreaVolley\231\188\186\229\176\145\229\143\130\230\149\176")
  end
  for Key in pairs(Parameters) do
    if "count" ~= Key and "rows" ~= Key and "cols" ~= Key and "targetPolicy" ~= Key then
      return Match3Failure.Reject("AreaVolley\230\156\170\231\159\165\229\173\151\230\174\181\239\188\154" .. tostring(Key))
    end
  end
  for _, Field in ipairs({
    "count",
    "rows",
    "cols"
  }) do
    local Maximum = ({
      count = 16,
      rows = 30,
      cols = 9
    })[Field]
    local Value = Parameters[Field]
    if not (type(Value) == "number" and 0 == Value % 1 and Value >= 1) or not (Maximum >= Value) then
      return Match3Failure.Reject("AreaVolley." .. Field .. "\233\157\158\230\179\149")
    end
  end
  if Parameters.targetPolicy ~= "SeededLegalV1" then
    return Match3Failure.Reject("AreaVolley.targetPolicy\229\191\133\233\161\187\230\152\190\229\188\143SeededLegalV1\239\188\155\229\142\159\231\137\136\230\157\131\233\135\141\230\156\170\231\161\174\232\174\164")
  end
end

function Match3AreaVolleyAbilityRule.Build(RuleContext, Entity, Origin, Parameters)
  Match3AreaVolleyAbilityRule.Validate(Parameters)
  local Requests = {
    {
      kind = "areaVolley",
      r = Origin.r,
      c = Origin.c,
      id = Entity.id,
      count = Parameters.count,
      rows = Parameters.rows,
      cols = Parameters.cols,
      targetPolicy = Parameters.targetPolicy,
      bindingId = Entity.type
    }
  }
  return Requests
end

return Match3Failure.Expose(Match3AreaVolleyAbilityRule)
