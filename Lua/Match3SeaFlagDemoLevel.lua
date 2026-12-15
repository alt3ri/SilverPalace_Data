local Match3SeaFlagDemoLevel = {
  schemaVersion = 2,
  id = "SeaFlagDemo",
  name = "\230\181\183\230\180\139\230\160\135\232\174\176\229\136\157\229\167\139\229\140\150\228\184\142\230\149\145\230\143\180",
  rows = 6,
  cols = 9,
  moves = 30,
  seed = 20261022,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {
      kind = "Rescue",
      type = "SeaPenguin",
      count = 2
    },
    {
      kind = "Rescue",
      type = "SeaSeal",
      count = 1
    },
    {
      kind = "Rescue",
      type = "SeaBear",
      count = 1
    }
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
    1000,
    5000
  },
  initializers = {
    {
      id = "SeaFlag.Technical",
      kind = "SeaFlag",
      selectionPolicy = "SeededPackingV1",
      groups = {
        {
          entityType = "SeaPenguin",
          count = 2,
          states = {0, 10},
          cells = {}
        },
        {
          entityType = "SeaSeal",
          count = 1,
          states = {0, 10},
          cells = {}
        },
        {
          entityType = "SeaBear",
          count = 1,
          states = {0},
          cells = {}
        }
      }
    }
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\230\160\135\232\174\176\230\152\175\229\144\136\230\179\149\232\166\134\231\155\150\229\140\186\229\159\159\239\188\140\231\178\190\231\161\174\231\148\159\230\136\1444\228\184\170\229\164\180\233\131\168\239\188\155\229\177\128\233\131\168\231\167\141\229\173\144\232\163\133\229\161\171V1\228\184\141\231\173\137\228\186\142\229\142\159\231\137\136\233\128\137\230\139\169\229\153\168\227\128\130"
    }
  }
}
for RowIndex = 1, 6 do
  for ColumnIndex = 1, 9 do
    Match3SeaFlagDemoLevel.cells[(RowIndex - 1) * 9 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
local Groups = Match3SeaFlagDemoLevel.initializers[1].groups
for _, ColumnIndex in ipairs({
  1,
  3,
  5,
  7
}) do
  for RowIndex = 1, 2 do
    Groups[1].cells[#Groups[1].cells + 1] = {r = RowIndex, c = ColumnIndex}
    if 2 == RowIndex then
      Match3SeaFlagDemoLevel.cells[(RowIndex - 1) * 9 + ColumnIndex].ground = {type = "Ice", hp = 1}
    end
  end
end
for RowIndex = 4, 5 do
  for ColumnIndex = 1, 4 do
    Groups[2].cells[#Groups[2].cells + 1] = {r = RowIndex, c = ColumnIndex}
    Match3SeaFlagDemoLevel.cells[(RowIndex - 1) * 9 + ColumnIndex].ground = {type = "Ice", hp = 1}
  end
end
for RowIndex = 4, 6 do
  for ColumnIndex = 7, 9 do
    Groups[3].cells[#Groups[3].cells + 1] = {r = RowIndex, c = ColumnIndex}
    Match3SeaFlagDemoLevel.cells[(RowIndex - 1) * 9 + ColumnIndex].ground = {type = "Ice", hp = 1}
  end
end
return Match3SeaFlagDemoLevel
