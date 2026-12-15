local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Fixtures = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Tests/Match3MagicStoneFixtures")
local Match3MagicStoneFlightScenario = {}

function Match3MagicStoneFlightScenario.Build(Kind)
  local Directions = {
    Up = 0,
    Right = 10,
    Down = 20,
    Left = 30
  }
  local Allowed = {
    Clipped = true,
    SelfOnly = true,
    Ice = true,
    Pair = true,
    Chain = true
  }
  if nil == Directions[Kind] and not Allowed[Kind] then
    return Match3Failure.Reject("\230\156\170\231\159\165\233\173\148\230\179\149\231\159\179\228\188\160\230\146\173\229\156\186\230\153\175\239\188\154" .. tostring(Kind))
  end
  local Level = Match3Fixtures.Level(1, Directions[Kind] or "Pair" == Kind and 10 or 0)
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }
  if "Clipped" == Kind then
    Level.cells[25].content = {type = "Snow", hp = 5}
    Level.cells[9].content = Match3Fixtures.Entity(1, 0)
    Level.cells[1] = {hole = true}
    Command.r, Command.c = 2, 2
  elseif "SelfOnly" == Kind then
    for Index = 1, 24 do
      Level.cells[Index] = {hole = true}
    end
  elseif "Ice" == Kind then
    Level.cells[25].ground = {type = "Ice", hp = 3}
  elseif "Pair" == Kind then
    Level.cells[27].content = Match3Fixtures.Entity(1, 30)
  elseif "Chain" == Kind then
    Level.cells[11].content = {
      type = "Animal",
      color = 1,
      special = "Bomb"
    }
  end
  return Level, Command
end

return Match3Failure.Expose(Match3MagicStoneFlightScenario)
