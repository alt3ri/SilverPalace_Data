local Match3DigWindowDemoLevel = {
  schemaVersion = 2,
  id = "DigWindowDemo",
  name = "\230\140\150\229\156\176\239\188\154\228\184\137\230\174\181\233\151\168\230\167\155\239\188\143\230\156\137\230\149\136\232\167\134\231\170\151\239\188\143\229\174\157\231\159\179\230\148\182\233\155\134\239\188\136\233\161\185\231\155\174V1\239\188\137",
  rows = 17,
  cols = 9,
  moves = 15,
  seed = 1372026,
  refill = true,
  allowDeadlock = true,
  colorWeights = {
    1,
    1,
    1,
    1,
    1,
    1
  },
  stars = {
    100,
    1000,
    2000
  },
  goals = {
    {
      kind = "EntityClear",
      type = "GemCloud",
      count = 1
    },
    {kind = "DigDepth", count = 8}
  },
  items = {
    Hammer = 20,
    RocketH = 5,
    RocketV = 5,
    Shuffle = 5,
    ForceSwap = 5,
    Wand = 5
  },
  itemSlots = {
    "Hammer",
    "RocketV",
    "Wand",
    "ForceSwap"
  },
  cells = {},
  digMode = {
    policy = "WindowGatesV1",
    visibleRows = 9,
    retirementPolicy = "FreezeV1",
    stages = {
      {
        topRow = 1,
        gates = {
          {
            r = 9,
            c = 5,
            slot = "content"
          }
        }
      },
      {
        topRow = 5,
        gates = {
          {
            r = 13,
            c = 5,
            slot = "content"
          }
        }
      },
      {
        topRow = 9,
        gates = {}
      }
    }
  }
}
for RowIndex = 1, 17 do
  for ColumnIndex = 1, 9 do
    Match3DigWindowDemoLevel.cells[#Match3DigWindowDemoLevel.cells + 1] = {
      content = {
        type = "Animal",
        color = (RowIndex * 2 + ColumnIndex) % 6 + 1
      }
    }
  end
end
for _, TopRow in ipairs({
  1,
  5,
  9
}) do
  for Index, Color in ipairs({
    1,
    2,
    1,
    2,
    1,
    3
  }) do
    local RowIndex = TopRow + math.floor((Index - 1) / 3)
    local ColumnIndex = (Index - 1) % 3 + 1
    Match3DigWindowDemoLevel.cells[(RowIndex - 1) * 9 + ColumnIndex].content = {type = "Animal", color = Color}
  end
end
Match3DigWindowDemoLevel.cells[77].content = {type = "DigCloud", hp = 2}
Match3DigWindowDemoLevel.cells[113].content = {type = "DigCloud", hp = 1}
Match3DigWindowDemoLevel.cells[149].content = {type = "GemCloud", hp = 3}
return Match3DigWindowDemoLevel
