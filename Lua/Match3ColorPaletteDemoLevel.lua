local Match3ColorPaletteDemoLevel = {
  schemaVersion = 2,
  id = "ColorPaletteDemo",
  name = "\229\133\173\232\137\178\230\176\148\231\144\131\227\128\129\231\164\188\231\155\146\228\184\142\229\164\167\231\156\188\228\187\148\232\181\132\228\186\167\230\163\128\230\159\165",
  rows = 7,
  cols = 9,
  moves = 30,
  seed = 20261023,
  refill = false,
  allowDeadlock = true,
  cells = {},
  goals = {
    {kind = "Score", count = 999999}
  },
  stars = {
    100,
    500,
    1500
  },
  items = {
    Hammer = 99,
    RocketH = 99,
    RocketV = 99,
    ForceSwap = 99
  },
  itemSlots = {
    "Hammer",
    "RocketH",
    "RocketV",
    "ForceSwap"
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\229\133\173\232\137\178\232\181\132\228\186\167\229\143\175\231\142\169\230\163\128\230\159\165\231\155\152\239\188\140\228\184\141\230\152\175\229\174\152\230\150\185\229\142\159\229\133\179\229\184\131\229\177\128\230\136\150\233\154\190\229\186\166"
    }
  }
}
for CellIndex = 1, 63 do
  Match3ColorPaletteDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end
for ColorIndex = 1, 6 do
  Match3ColorPaletteDemoLevel.cells[ColorIndex].content = {
    type = "Balloon",
    color = ColorIndex,
    countDownVal = 20
  }
  Match3ColorPaletteDemoLevel.cells[18 + ColorIndex].content = {
    type = "Gift",
    color = ColorIndex,
    propList = {
      {item = "Hammer", count = 1}
    }
  }
  Match3ColorPaletteDemoLevel.cells[36 + ColorIndex].content = {
    type = "BigEyeMonster",
    color = ColorIndex,
    hp = 4,
    selectionPolicy = "RowMajorV1",
    lineSpecials = {"LineH", "LineV"},
    releasePolicy = "KeepAndRechargeV1",
    activationScope = "CommandV1"
  }
end
return Match3ColorPaletteDemoLevel
