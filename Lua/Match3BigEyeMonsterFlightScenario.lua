local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Fixtures = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Tests/Match3BigEyeMonsterFixtures")
local Match3BigEyeMonsterFlightScenario = {}

function Match3BigEyeMonsterFlightScenario.Build(Kind)
  local Allowed = {
    Normal = true,
    Remove = true,
    Falling = true,
    Pair = true,
    NoTargets = true,
    OneTarget = true
  }
  if not Allowed[Kind] then
    return Match3Failure.Reject("\230\156\170\231\159\165\229\164\167\231\156\188\228\187\148\233\163\158\232\161\140\229\156\186\230\153\175\239\188\154" .. tostring(Kind))
  end
  local Level = Match3Fixtures.Level(1, 1, "Remove" == Kind and "RemoveOnReleaseV1" or "KeepAndRechargeV1")
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }
  if "Falling" == Kind then
    Level.cells[32].content = nil
  elseif "Pair" == Kind then
    Level.cells[32].content = Match3Fixtures.Entity(1)
    for _, Index in ipairs({
      1,
      3,
      5,
      15,
      19,
      35
    }) do
      Level.cells[Index].content = {type = "Animal", color = 1}
    end
    Command = {
      kind = "item",
      item = "RocketV",
      r = 1,
      c = 4
    }
  elseif "NoTargets" == Kind or "OneTarget" == Kind then
    for Index, CellIndex in ipairs({
      1,
      10,
      19,
      29
    }) do
      if "NoTargets" == Kind or Index > 1 then
        Level.cells[CellIndex].content = {type = "Snow", hp = 5}
      end
    end
  end
  return Level, Command
end

return Match3Failure.Expose(Match3BigEyeMonsterFlightScenario)
