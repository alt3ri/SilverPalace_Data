local Match3ThrowPriorityRoostDemoLevel = {
  schemaVersion = 2,
  id = "ThrowPriorityRoostDemo",
  name = "\233\184\161\231\170\157\230\138\149\230\148\190\239\188\154\230\153\174\233\128\154\228\188\152\229\133\136\228\184\142\228\189\142\228\188\152\229\133\136\229\155\158\233\128\128",
  rows = 7,
  cols = 7,
  moves = 20,
  seed = 20261022,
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
  items = {Hammer = 99, ForceSwap = 99},
  itemSlots = {"Hammer", "ForceSwap"},
  restrictions = {
    ["1,1"] = {
      lowPriorityThrow = {Roost = true}
    },
    ["2,3"] = {
      lowPriorityThrow = {Roost = true, Venom = true}
    },
    ["1,7"] = {
      throwTarget = false,
      lowPriorityThrow = {Roost = true}
    }
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\233\161\185\231\155\174V1\239\188\154\230\153\174\233\128\154\228\188\152\229\133\136\239\188\140\230\149\176\233\135\143\228\184\141\232\182\179\230\140\137\229\155\186\229\174\154\232\161\140\229\136\151\229\143\150\228\189\142\228\188\152\229\133\136\239\188\155\233\157\158\229\142\159\231\137\136\233\154\143\230\156\186\229\164\141\230\188\148"
    }
  }
}
for CellIndex = 1, 49 do
  Match3ThrowPriorityRoostDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end
for ColorId, CellIndex in ipairs({
  1,
  10,
  19,
  29
}) do
  Match3ThrowPriorityRoostDemoLevel.cells[CellIndex].content = {type = "Animal", color = ColorId}
end
Match3ThrowPriorityRoostDemoLevel.cells[7].content = {type = "Animal", color = 2}
Match3ThrowPriorityRoostDemoLevel.cells[14].content = {
  type = "Animal",
  color = 2,
  special = "Bomb"
}
Match3ThrowPriorityRoostDemoLevel.cells[21] = {
  content = {type = "Animal", color = 3},
  cover = {type = "Cage", hp = 1}
}
Match3ThrowPriorityRoostDemoLevel.cells[25].content = {
  type = "Roost",
  hp = 3,
  throwCount = 3
}
return Match3ThrowPriorityRoostDemoLevel
