local Match3TransmissionDemoLevel = {
  schemaVersion = 2,
  id = "TransmissionDemo",
  name = "\228\188\160\233\128\129\229\184\166\229\144\140\230\173\165\231\167\187\229\138\168\228\184\142\233\151\173\231\142\175",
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
  routes = {
    {
      id = "Belt.Loop",
      kind = "Transmission",
      bLoop = true,
      carryPolicy = "MovableContents",
      nodes = {
        {r = 3, c = 1},
        {r = 3, c = 2},
        {r = 4, c = 2},
        {r = 4, c = 1}
      }
    },
    {
      id = "Belt.Wrap",
      kind = "Transmission",
      bLoop = true,
      carryPolicy = "ContentsWithFollowingCovers",
      nodes = {
        {r = 5, c = 1},
        {r = 5, c = 2},
        {r = 5, c = 3},
        {r = 5, c = 4},
        {r = 5, c = 5}
      }
    }
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\174\152\230\150\185\230\175\143\230\156\137\230\149\136\228\186\164\230\141\162\229\155\158\229\144\136\231\167\187\229\138\168\228\184\128\230\173\165\231\154\132\231\139\172\231\171\139\229\189\146\228\184\128\230\161\136\228\190\139\239\188\155\230\144\186\229\184\166\231\173\150\231\149\165\230\152\190\229\188\143\233\128\137\230\139\169\239\188\140\228\184\141\228\187\163\230\155\191\230\156\170\231\159\165\230\168\161\229\188\143\227\128\130"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3TransmissionDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3TransmissionDemoLevel.cells[1].content.color = 1
Match3TransmissionDemoLevel.cells[2].content.color = 2
Match3TransmissionDemoLevel.cells[3].content.color = 1
Match3TransmissionDemoLevel.cells[7].content.color = 1
Match3TransmissionDemoLevel.cells[21].ground = {type = "Ice", hp = 2}
return Match3TransmissionDemoLevel
