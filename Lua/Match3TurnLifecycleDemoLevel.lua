local Match3TurnLifecycleDemoLevel = {
  schemaVersion = 2,
  id = "TurnLifecycleDemo",
  name = "\230\176\148\231\144\131\230\156\159\233\153\144\228\184\142\231\191\187\230\157\191\231\191\187\233\157\162",
  rows = 5,
  cols = 5,
  moves = 30,
  seed = 20261022,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Hammer = 30,
    RocketH = 20,
    RocketV = 20,
    ForceSwap = 20
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "ForceSwap"
  },
  stars = {
    100,
    500,
    1500
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\174\152\230\150\185\230\176\148\231\144\131/\231\191\187\230\157\191\232\167\132\229\136\153\231\154\132\231\139\172\231\171\139\229\189\146\228\184\128\230\138\128\230\156\175\230\161\136\228\190\139\239\188\140\233\157\158\229\142\159\231\137\136\229\133\179\229\141\161"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3TurnLifecycleDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3TurnLifecycleDemoLevel.cells[1].content.color = 1
Match3TurnLifecycleDemoLevel.cells[2].content.color = 2
Match3TurnLifecycleDemoLevel.cells[3].content.color = 1
Match3TurnLifecycleDemoLevel.cells[7].content.color = 1
Match3TurnLifecycleDemoLevel.cells[21].content = {
  type = "Balloon",
  color = 5,
  countDownVal = 1
}
Match3TurnLifecycleDemoLevel.cells[22].content = {
  type = "Balloon",
  color = 6,
  countDownVal = 3
}
Match3TurnLifecycleDemoLevel.cells[19].cover = {
  type = "SingleTurnTile",
  state = 1,
  countDownVal = 1
}
Match3TurnLifecycleDemoLevel.cells[20].cover = {
  type = "SingleTurnTile",
  state = 0,
  countDownVal = 1
}
return Match3TurnLifecycleDemoLevel
