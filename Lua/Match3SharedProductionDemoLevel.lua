local Match3SharedProductionDemoLevel = {
  schemaVersion = 2,
  id = "SharedProductionDemo",
  name = "\229\133\177\228\186\171\231\148\159\228\186\167\239\188\154\229\143\140\229\143\163\233\133\141\233\162\157\239\188\143\230\156\137\230\149\136\228\186\164\230\141\162\233\151\168\230\167\155",
  rows = 5,
  cols = 5,
  moves = 20,
  seed = 20261023,
  cells = {},
  goals = {
    {
      kind = "EntityClear",
      type = "Coin",
      count = 2
    },
    {
      kind = "EntityClear",
      type = "SugarJar",
      count = 1
    }
  },
  items = {
    Hammer = 20,
    RocketH = 10,
    RocketV = 10,
    Shuffle = 3
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "Shuffle"
  },
  stars = {
    100,
    500,
    1500
  },
  producers = {
    ["1,1"] = {sharedGroup = "Main"},
    ["1,5"] = {sharedGroup = "Main"}
  },
  sharedProduction = {
    policy = "SharedProductionV1",
    groups = {
      Main = {
        "SugarJarQuota",
        "CoinQuota"
      }
    },
    rules = {
      CoinQuota = {
        recipe = {
          entity = {type = "Coin"}
        },
        priority = 0,
        minimumSwaps = 1,
        totalMax = 2,
        perCommandMax = 1,
        aliveMax = 1,
        aliveScope = "Physical",
        aliveSelector = {type = "Coin"}
      },
      SugarJarQuota = {
        recipe = {
          entity = {type = "SugarJar", hp = 3}
        },
        priority = 1,
        minimumSwaps = 1,
        totalMax = 1,
        perCommandMax = 1,
        aliveMax = 1,
        aliveScope = "Physical",
        aliveSelector = {type = "SugarJar"}
      }
    }
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\133\177\228\186\171\231\148\159\228\186\167\230\152\190\229\188\143\231\187\132\229\188\149\231\148\168/\230\149\180\229\145\189\228\187\164\233\153\144\233\162\157\230\152\175\233\161\185\231\155\174SharedProductionV1\239\188\155\229\143\170\232\175\187\230\157\165\230\186\144\232\175\129\230\152\142\229\143\130\230\149\176\229\173\152\229\156\168\239\188\140\228\184\141\232\175\129\230\152\142\230\173\164\231\174\151\230\179\149\227\128\130"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3SharedProductionDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3SharedProductionDemoLevel.cells[1].content.color = 1
Match3SharedProductionDemoLevel.cells[2].content.color = 2
Match3SharedProductionDemoLevel.cells[3].content.color = 1
Match3SharedProductionDemoLevel.cells[7].content.color = 1
return Match3SharedProductionDemoLevel
