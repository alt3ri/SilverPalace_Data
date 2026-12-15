local Match3ProductionTopologyDemoLevel = {
  schemaVersion = 2,
  id = "ProductionTopologyDemo",
  name = "\231\148\159\228\186\167\230\148\182\233\155\134\227\128\129\231\187\179\232\190\185\227\128\129\228\188\160\233\128\129\228\184\142\233\153\144\229\136\182\230\160\135\232\174\176",
  rows = 6,
  cols = 6,
  moves = 40,
  seed = 20261022,
  allowDeadlock = true,
  cells = {},
  goals = {
    {
      kind = "ExitCollect",
      type = "Pod",
      count = 20
    }
  },
  items = {
    Hammer = 60,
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
    1500
  },
  producers = {
    ["1,1"] = {
      queue = {
        {
          entity = {type = "Pod"},
          aliveMax = 1,
          totalMax = 2
        }
      }
    },
    ["1,3"] = {
      queue = {
        {
          entity = {type = "Animal", color = 4}
        }
      }
    }
  },
  collectors = {
    ["6,1"] = {"Pod"}
  },
  portals = {
    ["6,2"] = {r = 1, c = 6}
  },
  restrictions = {
    ["4,3"] = {specialConvertible = false, throwTarget = false}
  },
  ropes = {
    ["3,2:3,3"] = true,
    ["4,4:5,4"] = true
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\155\186\229\174\154\230\156\186\229\136\182\230\160\135\232\175\134\228\184\142\231\156\159\229\174\158\231\148\159\228\186\167\230\148\182\233\155\134\230\138\128\230\156\175\228\186\164\230\142\165\230\161\136\228\190\139"
    }
  }
}
for RowIndex = 1, 6 do
  for ColumnIndex = 1, 6 do
    Match3ProductionTopologyDemoLevel.cells[(RowIndex - 1) * 6 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3ProductionTopologyDemoLevel.cells[1].content.color = 1
Match3ProductionTopologyDemoLevel.cells[2].content.color = 2
Match3ProductionTopologyDemoLevel.cells[3].content.color = 1
Match3ProductionTopologyDemoLevel.cells[8].content.color = 1
return Match3ProductionTopologyDemoLevel
