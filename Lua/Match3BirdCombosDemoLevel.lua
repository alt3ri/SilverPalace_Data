local Match3BirdCombosDemoLevel = {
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
    "Hammer",
    "Wand",
    "RocketH",
    "RocketV"
  }
}
for RowIndex = 1, 6 do
  for ColumnIndex = 1, 6 do
    local ColorId = (RowIndex * 2 + ColumnIndex) % 6 + 1
    Match3BirdCombosDemoLevel.cells[#Match3BirdCombosDemoLevel.cells + 1] = {
      content = {type = "Animal", color = ColorId}
    }
  end
end
Match3BirdCombosDemoLevel.cells[5].content.special = "Bird"
Match3BirdCombosDemoLevel.cells[8].content.special = "Bird"
Match3BirdCombosDemoLevel.cells[9].content.special = "LineV"
Match3BirdCombosDemoLevel.cells[20].content.special = "Bird"
Match3BirdCombosDemoLevel.cells[21].content.special = "Bomb"
Match3BirdCombosDemoLevel.cells[32].content.special = "Bird"
Match3BirdCombosDemoLevel.cells[33].content.special = "Bird"
return Match3BirdCombosDemoLevel
