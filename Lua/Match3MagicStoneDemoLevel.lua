local Match3MagicStoneDemoLevel = {
  schemaVersion = 2,
  id = "MagicStoneDemo",
  rows = 7,
  cols = 7,
  moves = 20,
  seed = 481,
  refill = false,
  allowDeadlock = true,
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Hammer = 99,
    RocketH = 99,
    RocketV = 99,
    Wand = 99,
    ForceSwap = 99,
    Shuffle = 99
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "Wand"
  },
  stars = {
    100,
    500,
    1000
  },
  cells = {}
}
for RowIndex = 1, 7 do
  for ColumnIndex = 1, 7 do
    Match3MagicStoneDemoLevel.cells[(RowIndex - 1) * 7 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex * 2) % 6 + 1
      }
    }
  end
end
for _, Example in ipairs({
  {
    r = 3,
    c = 3,
    hp = 1,
    state = 20
  },
  {
    r = 3,
    c = 5,
    hp = 3,
    state = 10
  },
  {
    r = 5,
    c = 3,
    hp = 3,
    state = 30
  },
  {
    r = 5,
    c = 5,
    hp = 3,
    state = 0
  }
}) do
  Match3MagicStoneDemoLevel.cells[(Example.r - 1) * 7 + Example.c].content = {
    type = "MagicStone",
    hp = Example.hp,
    state = Example.state,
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
end
return Match3MagicStoneDemoLevel
