local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3CupboardFixtures = {}

function Match3CupboardFixtures.Level(Policy, Hp, State)
  local Level = {
    schemaVersion = 2,
    rows = 4,
    cols = 4,
    moves = 10,
    seed = 611,
    refill = false,
    allowDeadlock = true,
    cells = {},
    goals = {
      {
        kind = "EntityClear",
        type = "Cupboard",
        count = 99
      },
      {
        kind = "LayerClear",
        type = "Cupboard",
        count = 99
      }
    },
    items = {
      Hammer = 99,
      RocketH = 99,
      RocketV = 99
    }
  }
  for RowIndex = 1, 4 do
    for ColumnIndex = 1, 4 do
      Level.cells[(RowIndex - 1) * 4 + ColumnIndex] = {
        content = {
          type = "Animal",
          color = (RowIndex + ColumnIndex * 2) % 6 + 1
        }
      }
    end
  end
  Level.cells[6].content = {
    type = "Cupboard",
    hp = Hp,
    state = State,
    openingPolicy = Policy,
    cupboardDogAmount = 0
  }
  for _, Index in ipairs({
    7,
    10,
    11
  }) do
    Level.cells[Index].content = {
      type = "Body",
      headItemType = "Cupboard",
      headPos = {r = 2, c = 2}
    }
  end
  return Level
end

return Match3Failure.Expose(Match3CupboardFixtures)
