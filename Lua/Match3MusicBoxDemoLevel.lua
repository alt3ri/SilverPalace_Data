local Match3MusicBoxDemoLevel = {
  schemaVersion = 2,
  id = "MusicBoxDemo",
  name = "\229\133\171\233\159\179\231\155\146\230\138\152\231\186\191\230\148\182\231\188\169\228\184\142\230\149\180\231\155\146\230\148\182\233\155\134",
  rows = 5,
  cols = 5,
  moves = 5,
  seed = 196,
  refill = false,
  allowDeadlock = true,
  cells = {},
  routes = {
    {
      id = "Music.A",
      kind = "MusicBox",
      bLoop = false,
      retractPolicy = "OneSegmentPerAttackV1",
      nodes = {
        {r = 3, c = 2},
        {r = 3, c = 3},
        {r = 3, c = 4},
        {r = 4, c = 4}
      }
    }
  },
  goals = {
    {
      kind = "EntityClear",
      type = "MusicBox",
      count = 1
    }
  },
  items = {
    Hammer = 30,
    RocketH = 10,
    RocketV = 10,
    ForceSwap = 10
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "ForceSwap"
  },
  stars = {
    40,
    200,
    500
  }
}
for RowIndex = 1, Match3MusicBoxDemoLevel.rows do
  for ColumnIndex = 1, Match3MusicBoxDemoLevel.cols do
    Match3MusicBoxDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex * 2) % 6 + 1
      }
    }
  end
end
for NodeIndex, Position in ipairs(Match3MusicBoxDemoLevel.routes[1].nodes) do
  Match3MusicBoxDemoLevel.cells[(Position.r - 1) * 5 + Position.c].content = {
    type = "MusicBox",
    routeId = "Music.A",
    nodeIndex = NodeIndex
  }
end
return Match3MusicBoxDemoLevel
