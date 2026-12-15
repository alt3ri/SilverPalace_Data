local Match3SpecialCreationDemoLevel = {
  schemaVersion = 2,
  id = "SpecialCreationDemo",
  name = "\229\155\155\231\167\141\231\137\185\230\174\138\230\163\139\229\173\144\231\154\132\231\156\159\229\174\158\229\140\185\233\133\141\231\148\159\230\136\144",
  rows = 9,
  cols = 9,
  moves = 20,
  seed = 20261022,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Hammer = 60,
    RocketH = 60,
    RocketV = 60
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV"
  },
  stars = {
    100,
    500,
    1500
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\155\155\229\140\186\229\159\159\231\156\159\229\174\158\229\140\185\233\133\141\231\148\159\230\136\144\239\188\140\230\138\128\230\156\175\228\186\164\230\142\165\231\155\152\232\128\140\233\157\158\230\173\163\229\188\143\233\154\190\229\186\166"
    }
  }
}
for CellIndex = 1, 81 do
  Match3SpecialCreationDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end

local function SetAnimal(RowIndex, ColumnIndex, ColorId)
  Match3SpecialCreationDemoLevel.cells[(RowIndex - 1) * 9 + ColumnIndex] = {
    content = {type = "Animal", color = ColorId}
  }
end

for ColumnIndex = 1, 4 do
  SetAnimal(1, ColumnIndex, 3 == ColumnIndex and 2 or 1)
end
SetAnimal(2, 3, 1)
for RowIndex = 1, 4 do
  SetAnimal(RowIndex, 7, 3 == RowIndex and 3 or 2)
end
SetAnimal(3, 8, 2)
SetAnimal(5, 1, 3)
SetAnimal(6, 1, 4)
SetAnimal(6, 2, 3)
SetAnimal(6, 3, 3)
SetAnimal(7, 1, 3)
SetAnimal(8, 1, 3)
for ColumnIndex = 5, 9 do
  SetAnimal(8, ColumnIndex, 7 == ColumnIndex and 5 or 4)
end
SetAnimal(7, 7, 4)
return Match3SpecialCreationDemoLevel
