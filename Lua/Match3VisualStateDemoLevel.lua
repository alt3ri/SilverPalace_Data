local Match3VisualStateDemoLevel = {
  schemaVersion = 2,
  id = "VisualStateDemo",
  name = "\230\160\188\229\173\144\228\184\142\230\163\139\229\173\144\229\164\154\230\128\129\230\160\183\228\190\139",
  rows = 5,
  cols = 5,
  moves = 20,
  seed = 20261021,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Hammer = 20,
    ForceSwap = 20,
    Wand = 20,
    RocketV = 20
  },
  itemSlots = {
    "Hammer",
    "ForceSwap",
    "Wand",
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
      "\231\139\172\231\171\139\229\164\154\230\128\129\230\181\139\232\175\149\231\155\152\233\157\162\239\188\140\228\184\141\231\148\168\228\186\142\230\173\163\229\188\143\233\154\190\229\186\166"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3VisualStateDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3VisualStateDemoLevel.cells[1].content.color = 1
Match3VisualStateDemoLevel.cells[2].content.color = 2
Match3VisualStateDemoLevel.cells[3].content.color = 1
Match3VisualStateDemoLevel.cells[7].content.color = 1
Match3VisualStateDemoLevel.cells[7].cover = {type = "Cage", hp = 1}
Match3VisualStateDemoLevel.cells[13].content.special = "Bomb"
Match3VisualStateDemoLevel.cells[19].content = {type = "Snow", hp = 2}
Match3VisualStateDemoLevel.cells[25] = {hole = true}
return Match3VisualStateDemoLevel
