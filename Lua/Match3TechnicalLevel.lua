local Match3TechnicalLevel = {
  schemaVersion = 2,
  id = "TechnicalSnow",
  name = "\233\155\170\229\157\151\230\138\128\230\156\175\230\160\183\228\190\139",
  rows = 6,
  cols = 6,
  moves = 24,
  seed = 20261021,
  cells = {
    [31] = {
      content = {type = "Snow", hp = 2}
    },
    [32] = {
      content = {type = "Snow", hp = 1}
    },
    [35] = {
      content = {type = "Snow", hp = 1}
    },
    [36] = {
      content = {type = "Snow", hp = 2}
    }
  },
  goals = {
    {
      kind = "EntityClear",
      type = "Snow",
      count = 4
    }
  },
  items = {
    Shuffle = 5,
    Hammer = 5,
    ForceSwap = 5,
    Wand = 5,
    RocketH = 5,
    RocketV = 5
  },
  itemSlots = {
    "Hammer",
    "Wand",
    "RocketH",
    "RocketV"
  },
  stars = {
    400,
    1200,
    2500
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\231\148\168\228\186\142\232\129\148\232\176\131\239\188\140\228\184\141\229\177\158\228\186\142\230\173\163\229\188\143\233\154\190\229\186\166\233\133\141\231\189\174"
    }
  }
}
return Match3TechnicalLevel
