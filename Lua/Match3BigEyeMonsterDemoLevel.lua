local Match3BigEyeMonsterDemoLevel = {
  schemaVersion = 2,
  id = "BigEyeMonsterDemo",
  rows = 7,
  cols = 7,
  moves = 20,
  seed = 391,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  stars = {
    100,
    500,
    1000
  },
  items = {
    Hammer = 99,
    ForceSwap = 99,
    RocketH = 99,
    RocketV = 99
  },
  itemSlots = {
    "Hammer",
    "ForceSwap",
    "RocketH",
    "RocketV"
  }
}
for CellIndex = 1, 49 do
  Match3BigEyeMonsterDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end
for _, CellIndex in ipairs({
  1,
  10,
  19,
  29
}) do
  Match3BigEyeMonsterDemoLevel.cells[CellIndex].content = {type = "Animal", color = 1}
end

local function MakeBigEyeMonster(Hp, Color, ReleasePolicy)
  local EntitySpec = {
    type = "BigEyeMonster",
    hp = Hp,
    color = Color,
    selectionPolicy = "RowMajorV1",
    lineSpecials = {"LineH", "LineV"},
    releasePolicy = ReleasePolicy,
    activationScope = "CommandV1"
  }
  return EntitySpec
end

Match3BigEyeMonsterDemoLevel.cells[25].content = MakeBigEyeMonster(1, 1, "KeepAndRechargeV1")
Match3BigEyeMonsterDemoLevel.cells[33].content = MakeBigEyeMonster(4, 2, "KeepAndRechargeV1")
Match3BigEyeMonsterDemoLevel.cells[34].content = MakeBigEyeMonster(4, 5, "RemoveOnReleaseV1")
return Match3BigEyeMonsterDemoLevel
