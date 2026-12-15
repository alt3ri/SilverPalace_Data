local Match3SeaSource256Level = {
  schemaVersion = 2,
  id = "SeaSource256",
  name = "\230\157\165\230\186\144256\230\181\183\230\180\139\231\148\159\231\137\169\230\138\128\230\156\175\230\148\185\231\188\150",
  rows = 9,
  cols = 9,
  moves = 30,
  seed = 20261022,
  refill = true,
  allowInitialMatches = true,
  allowDeadlock = true,
  goals = {
    {
      kind = "Rescue",
      type = "SeaPenguin",
      count = 3
    },
    {
      kind = "Rescue",
      type = "SeaSeal",
      count = 4
    },
    {
      kind = "Rescue",
      type = "SeaBear",
      count = 2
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
    1000,
    5000
  },
  source = {
    kind = "adapted",
    level = 256,
    file = "\230\149\176\230\141\174.js",
    sha256 = "37bdbe26575949eb898163495bd522901d8f20c52b3e1d9438cc1ddf3ae74f9d",
    adaptations = {
      "\228\191\157\231\149\1539\195\1519\229\184\131\229\177\128/49\229\138\168\231\137\169/49\229\134\176/9\229\164\180\233\131\168/39Body/\230\157\165\230\186\144\231\155\174\230\160\135\229\146\14030\230\173\165\227\128\130",
      "\230\152\142\231\161\174\231\167\187\233\153\1647\228\184\170Producer\229\146\1409\228\184\170Flag\239\188\155\228\189\191\231\148\168\233\161\185\231\155\174\233\187\152\232\174\164\232\161\165\230\163\139\239\188\140\228\184\141\228\187\163\232\161\168\229\142\159\231\148\159\228\186\167/\230\138\149\230\148\190\232\175\173\228\185\137\229\133\188\229\174\185\227\128\130",
      "\230\157\165\230\186\144\230\151\160\233\162\156\232\137\178Animal\230\148\185\228\184\186\231\161\174\229\174\154\230\128\167\230\138\128\230\156\175\233\162\156\232\137\178\239\188\140\229\157\144\230\160\135\239\188\1545,3",
      "\229\133\129\232\174\184\230\157\165\230\186\144\229\155\186\229\174\154\229\140\185\233\133\141\239\188\155\229\186\147\229\173\15299/\230\152\159\231\186\167\228\184\186\232\175\138\230\150\173\233\133\141\231\189\174\239\188\140\228\184\141\229\164\141\229\136\187\229\142\159\231\137\136\233\154\190\229\186\166\229\146\140\233\154\143\230\156\186\227\128\130"
    }
  },
  cells = {
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1},
      underlay = {type = "SeaBear"}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 2, r = 2}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 2, r = 2}
      },
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 1},
      underlay = {type = "SeaBear"}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 6, r = 2}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 6, r = 2}
      },
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {hole = true},
    {hole = true},
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 2, r = 2}
      },
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 2, r = 2}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 2, r = 2}
      },
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 1},
      underlay = {type = "SeaPenguin"}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 6, r = 2}
      },
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 6, r = 2}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 6, r = 2}
      },
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 1}
    },
    {hole = true},
    {hole = true},
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 2, r = 2}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 2, r = 2}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 2, r = 2}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaPenguin",
        headPos = {c = 5, r = 3}
      },
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 6, r = 2}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 6, r = 2}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 1}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaBear",
        headPos = {c = 6, r = 2}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 1}
    },
    {hole = true},
    {hole = true},
    {
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 2},
      underlay = {type = "SeaSeal"}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 2, r = 5}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 2, r = 5}
      },
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 2}
    },
    {
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 2},
      underlay = {type = "SeaPenguin"}
    },
    {
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 2},
      underlay = {type = "SeaSeal"}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 6, r = 5}
      },
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 6, r = 5}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 2}
    },
    {hole = true},
    {hole = true},
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 2, r = 5}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 2, r = 5}
      },
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 2, r = 5}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaPenguin",
        headPos = {c = 5, r = 5}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 6, r = 5}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 6, r = 5}
      },
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 6, r = 5}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 2}
    },
    {hole = true},
    {hole = true},
    {
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 2},
      underlay = {type = "SeaSeal"}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 2, r = 7}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 2, r = 7}
      },
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 2}
    },
    {
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 2},
      underlay = {type = "SeaPenguin"}
    },
    {
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 2},
      underlay = {type = "SeaSeal"}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 6, r = 7}
      },
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 6, r = 7}
      },
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 2}
    },
    {hole = true},
    {hole = true},
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 2, r = 7}
      },
      content = {type = "Animal", color = 5},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 2, r = 7}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 2, r = 7}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaPenguin",
        headPos = {c = 5, r = 7}
      },
      content = {type = "Animal", color = 6},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 6, r = 7}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 6, r = 7}
      },
      content = {type = "Animal", color = 2},
      ground = {type = "Ice", hp = 2}
    },
    {
      underlay = {
        type = "Body",
        headItemType = "SeaSeal",
        headPos = {c = 6, r = 7}
      },
      content = {type = "Animal", color = 3},
      ground = {type = "Ice", hp = 2}
    },
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true},
    {hole = true}
  }
}
return Match3SeaSource256Level
