local Match3SeaFlagSource272Level = {
  schemaVersion = 2,
  id = "SeaFlagSource272",
  name = "\230\157\165\230\186\144272\230\160\135\232\174\176\229\136\157\229\167\139\229\140\150\230\138\128\230\156\175\230\148\185\231\188\150",
  rows = 9,
  cols = 9,
  moves = 23,
  seed = 20261022,
  refill = true,
  allowInitialMatches = true,
  allowDeadlock = true,
  colorWeights = {
    1,
    1,
    1,
    0,
    1,
    1
  },
  goals = {
    {
      kind = "Rescue",
      type = "SeaSeal",
      count = 1
    },
    {
      kind = "Rescue",
      type = "SeaBear",
      count = 1
    },
    {
      kind = "Rescue",
      type = "SeaPenguin",
      count = 3
    }
  },
  initializers = {
    {
      id = "SeaFlag.Source272",
      kind = "SeaFlag",
      selectionPolicy = "SeededPackingV1",
      groups = {
        {
          entityType = "SeaPenguin",
          count = 3,
          states = {0, 10},
          cells = {
            {r = 1, c = 1},
            {r = 1, c = 3},
            {r = 1, c = 5},
            {r = 1, c = 7},
            {r = 1, c = 9},
            {r = 2, c = 1},
            {r = 2, c = 3},
            {r = 2, c = 5},
            {r = 2, c = 7},
            {r = 2, c = 9}
          }
        },
        {
          entityType = "SeaSeal",
          count = 1,
          states = {0, 10},
          cells = {
            {r = 4, c = 1},
            {r = 4, c = 2},
            {r = 4, c = 3},
            {r = 4, c = 4},
            {r = 4, c = 6},
            {r = 4, c = 7},
            {r = 4, c = 8},
            {r = 4, c = 9},
            {r = 5, c = 1},
            {r = 5, c = 2},
            {r = 5, c = 3},
            {r = 5, c = 4},
            {r = 5, c = 6},
            {r = 5, c = 7},
            {r = 5, c = 8},
            {r = 5, c = 9}
          }
        },
        {
          entityType = "SeaBear",
          count = 1,
          states = {0},
          cells = {
            {r = 7, c = 1},
            {r = 7, c = 2},
            {r = 7, c = 3},
            {r = 7, c = 7},
            {r = 7, c = 8},
            {r = 7, c = 9},
            {r = 8, c = 1},
            {r = 8, c = 2},
            {r = 8, c = 3},
            {r = 8, c = 7},
            {r = 8, c = 8},
            {r = 8, c = 9},
            {r = 9, c = 1},
            {r = 9, c = 2},
            {r = 9, c = 3},
            {r = 9, c = 7},
            {r = 9, c = 8},
            {r = 9, c = 9}
          }
        }
      }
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
    30000,
    45000,
    60000
  },
  source = {
    kind = "adapted",
    level = 272,
    file = "\230\149\176\230\141\174.js",
    sha256 = "37bdbe26575949eb898163495bd522901d8f20c52b3e1d9438cc1ddf3ae74f9d",
    sourceCounts = {
      Animal = 18,
      Producer = 9,
      Ice = 60,
      SeaFlag = 44,
      Snow = 25
    },
    sourceTargets = {
      SeaSeal = 1,
      SeaBear = 1,
      SeaPenguin = 3
    },
    adaptations = {
      "\228\191\157\231\149\1539\195\1519\227\128\12923\230\173\165\227\128\12918\229\138\168\231\137\169\227\128\12925\233\155\170\229\157\151\227\128\12960\229\134\176\227\128\12944\228\184\170\229\136\134\231\177\187\229\158\139\230\160\135\232\174\176\239\188\155\231\155\174\230\160\135\228\187\1333\228\188\129\233\185\133/1\230\181\183\232\177\185/1\230\181\183\231\134\138\227\128\130",
      "\228\189\191\231\148\168\230\152\190\229\188\143SeededPackingV1\227\128\129\231\142\176\230\156\137\228\186\148\231\167\141\231\148\159\231\137\169\229\189\162\230\128\129\229\146\140\231\177\187\229\158\139mask\239\188\155\228\184\141\229\163\176\231\167\176\229\142\159\231\137\136\228\189\141\231\189\174\233\128\137\230\139\169\230\136\150\233\154\143\230\156\186\229\186\143\229\136\151\228\184\128\232\135\180\227\128\130",
      "\230\152\142\231\161\174\231\167\187\233\153\1649\228\184\170Producer\229\143\138\229\133\182\230\156\170\232\191\152\229\142\159\231\148\159\228\186\167\229\143\130\230\149\176\239\188\140\233\135\135\231\148\168\233\161\185\231\155\174\233\187\152\232\174\164\232\161\165\230\163\139\239\188\155\228\184\141\230\152\175\229\174\140\230\149\180\230\157\165\230\186\144\229\133\179\229\133\188\229\174\185\227\128\130",
      "\230\157\165\230\186\144\230\151\160\232\137\178\229\138\168\231\137\169\228\189\191\231\148\168\228\186\148\232\137\178\230\138\128\230\156\175\233\133\141\232\137\178\239\188\140\229\157\144\230\160\135\239\188\1541,1;1,3;1,4;1,5;1,6;1,7;1,9;2,2;2,4;2,5;2,6;2,8",
      "\229\133\129\232\174\184\229\136\157\229\167\139\229\155\186\229\174\154\229\140\185\233\133\141\239\188\155\229\186\147\229\173\15299\228\184\186\232\175\138\230\150\173\233\133\141\231\189\174\239\188\140\228\184\141\229\164\141\229\136\187\233\154\190\229\186\166\227\128\130"
    }
  },
  cells = {
    {
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 1},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 1},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 1},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 2},
      ground = {type = "Ice", hp = 1}
    },
    {},
    {
      content = {type = "Snow", hp = 2},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Snow", hp = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      content = {type = "Snow", hp = 3}
    },
    {},
    {
      content = {type = "Snow", hp = 3}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      content = {type = "Snow", hp = 3}
    },
    {},
    {
      content = {type = "Snow", hp = 3}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      content = {type = "Snow", hp = 3}
    },
    {hole = true},
    {
      content = {type = "Snow", hp = 3}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    },
    {
      ground = {type = "Ice", hp = 2}
    }
  }
}
return Match3SeaFlagSource272Level
