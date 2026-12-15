local Match3ProductionPaletteDemoLevel = {
  schemaVersion = 2,
  id = "ProductionPaletteDemo",
  name = "\231\148\159\228\186\167\231\137\169\229\133\168\233\147\190\232\183\175\239\188\154\231\137\185\230\174\138\239\188\143\233\147\182\229\184\129\239\188\143\232\177\134\232\141\154\239\188\143\229\175\188\229\188\185\239\188\143\231\179\150\231\189\144\239\188\143\231\155\146\229\173\144",
  rows = 5,
  cols = 9,
  moves = 20,
  seed = 20261023,
  colorWeights = {
    1,
    1,
    1,
    1,
    1,
    1
  },
  cells = {},
  goals = {
    {
      kind = "EntityClear",
      type = "Coin",
      count = 1
    },
    {
      kind = "EntityClear",
      type = "SugarJar",
      count = 1
    },
    {
      kind = "ExitCollect",
      type = "Pod",
      count = 1
    }
  },
  items = {
    Hammer = 30,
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
  producers = {},
  collectors = {
    ["5,4"] = {"Pod"}
  },
  source = {
    kind = "syntheticWithSourceEntityTypes",
    adaptations = {
      "\228\185\157\228\184\170\230\153\174\233\128\154\229\143\163\228\184\128\230\172\161\230\128\167\230\183\183\229\144\136\231\148\159\228\186\167\230\152\175\230\138\128\230\156\175\229\184\131\229\177\128\239\188\140\228\184\141\230\152\175\229\142\159\229\167\139\229\133\179\229\141\161\239\188\155\233\155\182\232\137\178\230\143\144\228\186\164\230\151\182\230\140\137\229\133\179\229\141\161\229\138\160\230\157\131\239\188\140\231\155\146\229\173\144\230\152\190\229\188\143FourSpecialsV1\227\128\130"
    }
  }
}
local Recipes = {
  {
    entity = {type = "Animal", special = "LineH"},
    useLevelColors = true
  },
  {
    entity = {type = "Coin"}
  },
  {
    entity = {type = "Animal", special = "LineV"},
    useLevelColors = true
  },
  {
    entity = {type = "Pod"}
  },
  {
    entity = {type = "Animal", special = "Bomb"},
    useLevelColors = true
  },
  {
    entity = {
      type = "Missile",
      hp = 3,
      attackCount = 1
    }
  },
  {
    entity = {
      type = "Animal",
      color = 1,
      special = "Bird"
    }
  },
  {
    entity = {type = "SugarJar", hp = 3}
  },
  {
    entity = {
      type = "SpecialBox",
      hp = 3,
      itemBuilders = {
        {
          weight = 1,
          entity = {
            type = "Animal",
            color = 1,
            special = "LineH"
          },
          useLevelColors = true
        },
        {
          weight = 1,
          entity = {
            type = "Animal",
            color = 1,
            special = "LineV"
          },
          useLevelColors = true
        },
        {
          weight = 1,
          entity = {
            type = "Animal",
            color = 1,
            special = "Bomb"
          },
          useLevelColors = true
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
  }
}
for ColumnIndex, Recipe in ipairs(Recipes) do
  Match3ProductionPaletteDemoLevel.producers["1," .. ColumnIndex] = {
    queuePolicy = "FiniteSequenceV1",
    cycleTimes = 1,
    queue = {Recipe}
  }
end
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 9 do
    Match3ProductionPaletteDemoLevel.cells[(RowIndex - 1) * 9 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3ProductionPaletteDemoLevel.cells[1].content.color = 1
Match3ProductionPaletteDemoLevel.cells[2].content.color = 2
Match3ProductionPaletteDemoLevel.cells[3].content.color = 1
Match3ProductionPaletteDemoLevel.cells[11].content.color = 1
return Match3ProductionPaletteDemoLevel
