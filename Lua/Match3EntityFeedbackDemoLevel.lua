local Match3EntityFeedbackDemoLevel = {
  schemaVersion = 2,
  id = "EntityFeedbackDemo",
  name = "\233\154\156\231\162\141\229\143\151\229\135\187\227\128\129\231\162\142\232\163\130\228\184\142\229\133\141\231\150\171\229\143\141\233\166\136",
  rows = 5,
  cols = 5,
  moves = 30,
  seed = 20261022,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Hammer = 30,
    RocketH = 20,
    RocketV = 20,
    Wand = 10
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
      "\231\139\172\231\171\139\233\154\156\231\162\141\229\143\141\233\166\136\230\149\153\231\168\139\239\188\140\229\164\141\231\148\168\229\183\178\230\156\137\230\138\128\230\156\175UMG"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3EntityFeedbackDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3EntityFeedbackDemoLevel.cells[1].content.color = 1
Match3EntityFeedbackDemoLevel.cells[2].content.color = 2
Match3EntityFeedbackDemoLevel.cells[3].content.color = 1
Match3EntityFeedbackDemoLevel.cells[7].content.color = 1
Match3EntityFeedbackDemoLevel.cells[13].content = {type = "Snow", hp = 2}
Match3EntityFeedbackDemoLevel.cells[4].content = {type = "Snow", hp = 1}
Match3EntityFeedbackDemoLevel.cells[14].content = {type = "Pod"}
Match3EntityFeedbackDemoLevel.cells[9].content = {type = "Coin"}
Match3EntityFeedbackDemoLevel.cells[18].cover = {type = "Cage", hp = 1}
Match3EntityFeedbackDemoLevel.cells[19].content = {type = "Roost", hp = 3}
Match3EntityFeedbackDemoLevel.cells[24].ground = {type = "Ice", hp = 2}
return Match3EntityFeedbackDemoLevel
