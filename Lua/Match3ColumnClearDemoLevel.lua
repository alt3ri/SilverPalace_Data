local Match3ColumnClearDemoLevel = {
  schemaVersion = 2,
  id = "ColumnClearDemo",
  name = "\229\136\151\230\182\136\233\153\164UMG\230\142\165\229\133\165\230\160\183\228\190\139",
  rows = 5,
  cols = 5,
  moves = 20,
  seed = 20261021,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Hammer = 20,
    Wand = 20,
    RocketH = 20,
    RocketV = 20
  },
  itemSlots = {
    "Hammer",
    "Wand",
    "RocketH",
    "RocketV"
  },
  stars = {
    100,
    500,
    1000
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\231\139\172\231\171\139UMG\230\149\153\231\168\139\239\188\140\230\151\160\229\142\159\229\167\139\230\157\165\230\186\144\231\188\150\229\143\183"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3ColumnClearDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3ColumnClearDemoLevel.cells[1].content.color = 1
Match3ColumnClearDemoLevel.cells[2].content.color = 2
Match3ColumnClearDemoLevel.cells[3].content.color = 1
Match3ColumnClearDemoLevel.cells[7].content.color = 1
Match3ColumnClearDemoLevel.cells[8].content = {type = "Coin"}
Match3ColumnClearDemoLevel.cells[13].content.special = "LineV"
return Match3ColumnClearDemoLevel
