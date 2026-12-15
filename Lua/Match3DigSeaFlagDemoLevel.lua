local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DigSeaFlagDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3DigWindowDemoLevel"))
Match3DigSeaFlagDemoLevel.id = "DigSeaFlagDemo"
Match3DigSeaFlagDemoLevel.name = "\230\140\150\229\156\176\239\188\154\230\181\183\230\180\139\230\160\135\232\174\176\229\133\168\231\155\152\229\136\157\229\167\139\229\140\150\239\188\143\233\154\144\232\151\143\232\186\171\228\187\189\239\188\143\230\149\145\230\143\180"
Match3DigSeaFlagDemoLevel.allowDeadlock = nil
Match3DigSeaFlagDemoLevel.seed = 2722026
Match3DigSeaFlagDemoLevel.goals = {
  {
    kind = "Rescue",
    type = "SeaPenguin",
    count = 2
  },
  {
    kind = "Rescue",
    type = "SeaSeal",
    count = 1
  },
  {
    kind = "Rescue",
    type = "SeaBear",
    count = 1
  }
}
Match3DigSeaFlagDemoLevel.digMode.footprintPolicy = "VisiblePartsAtomicV1"
Match3DigSeaFlagDemoLevel.digMode.initializationPolicy = "GlobalBeforeFillV1"
Match3DigSeaFlagDemoLevel.digMode.stages[1].gates = {
  {
    r = 9,
    c = 9,
    slot = "content"
  }
}
Match3DigSeaFlagDemoLevel.digMode.stages[2].gates = {
  {
    r = 13,
    c = 9,
    slot = "content"
  }
}
for _, Position in ipairs({
  {9, 5},
  {13, 5},
  {17, 5}
}) do
  local RowIndex, ColumnIndex = Position[1], Position[2]
  Match3DigSeaFlagDemoLevel.cells[(RowIndex - 1) * 9 + ColumnIndex].content = {
    type = "Animal",
    color = (RowIndex * 2 + ColumnIndex) % 6 + 1
  }
end
Match3DigSeaFlagDemoLevel.cells[81].content = {type = "Snow", hp = 1}
Match3DigSeaFlagDemoLevel.cells[117].content = {type = "Snow", hp = 1}
local PenguinGroup = {
  entityType = "SeaPenguin",
  count = 2,
  states = {0},
  cells = {}
}
local SealGroup = {
  entityType = "SeaSeal",
  count = 1,
  states = {0},
  cells = {}
}
local BearGroup = {
  entityType = "SeaBear",
  count = 1,
  states = {0},
  cells = {}
}

local function AddMask(Group, RowIndex, ColumnIndex, Height, Width)
  for RowOffset = 0, Height - 1 do
    for ColumnOffset = 0, Width - 1 do
      Group.cells[#Group.cells + 1] = {
        r = RowIndex + RowOffset,
        c = ColumnIndex + ColumnOffset
      }
    end
  end
end

AddMask(PenguinGroup, 3, 1, 2, 1)
AddMask(PenguinGroup, 9, 3, 2, 1)
AddMask(SealGroup, 12, 1, 2, 3)
AddMask(BearGroup, 15, 6, 3, 3)
for _, Position in ipairs({
  {4, 1},
  {10, 3},
  {13, 1},
  {17, 6}
}) do
  Match3DigSeaFlagDemoLevel.cells[(Position[1] - 1) * 9 + Position[2]].ground = {type = "Ice", hp = 1}
end
Match3DigSeaFlagDemoLevel.initializers = {
  {
    id = "DigSeaFlag.Global",
    kind = "SeaFlag",
    selectionPolicy = "SeededPackingV1",
    groups = {
      PenguinGroup,
      SealGroup,
      BearGroup
    }
  }
}
Match3DigSeaFlagDemoLevel.source = {
  kind = "synthetic",
  adaptations = {
    "\230\181\183\230\180\139\230\160\135\232\174\176\232\183\168\230\140\150\229\156\176\231\170\151\229\143\163\228\184\186\233\161\185\231\155\174GlobalBeforeFillV1\230\137\169\229\177\149\239\188\140\228\184\141\232\191\152\229\142\159\229\142\159\231\137\136\233\128\137\231\130\185/\230\187\154\229\177\143\231\174\151\230\179\149\227\128\130"
  }
}
return Match3DigSeaFlagDemoLevel
