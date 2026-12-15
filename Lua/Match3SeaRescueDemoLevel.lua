local Match3SeaRescueDemoLevel = {
  schemaVersion = 2,
  id = "SeaRescueDemo",
  name = "\229\164\154\230\160\188\230\181\183\230\180\139\231\148\159\231\137\169\230\149\145\230\143\180",
  rows = 7,
  cols = 7,
  moves = 30,
  seed = 20261022,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {
      kind = "Rescue",
      type = "SeaBear",
      count = 99
    },
    {
      kind = "Rescue",
      type = "SeaPenguin",
      count = 99
    },
    {
      kind = "Rescue",
      type = "SeaSeal",
      count = 99
    }
  },
  items = {
    Hammer = 99,
    RocketH = 99,
    RocketV = 99
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV"
  },
  stars = {
    100,
    500,
    1500
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\230\140\137\229\174\152\230\150\185\228\186\148\231\167\141\229\189\162\230\128\129\230\158\132\233\128\160\230\156\128\229\176\143\228\186\164\228\186\146\228\184\142\230\141\162\232\130\164\230\188\148\231\187\131\239\188\140\228\184\141\230\152\175\229\142\159\229\133\179\229\141\161"
    }
  }
}
for RowIndex = 1, 7 do
  for ColumnIndex = 1, 7 do
    Match3SeaRescueDemoLevel.cells[(RowIndex - 1) * 7 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
local Placements = {
  {
    Type = "SeaBear",
    Row = 1,
    Column = 1,
    Rows = 3,
    Cols = 3
  },
  {
    Type = "SeaPenguin",
    Row = 1,
    Column = 5,
    Rows = 2,
    Cols = 1
  },
  {
    Type = "SeaPenguin",
    Row = 3,
    Column = 5,
    Rows = 1,
    Cols = 2,
    State = 10
  },
  {
    Type = "SeaSeal",
    Row = 5,
    Column = 1,
    Rows = 2,
    Cols = 3
  },
  {
    Type = "SeaSeal",
    Row = 4,
    Column = 5,
    Rows = 3,
    Cols = 2,
    State = 10
  }
}
for _, Placement in ipairs(Placements) do
  for RowOffset = 0, Placement.Rows - 1 do
    for ColumnOffset = 0, Placement.Cols - 1 do
      local Cell = Match3SeaRescueDemoLevel.cells[(Placement.Row + RowOffset - 1) * 7 + Placement.Column + ColumnOffset]
      if Cell.underlay then
        _SP.Logger.LogError("[Match3GameTest] \230\160\183\228\190\139\229\164\154\230\160\188\228\184\141\232\131\189\233\135\141\229\143\160")
        return nil
      end
      if 0 == RowOffset and 0 == ColumnOffset then
        Cell.underlay = {
          type = Placement.Type,
          state = Placement.State
        }
      else
        Cell.underlay = {
          type = "Body",
          headItemType = Placement.Type,
          headPos = {
            r = Placement.Row,
            c = Placement.Column
          }
        }
      end
      Cell.ground = {
        type = "Ice",
        hp = "SeaSeal" == Placement.Type and 2 or 1
      }
    end
  end
end
return Match3SeaRescueDemoLevel
