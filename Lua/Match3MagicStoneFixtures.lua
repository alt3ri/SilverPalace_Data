local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3MagicStoneFixtures = {}

function Match3MagicStoneFixtures.Entity(Hp, Direction)
  local EntitySpec = {
    type = "MagicStone",
    hp = Hp or 3,
    state = Direction or 0,
    activationScope = "CommandV1",
    attackOffsets = {
      {-1, -1},
      {-1, 0},
      {-1, 1},
      {-2, -2},
      {-2, -1},
      {-2, 0},
      {-2, 1},
      {-2, 2}
    }
  }
  return EntitySpec
end

function Match3MagicStoneFixtures.Level(Hp, Direction)
  local Level = {
    schemaVersion = 2,
    id = "MagicStoneFixture",
    rows = 7,
    cols = 7,
    moves = 10,
    seed = 481,
    refill = false,
    allowDeadlock = true,
    goals = {
      {kind = "Score", count = 999999}
    },
    items = {
      Hammer = 99,
      RocketH = 99,
      RocketV = 99
    },
    itemSlots = {
      "Hammer",
      "RocketH",
      "RocketV"
    },
    stars = {
      100,
      500,
      1000
    },
    cells = {}
  }
  for Index = 1, 49 do
    Level.cells[Index] = {
      content = {type = "Snow", hp = 5}
    }
  end
  Level.cells[25].content = Match3MagicStoneFixtures.Entity(Hp, Direction)
  return Level
end

return Match3Failure.Expose(Match3MagicStoneFixtures)
