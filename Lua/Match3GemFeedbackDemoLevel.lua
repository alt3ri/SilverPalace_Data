local Match3GemFeedbackDemoLevel = {
  schemaVersion = 2,
  id = "GemFeedbackDemo",
  name = "\229\133\173\232\137\178\230\182\136\233\153\164\228\184\142\229\174\154\229\144\145\231\148\159\230\136\144\233\133\141\231\189\174",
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
    RocketV = 60,
    Hammer = 60,
    Wand = 60
  },
  itemSlots = {
    "RocketV",
    "Hammer",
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
      "\229\133\173\232\137\178\231\139\172\231\171\139\230\182\136\233\153\164\228\184\142\231\148\159\230\136\144\230\149\153\231\168\139\239\188\140\228\184\141\229\134\146\229\133\133\229\174\152\230\150\185\233\154\190\229\186\166"
    }
  }
}
for CellIndex = 1, 49 do
  Match3GemFeedbackDemoLevel.cells[CellIndex] = {
    content = {type = "Snow", hp = 5}
  }
end
for ColorId = 1, 6 do
  Match3GemFeedbackDemoLevel.cells[(ColorId - 1) * 7 + 1] = {
    content = {type = "Animal", color = ColorId}
  }
end
Match3GemFeedbackDemoLevel.cells[25] = {
  content = {type = "Animal", color = 1}
}
return Match3GemFeedbackDemoLevel
