local Match3CupboardDogDemoLevel = {
  schemaVersion = 2,
  id = "CupboardDogDemo",
  name = "\233\165\188\229\185\178\231\155\146\239\188\154\229\133\168\229\133\179\229\133\177\228\186\171\231\139\151\233\165\188\229\185\178\233\162\157\229\186\166V1",
  rows = 4,
  cols = 7,
  moves = 10,
  seed = 613,
  refill = false,
  allowDeadlock = true,
  cells = {},
  collectionQuotas = {
    CupboardDog = {count = 3}
  },
  goals = {
    {
      kind = "LayerClear",
      type = "Cupboard",
      count = 8
    },
    {
      kind = "EntityClear",
      type = "Cupboard",
      count = 2
    },
    {
      kind = "QuotaCollect",
      quotaId = "CupboardDog",
      count = 3
    }
  },
  items = {
    Hammer = 40,
    RocketH = 10,
    RocketV = 10
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV"
  }
}
for RowIndex = 1, Match3CupboardDogDemoLevel.rows do
  for ColumnIndex = 1, Match3CupboardDogDemoLevel.cols do
    Match3CupboardDogDemoLevel.cells[(RowIndex - 1) * 7 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex * 2) % 6 + 1
      }
    }
  end
end
for _, HeadColumn in ipairs({2, 5}) do
  Match3CupboardDogDemoLevel.cells[7 + HeadColumn].content = {
    type = "Cupboard",
    hp = 4,
    state = 1,
    openingPolicy = "OpenOnly",
    cupboardDogAmount = 3,
    dogPolicy = "SharedCollectionQuotaV1",
    dogQuotaId = "CupboardDog"
  }
  for _, Offset in ipairs({
    {0, 1},
    {1, 0},
    {1, 1}
  }) do
    Match3CupboardDogDemoLevel.cells[(1 + Offset[1]) * 7 + HeadColumn + Offset[2]].content = {
      type = "Body",
      headItemType = "Cupboard",
      headPos = {r = 2, c = HeadColumn}
    }
  end
end
return Match3CupboardDogDemoLevel
