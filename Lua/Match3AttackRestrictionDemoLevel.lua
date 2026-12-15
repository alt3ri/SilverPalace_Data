local Match3AttackRestrictionDemoLevel = {
  schemaVersion = 2,
  id = "AttackRestrictionDemo",
  name = "\231\166\129\231\186\191\230\148\187\229\135\187\228\184\142\229\141\149\230\160\188\228\191\157\230\138\164\230\188\148\231\164\186",
  rows = 7,
  cols = 7,
  moves = 20,
  seed = 20261022,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {
    Hammer = 30,
    RocketH = 30,
    RocketV = 30,
    Wand = 30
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
    1000
  },
  restrictions = {
    ["4,2"] = {
      prohibitAttack = {Line = true}
    },
    ["4,6"] = {
      prohibitAttack = {Line = true}
    },
    ["3,3"] = {
      prohibitAttack = {Line = true}
    },
    ["3,6"] = {
      prohibitAttack = {Line = true}
    }
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\231\148\168\230\136\183\230\142\136\230\157\131\233\161\185\231\155\174V1\239\188\154\231\166\129\230\173\162Line\231\177\187\230\148\187\229\135\187\229\143\138\229\133\182\230\151\129\230\182\136\239\188\140\228\184\141\230\136\170\230\150\173\232\183\175\229\190\132\239\188\140\228\184\141\232\135\170\229\138\168\230\152\160\229\176\132\229\174\152\230\150\185Firecracker",
      "\230\151\160\232\161\165\230\163\139\230\138\128\230\156\175\231\155\152\239\188\140\233\157\158\229\142\159\231\137\136\233\154\190\229\186\166\230\136\150\229\133\168500\229\133\179\232\189\172\230\141\162"
    }
  }
}
for RowIndex = 1, 7 do
  for ColumnIndex = 1, 7 do
    Match3AttackRestrictionDemoLevel.cells[(RowIndex - 1) * 7 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3AttackRestrictionDemoLevel.cells[1].content.color = 1
Match3AttackRestrictionDemoLevel.cells[2].content.color = 2
Match3AttackRestrictionDemoLevel.cells[3].content.color = 1
Match3AttackRestrictionDemoLevel.cells[9].content.color = 1
Match3AttackRestrictionDemoLevel.cells[13].content.special = "Bomb"
Match3AttackRestrictionDemoLevel.cells[17].content = {type = "Snow", hp = 2}
Match3AttackRestrictionDemoLevel.cells[20].content = {type = "Snow", hp = 2}
Match3AttackRestrictionDemoLevel.cells[23].content = {type = "Snow", hp = 2}
Match3AttackRestrictionDemoLevel.cells[25].content.special = "LineH"
Match3AttackRestrictionDemoLevel.cells[27].cover = {type = "Cage", hp = 1}
Match3AttackRestrictionDemoLevel.cells[27].ground = {type = "Ice", hp = 2}
return Match3AttackRestrictionDemoLevel
