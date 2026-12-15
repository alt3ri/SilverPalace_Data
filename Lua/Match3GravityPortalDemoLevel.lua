local Match3GravityPortalDemoLevel = {
  schemaVersion = 2,
  id = "GravityPortalDemo",
  name = "\233\149\191\230\142\137\232\144\189\228\184\142\228\188\160\233\128\129\239\188\154\233\148\164\229\135\187\231\172\1722\232\161\140\231\172\1721\229\136\151\233\155\170\229\157\151",
  rows = 6,
  cols = 3,
  moves = 20,
  seed = 20261021,
  refill = false,
  allowDeadlock = true,
  cells = {
    [1] = {
      content = {type = "Animal", color = 1}
    },
    [4] = {
      content = {type = "Snow", hp = 1}
    }
  },
  portals = {
    ["4,1"] = {r = 1, c = 3}
  },
  goals = {
    {kind = "Score", count = 999999}
  },
  items = {Hammer = 20, Wand = 20},
  itemSlots = {"Hammer", "Wand"},
  stars = {
    100,
    500,
    1000
  },
  source = {
    kind = "synthetic",
    adaptations = {
      "\230\151\160\232\161\165\230\163\139/\229\133\129\232\174\184\230\173\187\229\177\128\231\154\132\232\183\175\229\190\132\232\175\138\230\150\173\231\155\152\233\157\162"
    }
  }
}
return Match3GravityPortalDemoLevel
