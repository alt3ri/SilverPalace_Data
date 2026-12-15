local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BirdFlightScenario = {}

function Match3BirdFlightScenario.Build(Kind, bReverse)
  local Allowed = {
    Bird = true,
    BirdAnimal = true,
    BirdLine = true,
    BirdBomb = true,
    BirdBird = true,
    BirdChain = true,
    NoTargets = true
  }
  if not Allowed[Kind] then
    return Match3Failure.Reject("\230\156\170\231\159\165\233\173\148\229\138\155\233\184\159\233\163\158\232\161\140\229\156\186\230\153\175\239\188\154" .. tostring(Kind))
  end
  local Level = {
    schemaVersion = 2,
    id = "BirdFlight." .. Kind,
    rows = 1,
    cols = 7,
    moves = 10,
    seed = 1729,
    refill = false,
    allowDeadlock = true,
    goals = {
      {
        kind = "EntityClear",
        type = "Snow",
        count = 99
      }
    },
    items = {Hammer = 2},
    cells = {
      {
        content = {type = "Animal", color = 1}
      },
      {
        content = {
          type = "Animal",
          color = 6,
          special = "Bird"
        }
      },
      {
        content = {type = "Animal", color = 3}
      },
      {
        content = {type = "Animal", color = 1}
      },
      {hole = true},
      {
        content = {type = "Snow", hp = 5}
      },
      {
        content = {type = "Animal", color = 1}
      }
    }
  }
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 1,
    c = 2
  }
  if "Bird" ~= Kind and "BirdChain" ~= Kind then
    local SpecialByKind = {
      BirdLine = "LineV",
      BirdBomb = "Bomb",
      BirdBird = "Bird",
      NoTargets = "LineV"
    }
    Level.cells[3].content = {
      type = "Animal",
      color = 1,
      special = SpecialByKind[Kind]
    }
    Command = bReverse and {
      kind = "swap",
      r = 1,
      c = 3,
      tr = 1,
      tc = 2
    } or {
      kind = "swap",
      r = 1,
      c = 2,
      tr = 1,
      tc = 3
    }
  end
  if "BirdChain" == Kind then
    Level.cells[4].content.special = "Bomb"
  elseif "NoTargets" == Kind then
    for _, Column in ipairs({
      1,
      4,
      7
    }) do
      Level.cells[Column].content.color = 2
    end
  end
  return Level, Command
end

return Match3Failure.Expose(Match3BirdFlightScenario)
