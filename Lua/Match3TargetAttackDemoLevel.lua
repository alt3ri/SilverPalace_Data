local Match3TargetAttackDemoLevel = {
  schemaVersion = 2,
  id = "TargetAttackDemo",
  name = "\229\175\188\229\188\185\228\184\142\232\141\167\229\133\137\232\138\177\233\135\138\230\148\190\230\160\183\228\190\139",
  rows = 5,
  cols = 5,
  moves = 20,
  seed = 20261022,
  allowDeadlock = true,
  cells = {},
  goals = {
    {
      kind = "EntityClear",
      type = "Missile",
      count = 1
    },
    {
      kind = "EntityClear",
      type = "GlowFlower",
      count = 1
    }
  },
  items = {
    Hammer = 20,
    RocketH = 10,
    RocketV = 10,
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
      "\231\139\172\231\171\139\229\174\154\231\130\185\233\135\138\230\148\190\230\149\153\231\168\139\239\188\155\229\164\141\231\148\168\231\142\176\230\156\137\233\163\158\232\161\140\229\146\140\231\155\174\230\160\135\231\136\134\231\130\185UMG"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3TargetAttackDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3TargetAttackDemoLevel.cells[1].content.color = 1
Match3TargetAttackDemoLevel.cells[2].content.color = 2
Match3TargetAttackDemoLevel.cells[3].content.color = 1
Match3TargetAttackDemoLevel.cells[7].content.color = 1
Match3TargetAttackDemoLevel.cells[13].content = {
  type = "Missile",
  hp = 1,
  attackCount = 3
}
Match3TargetAttackDemoLevel.cells[19].content = {
  type = "GlowFlower",
  hp = 2,
  attackCount = 2
}
return Match3TargetAttackDemoLevel
