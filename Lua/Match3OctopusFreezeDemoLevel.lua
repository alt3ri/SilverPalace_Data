local Match3OctopusFreezeDemoLevel = {
  schemaVersion = 2,
  id = "OctopusFreezeDemo",
  name = "\231\171\160\233\177\188\239\188\154\229\134\187\231\187\147\239\188\143\232\167\163\229\134\187\239\188\143\229\143\140\233\184\159\231\162\190\229\142\139\239\188\136\233\161\185\231\155\174V1\239\188\137",
  rows = 7,
  cols = 9,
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
  items = {
    Hammer = 9,
    ForceSwap = 9,
    RocketH = 9
  },
  itemSlots = {
    "Hammer",
    "ForceSwap",
    "RocketH"
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\233\161\185\231\155\174LineFreezeV1\239\188\154\228\187\133\229\138\168\231\137\169\231\155\180\231\186\191\231\155\180\230\142\165\229\145\189\228\184\173\229\134\187\231\187\147\239\188\140\230\156\159\233\153\1442\230\156\137\230\149\136\228\186\164\230\141\162\239\188\140\230\150\176\229\134\187\231\187\147\229\189\147\229\145\189\228\187\164\228\184\141\233\128\146\229\135\143\239\188\140\229\136\176\230\156\159\229\189\147\229\155\158\229\144\136\228\187\141\229\129\156\230\175\146",
      "\233\161\185\231\155\174SpecialCrushV1\239\188\154\229\143\140\233\184\159\230\152\190\229\188\143Crush\231\155\180\230\142\165\230\148\187\229\135\187\229\133\129\232\174\184\230\184\133\233\153\164\239\188\155\230\156\170\233\128\137\230\173\164\231\173\150\231\149\165\231\154\132\231\171\160\233\177\188\228\187\141\229\133\141\231\150\171"
    }
  }
}
for CellIndex = 1, 63 do
  Match3OctopusFreezeDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end

local function SetAnimal(RowIndex, ColumnIndex, ColorId, SpecialId)
  Match3OctopusFreezeDemoLevel.cells[(RowIndex - 1) * 9 + ColumnIndex].content = {
    type = "Animal",
    color = ColorId,
    special = SpecialId
  }
end

for _, Position in ipairs({
  {1, 1},
  {1, 5},
  {3, 1}
}) do
  local RowIndex, ColumnIndex = Position[1], Position[2]
  SetAnimal(RowIndex, ColumnIndex, 1)
  SetAnimal(RowIndex, ColumnIndex + 1, 2)
  SetAnimal(RowIndex, ColumnIndex + 2, 1)
  SetAnimal(RowIndex + 1, ColumnIndex, 3)
  SetAnimal(RowIndex + 1, ColumnIndex + 1, 1)
  SetAnimal(RowIndex + 1, ColumnIndex + 2, 4)
end
SetAnimal(5, 9, 5, "LineH")
SetAnimal(6, 4, 4)
SetAnimal(7, 7, 2, "Bird")
SetAnimal(7, 8, 3, "Bird")
Match3OctopusFreezeDemoLevel.cells[40].content = {
  type = "Octopus",
  freezePolicy = "LineFreezeV1",
  freezeDurationTurns = 2,
  crushPolicy = "SpecialCrushV1"
}
return Match3OctopusFreezeDemoLevel
