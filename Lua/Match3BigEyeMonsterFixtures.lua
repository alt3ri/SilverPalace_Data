local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BigEyeMonsterFixtures = {}

function Match3BigEyeMonsterFixtures.Entity(Hp, Color, ReleasePolicy)
  local EntitySpec = {
    type = "BigEyeMonster",
    hp = Hp or 4,
    color = Color or 1,
    selectionPolicy = "RowMajorV1",
    lineSpecials = {"LineH", "LineV"},
    releasePolicy = ReleasePolicy or "KeepAndRechargeV1",
    activationScope = "CommandV1"
  }
  return EntitySpec
end

function Match3BigEyeMonsterFixtures.Level(Hp, Color, ReleasePolicy)
  local Level = {
    schemaVersion = 2,
    id = "BigEyeMonsterFixture",
    rows = 7,
    cols = 7,
    moves = 20,
    seed = 391,
    refill = false,
    allowDeadlock = true,
    cells = {},
    goals = {
      {kind = "Score", count = 999999}
    },
    stars = {
      100,
      500,
      1000
    },
    items = {
      Hammer = 99,
      ForceSwap = 99,
      RocketH = 99,
      RocketV = 99
    },
    itemSlots = {
      "Hammer",
      "ForceSwap",
      "RocketH",
      "RocketV"
    }
  }
  for Index = 1, 49 do
    Level.cells[Index] = {
      content = {type = "Snow", hp = 5}
    }
  end
  Level.cells[25].content = Match3BigEyeMonsterFixtures.Entity(Hp, Color, ReleasePolicy)
  for _, Index in ipairs({
    1,
    10,
    19,
    29
  }) do
    Level.cells[Index].content = {
      type = "Animal",
      color = Color or 1
    }
  end
  return Level
end

return Match3Failure.Expose(Match3BigEyeMonsterFixtures)
