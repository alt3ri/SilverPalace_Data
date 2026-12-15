local Match3MimosaDemoLevel = {
  schemaVersion = 2,
  id = "MimosaDemo",
  rows = 7,
  cols = 7,
  moves = 30,
  seed = 466,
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
    RocketH = 99,
    RocketV = 99,
    ForceSwap = 99,
    Shuffle = 99,
    Wand = 99
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "Wand"
  }
}
for CellIndex = 1, 49 do
  Match3MimosaDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end
Match3MimosaDemoLevel.cells[22].content = {
  type = "Mimosa",
  state = 10,
  growthPolicy = "ValidSwapEndV1"
}
for ColumnIndex = 2, 7 do
  Match3MimosaDemoLevel.cells[21 + ColumnIndex].content = {
    type = "Animal",
    color = (ColumnIndex - 1) % 6 + 1
  }
end
for _, Animal in ipairs({
  {
    1,
    1,
    1
  },
  {
    1,
    2,
    2
  },
  {
    1,
    3,
    1
  },
  {
    2,
    2,
    1
  },
  {
    6,
    1,
    3
  },
  {
    6,
    2,
    4
  },
  {
    6,
    3,
    3
  },
  {
    7,
    2,
    3
  },
  {
    1,
    5,
    4
  },
  {
    1,
    6,
    5
  },
  {
    1,
    7,
    4
  },
  {
    2,
    6,
    4
  }
}) do
  Match3MimosaDemoLevel.cells[(Animal[1] - 1) * 7 + Animal[2]].content = {
    type = "Animal",
    color = Animal[3]
  }
end
return Match3MimosaDemoLevel
