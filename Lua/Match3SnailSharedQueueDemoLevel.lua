local Match3SnailSharedQueueDemoLevel = {
  schemaVersion = 2,
  id = "SnailSharedQueueDemo",
  name = "\232\156\151\231\137\155\229\133\177\228\186\171\232\183\175\229\190\132\228\184\142\231\139\172\231\171\139\231\130\185\228\186\174",
  rows = 5,
  cols = 5,
  moves = 8,
  seed = 377,
  refill = false,
  allowDeadlock = true,
  cells = {},
  routes = {
    {
      id = "A",
      kind = "SnailPath",
      bLoop = false,
      movementPolicy = "ConsumeLightQueueV1",
      sharedLightPolicy = "AllMembershipsV1",
      collectorIndex = 3,
      nodes = {
        {r = 3, c = 2},
        {r = 3, c = 3},
        {r = 3, c = 4}
      }
    },
    {
      id = "B",
      kind = "SnailPath",
      bLoop = false,
      movementPolicy = "ConsumeLightQueueV1",
      sharedLightPolicy = "AllMembershipsV1",
      collectorIndex = 3,
      nodes = {
        {r = 2, c = 3},
        {r = 3, c = 3},
        {r = 4, c = 3}
      }
    }
  },
  goals = {
    {
      kind = "ExitCollect",
      type = "Snail",
      count = 2
    }
  },
  items = {
    Hammer = 50,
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
    200,
    400,
    600
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3SnailSharedQueueDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex * 2) % 6 + 1
      }
    }
  end
end
Match3SnailSharedQueueDemoLevel.cells[12].content = {
  type = "Snail",
  routeId = "A",
  nodeIndex = 1
}
Match3SnailSharedQueueDemoLevel.cells[8].content = {
  type = "Snail",
  routeId = "B",
  nodeIndex = 1
}
return Match3SnailSharedQueueDemoLevel
