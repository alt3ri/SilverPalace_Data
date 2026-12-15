local Match3SpecialsShowcaseDemoLevel = {
  schemaVersion = 2,
  id = "SpecialsShowcaseDemo",
  name = "\229\155\155\231\167\141\231\137\185\230\174\138\230\163\139\229\173\144\228\184\142\232\191\158\233\148\129\230\141\162\232\130\164",
  rows = 5,
  cols = 6,
  moves = 40,
  seed = 20261022,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Hammer = 60,
    RocketH = 30,
    RocketV = 30,
    Wand = 30
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "Wand"
  },
  stars = {
    100,
    500,
    1500
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\155\155\231\137\185\230\174\138\229\144\140\229\177\143\231\139\172\231\171\139\230\138\128\230\156\175\229\177\149\231\164\186\239\188\140\228\184\141\229\134\146\229\133\133\230\157\165\230\186\144\229\133\179\229\141\161"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 6 do
    Match3SpecialsShowcaseDemoLevel.cells[(RowIndex - 1) * 6 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
for Index, SpecialId in ipairs({
  "LineH",
  "LineV",
  "Bomb",
  "Bird"
}) do
  Match3SpecialsShowcaseDemoLevel.cells[12 + Index].content.special = SpecialId
end
return Match3SpecialsShowcaseDemoLevel
