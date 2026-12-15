local Match3DirectionalPaletteDemoLevel = {
  schemaVersion = 2,
  id = "DirectionalPaletteDemo",
  name = "\229\155\155\229\144\145\229\144\171\231\190\158\232\141\137\228\184\142\232\151\164\232\148\147\232\181\132\228\186\167\230\163\128\230\159\165",
  rows = 9,
  cols = 9,
  moves = 30,
  seed = 20261023,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  stars = {
    100,
    500,
    1500
  },
  items = {
    Hammer = 99,
    RocketH = 99,
    RocketV = 99,
    ForceSwap = 99
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "ForceSwap"
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\155\155\230\150\185\229\144\145\231\139\172\231\171\139\230\138\128\230\156\175\230\163\128\230\159\165\239\188\140\233\157\158\230\157\165\230\186\144\229\133\179\233\154\190\229\186\166"
    }
  }
}
for CellIndex = 1, 81 do
  Match3DirectionalPaletteDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end
for _, Head in ipairs({
  {
    4,
    2,
    0
  },
  {
    2,
    5,
    10
  },
  {
    5,
    7,
    20
  },
  {
    7,
    4,
    30
  }
}) do
  Match3DirectionalPaletteDemoLevel.cells[(Head[1] - 1) * 9 + Head[2]].content = {
    type = "Mimosa",
    state = Head[3],
    growthPolicy = "ValidSwapEndV1"
  }
end
for _, Position in ipairs({
  {3, 2},
  {2, 2},
  {2, 6},
  {2, 7},
  {6, 7},
  {7, 7},
  {7, 3},
  {7, 2}
}) do
  Match3DirectionalPaletteDemoLevel.cells[(Position[1] - 1) * 9 + Position[2]].content = {
    type = "Animal",
    color = (Position[1] + Position[2]) % 6 + 1
  }
end
for _, Animal in ipairs({
  {
    9,
    3,
    1
  },
  {
    9,
    4,
    2
  },
  {
    9,
    5,
    1
  },
  {
    8,
    4,
    1
  }
}) do
  Match3DirectionalPaletteDemoLevel.cells[(Animal[1] - 1) * 9 + Animal[2]].content = {
    type = "Animal",
    color = Animal[3]
  }
end
return Match3DirectionalPaletteDemoLevel
