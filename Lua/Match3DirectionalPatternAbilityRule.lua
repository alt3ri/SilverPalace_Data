local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3EntitySpecValidator = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3EntitySpecValidator")
local Match3DirectionalPatternAbilityRule = {}

function Match3DirectionalPatternAbilityRule.Validate(Offsets)
  Match3EntitySpecValidator.CheckArray(Offsets, 1, 81, "DirectionalPattern.offsets")
  local Seen = {}
  for _, Offset in ipairs(Offsets) do
    Match3EntitySpecValidator.CheckArray(Offset, 2, 2, "DirectionalPattern.offset")
    for _, Value in ipairs(Offset) do
      if type(Value) ~= "number" or 0 ~= Value % 1 or not (math.abs(Value) <= 8) then
        return Match3Failure.Reject("\230\150\185\229\144\145\229\129\143\231\167\187\229\191\133\233\161\187\228\184\186-8\229\136\1768\230\149\180\230\149\176\230\160\188")
      end
    end
    local Key = Offset[1] .. "," .. Offset[2]
    if 0 == Offset[1] and 0 == Offset[2] or not not Seen[Key] then
      return Match3Failure.Reject("\230\150\185\229\144\145\229\129\143\231\167\187\233\135\141\229\164\141\230\136\150\229\140\133\229\144\171\232\135\170\232\186\171\230\160\188")
    end
    Seen[Key] = true
  end
end

function Match3DirectionalPatternAbilityRule.Build(RuleContext, Origin, Offsets, Direction, EntityId)
  Match3DirectionalPatternAbilityRule.Validate(Offsets)
  if 0 ~= Direction and 10 ~= Direction and 20 ~= Direction and 30 ~= Direction then
    return Match3Failure.Reject("\230\150\185\229\144\145\229\191\133\233\161\187\228\184\1860/10/20/30")
  end
  local Positions = {
    {0, 0}
  }
  for _, Offset in ipairs(Offsets) do
    Positions[#Positions + 1] = {
      Offset[1],
      Offset[2]
    }
  end
  local Cells = {}
  for _, Offset in ipairs(Positions) do
    local RowOffset, ColumnOffset = Offset[1], Offset[2]
    for _ = 1, Direction / 10 do
      RowOffset, ColumnOffset = ColumnOffset, -RowOffset
    end
    local Cell = RuleContext:Get(Origin.r + RowOffset, Origin.c + ColumnOffset)
    if Cell and not Cell.hole then
      Cells[#Cells + 1] = {
        r = Cell.r,
        c = Cell.c
      }
    end
  end
  table.sort(Cells, function(First, Second)
    return First.r < Second.r or First.r == Second.r and First.c < Second.c
  end)
  return RuleContext:Attack(Cells, "special", {
    Origin = Origin,
    EntityId = EntityId,
    ExcludedEntityId = EntityId
  })
end

return Match3Failure.Expose(Match3DirectionalPatternAbilityRule)
