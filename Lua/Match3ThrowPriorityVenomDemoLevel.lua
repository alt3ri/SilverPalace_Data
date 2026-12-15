local Match3ThrowPriorityVenomDemoLevel = {
  schemaVersion = 2,
  id = "ThrowPriorityVenomDemo",
  name = "\230\175\146\230\182\178\230\138\149\230\148\190\239\188\154\230\153\174\233\128\154\228\188\152\229\133\136\228\184\142\233\154\143\230\156\186\229\155\158\233\128\128",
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
    ["4,4"] = {
      lowPriorityThrow = {Venom = true}
    },
    ["5,3"] = {
      lowPriorityThrow = {Venom = true}
    },
    ["6,4"] = {
      lowPriorityThrow = {Venom = true}
    }
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\233\161\185\231\155\174V1\239\188\154\230\156\128\228\189\179\229\144\136\230\179\149\229\177\130\229\134\133\230\178\191\231\148\168\229\177\128\233\131\168\233\154\143\230\156\186\228\184\128\230\172\161\233\128\137\231\130\185\239\188\155\233\157\158\229\174\152\230\150\185\233\128\137\230\139\169\229\153\168\229\164\141\230\188\148"
    }
  }
}
for CellIndex = 1, 49 do
  Match3ThrowPriorityVenomDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end
local AnimalColors = {
  [1] = 1,
  [2] = 2,
  [3] = 1,
  [8] = 3,
  [9] = 1,
  [10] = 4,
  [5] = 2,
  [6] = 3,
  [7] = 2,
  [12] = 4,
  [13] = 2,
  [14] = 5,
  [25] = 2,
  [31] = 3,
  [33] = 4,
  [39] = 5
}
for CellIndex, ColorId in pairs(AnimalColors) do
  Match3ThrowPriorityVenomDemoLevel.cells[CellIndex].content = {type = "Animal", color = ColorId}
end
Match3ThrowPriorityVenomDemoLevel.cells[32].content = {type = "Venom", hp = 1}
return Match3ThrowPriorityVenomDemoLevel
