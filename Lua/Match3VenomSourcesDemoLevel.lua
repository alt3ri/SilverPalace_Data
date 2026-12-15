local Match3VenomSourcesDemoLevel = {
  schemaVersion = 2,
  id = "VenomSourcesDemo",
  name = "\230\175\146\230\182\178\230\157\165\230\186\144\239\188\154\231\171\160\233\177\188\239\188\143\229\134\187\231\187\147\239\188\143\230\153\174\233\128\154\232\148\147\229\187\182",
  rows = 7,
  cols = 7,
  moves = 20,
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
  items = {Hammer = 9, ForceSwap = 9},
  itemSlots = {"Hammer", "ForceSwap"},
  restrictions = {
    ["7,5"] = {
      lowPriorityThrow = {Venom = true}
    }
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\233\161\185\231\155\174V1\239\188\154\229\133\177\228\186\171\229\128\153\233\128\137\230\140\137\232\161\140\229\136\151\233\166\150\228\184\170\231\156\159\229\174\158\231\155\184\233\130\187\230\186\144\229\189\146\229\177\158\232\167\134\232\167\137\239\188\155\228\184\141\229\162\158\229\138\160\233\128\137\231\130\185\233\154\143\230\156\186\239\188\140\228\184\141\229\164\141\230\188\148\229\142\159\231\137\136\233\128\137\230\139\169\229\153\168"
    }
  }
}
for CellIndex = 1, 49 do
  Match3VenomSourcesDemoLevel.cells[CellIndex] = {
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
  [30] = 3,
  [33] = 4,
  [47] = 5
}
for CellIndex, ColorId in pairs(AnimalColors) do
  Match3VenomSourcesDemoLevel.cells[CellIndex].content = {type = "Animal", color = ColorId}
end
Match3VenomSourcesDemoLevel.cells[29].content = {type = "Octopus", frozen = true}
Match3VenomSourcesDemoLevel.cells[32].content = {type = "Octopus"}
Match3VenomSourcesDemoLevel.cells[46].content = {type = "Venom", hp = 1}
return Match3VenomSourcesDemoLevel
