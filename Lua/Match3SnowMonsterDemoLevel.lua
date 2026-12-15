local Match3SnowMonsterDemoLevel = {
  schemaVersion = 2,
  id = "SnowMonsterDemo",
  name = "\233\155\170\230\128\170\229\155\155\230\160\188\229\134\176\233\148\165\228\184\142\229\140\186\229\159\159\233\135\138\230\148\190",
  rows = 7,
  cols = 9,
  moves = 5,
  seed = 211,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {
      kind = "EntityClear",
      type = "SnowMonster",
      count = 1
    }
  },
  items = {
    Hammer = 10,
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
    500,
    1500
  }
}
for RowIndex = 1, Match3SnowMonsterDemoLevel.rows do
  for ColumnIndex = 1, Match3SnowMonsterDemoLevel.cols do
    Match3SnowMonsterDemoLevel.cells[(RowIndex - 1) * Match3SnowMonsterDemoLevel.cols + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex * 2) % 6 + 1
      }
    }
  end
end
for RowIndex = 3, 4 do
  for ColumnIndex = 3, 4 do
    local Cell = Match3SnowMonsterDemoLevel.cells[(RowIndex - 1) * Match3SnowMonsterDemoLevel.cols + ColumnIndex]
    if 3 == RowIndex and 3 == ColumnIndex then
      Cell.content = {
        type = "SnowMonster",
        targetPolicy = "SeededLegalV1"
      }
    else
      Cell.content = {
        type = "Body",
        headItemType = "SnowMonster",
        headPos = {r = 3, c = 3}
      }
    end
  end
end
return Match3SnowMonsterDemoLevel
