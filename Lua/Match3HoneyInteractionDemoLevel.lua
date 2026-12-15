local Match3HoneyInteractionDemoLevel = {
  schemaVersion = 2,
  id = "HoneyInteractionDemo",
  name = "\232\156\130\232\156\156\229\136\134\229\177\130\227\128\129\229\143\140\233\184\159\228\184\142\231\139\172\231\171\139\229\144\142\231\187\173\230\148\187\229\135\187",
  rows = 7,
  cols = 7,
  moves = 20,
  seed = 21023,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {
      kind = "EntityClear",
      type = "Honey",
      count = 99
    },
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
      "\232\156\130\232\156\156\229\143\140\233\184\159\233\135\135\231\148\168\230\152\190\229\188\143CoverAndContentV1\239\188\140\233\157\158\229\142\159\231\137\136\229\136\134\230\148\175\232\191\152\229\142\159"
    }
  }
}
for CellIndex = 1, 49 do
  Match3HoneyInteractionDemoLevel.cells[CellIndex] = {hole = true}
end
for _, CellIndex in ipairs({
  8,
  9,
  20,
  30,
  32,
  34,
  46
}) do
  Match3HoneyInteractionDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end
Match3HoneyInteractionDemoLevel.cells[1] = {
  content = {
    type = "Animal",
    color = 1,
    special = "Bird"
  }
}
Match3HoneyInteractionDemoLevel.cells[2] = {
  content = {
    type = "Animal",
    color = 2,
    special = "Bird"
  }
}
Match3HoneyInteractionDemoLevel.cells[23] = {
  content = {type = "Animal", color = 1},
  cover = {type = "Honey", hp = 1},
  ground = {type = "Ice", hp = 2}
}
Match3HoneyInteractionDemoLevel.cells[25] = {
  content = {
    type = "Animal",
    color = 2,
    special = "Bomb"
  },
  cover = {type = "Honey", hp = 1},
  ground = {type = "Ice", hp = 1}
}
Match3HoneyInteractionDemoLevel.cells[27] = {
  content = {type = "Animal", color = 3},
  cover = {type = "Honey", hp = 1},
  ground = {type = "Ice", hp = 1}
}
Match3HoneyInteractionDemoLevel.cells[13] = {
  content = {type = "Animal", color = 4},
  cover = {type = "Cage", hp = 1},
  ground = {type = "Ice", hp = 1}
}
Match3HoneyInteractionDemoLevel.cells[39] = {
  content = {
    type = "HoneyBottle",
    hp = 3,
    honeys = 3
  }
}
return Match3HoneyInteractionDemoLevel
