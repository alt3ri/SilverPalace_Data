local Match3ActionItemsDemoLevel = {
  schemaVersion = 2,
  rows = 6,
  cols = 6,
  moves = 20,
  seed = 123,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Shuffle = 9,
    Hammer = 9,
    ForceSwap = 9,
    Wand = 9,
    RocketH = 9,
    RocketV = 9
  },
  itemSlots = {
    "Shuffle",
    "ForceSwap",
    "Wand",
    "Hammer"
  }
}
for RowIndex = 1, 6 do
  for ColumnIndex = 1, 6 do
    Match3ActionItemsDemoLevel.cells[#Match3ActionItemsDemoLevel.cells + 1] = {
      content = {
        type = "Animal",
        color = (RowIndex * 2 + ColumnIndex) % 6 + 1
      }
    }
  end
end
return Match3ActionItemsDemoLevel
