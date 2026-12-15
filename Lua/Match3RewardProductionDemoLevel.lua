local Match3RewardProductionDemoLevel = {
  schemaVersion = 2,
  id = "RewardProductionDemo",
  name = "\231\164\188\231\155\146\229\165\150\229\138\177\228\184\142\231\148\159\228\186\167\230\149\163\229\184\131",
  rows = 5,
  cols = 5,
  moves = 30,
  seed = 20261022,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {
      kind = "EntityClear",
      type = "Honey",
      count = 30
    }
  },
  items = {
    Hammer = 20,
    RocketH = 20,
    RocketV = 20,
    ForceSwap = 20
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "ForceSwap"
  },
  stars = {
    100,
    500,
    1500
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\174\152\230\150\185Gift/SpecialBox/HoneyBottle\231\139\172\231\171\139\229\189\146\228\184\128\230\138\128\230\156\175\230\161\136\228\190\139\239\188\140\233\157\158\229\142\159\231\137\136\229\133\179\229\141\161"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3RewardProductionDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3RewardProductionDemoLevel.cells[12].content = {
  type = "Gift",
  color = 2,
  propList = {
    {item = "Hammer", count = 2},
    {item = "RocketH", count = 1}
  }
}
Match3RewardProductionDemoLevel.cells[13].content = {
  type = "SpecialBox",
  hp = 1,
  itemBuilders = {
    {
      weight = 15,
      entity = {type = "Animal", color = 1},
      useLevelColors = true,
      specialWeights = {
        {special = "LineH", weight = 5},
        {special = "LineV", weight = 5},
        {special = "Bomb", weight = 5}
      }
    },
    {
      weight = 1,
      entity = {
        type = "Animal",
        color = 1,
        special = "Bird"
      }
    }
  }
}
Match3RewardProductionDemoLevel.cells[14].content = {
  type = "HoneyBottle",
  hp = 1,
  honeys = 3
}
return Match3RewardProductionDemoLevel
