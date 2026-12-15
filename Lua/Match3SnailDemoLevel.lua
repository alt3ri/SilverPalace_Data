local Match3SnailDemoLevel = {
  schemaVersion = 2,
  id = "SnailDemo",
  name = "\232\156\151\231\137\155\231\130\185\228\186\174\227\128\129\233\152\159\229\136\151\228\184\142\231\148\159\228\186\167\229\143\163",
  rows = 5,
  cols = 5,
  moves = 20,
  seed = 376,
  refill = false,
  allowDeadlock = true,
  cells = {},
  routes = {
    {
      id = "Snail.A",
      kind = "SnailPath",
      bLoop = false,
      movementPolicy = "ConsumeLightQueueV1",
      sharedLightPolicy = "AllMembershipsV1",
      collectorIndex = 4,
      initialLights = {},
      nodes = {
        {r = 5, c = 1},
        {r = 5, c = 2},
        {r = 5, c = 3},
        {r = 4, c = 3}
      },
      producer = {
        type = "CustomProducer",
        productionPolicy = "ValidSwapCreditV1",
        initialCount = 1,
        swapInterval = 2,
        aliveMax = 2,
        totalMax = 3
      }
    }
  },
  goals = {
    {
      kind = "ExitCollect",
      type = "Snail",
      count = 3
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
    100,
    300,
    600
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3SnailDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex * 2) % 6 + 1
      }
    }
  end
end
Match3SnailDemoLevel.cells[21].content = nil
return Match3SnailDemoLevel
