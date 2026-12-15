local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DigRouteDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3DigWindowDemoLevel"))
Match3DigRouteDemoLevel.id = "DigRouteDemo"
Match3DigRouteDemoLevel.name = "\230\140\150\229\156\176\239\188\154\231\186\184\229\184\166\229\174\140\230\149\180\230\152\190\233\156\178\239\188\143\232\156\151\231\137\155\229\187\182\229\144\142\231\148\159\228\186\167\239\188\143\228\188\160\233\128\129\229\184\166\230\156\137\230\149\136\232\190\185"
Match3DigRouteDemoLevel.allowDeadlock = nil
Match3DigRouteDemoLevel.goals = {
  {
    kind = "EntityClear",
    type = "MusicBox",
    count = 2
  },
  {
    kind = "ExitCollect",
    type = "Snail",
    count = 2
  },
  {
    kind = "EntityClear",
    type = "GemCloud",
    count = 1
  }
}
Match3DigRouteDemoLevel.digMode.routePolicy = "ActiveEdgesV1"
Match3DigRouteDemoLevel.digMode.stages[1].gates = {
  {
    r = 9,
    c = 9,
    slot = "content"
  }
}
Match3DigRouteDemoLevel.digMode.stages[2].gates = {
  {
    r = 13,
    c = 9,
    slot = "content"
  }
}
for _, RowIndex in ipairs({9, 13}) do
  Match3DigRouteDemoLevel.cells[(RowIndex - 1) * 9 + 5].content = {
    type = "Animal",
    color = (RowIndex * 2 + 5) % 6 + 1
  }
  Match3DigRouteDemoLevel.cells[(RowIndex - 1) * 9 + 9].content = {type = "Snow", hp = 1}
end
Match3DigRouteDemoLevel.routes = {
  {
    id = "Music.Early",
    kind = "MusicBox",
    bLoop = false,
    retractPolicy = "OneSegmentPerAttackV1",
    nodes = {
      {r = 3, c = 6},
      {r = 3, c = 7}
    }
  },
  {
    id = "Music.Frontier",
    kind = "MusicBox",
    bLoop = false,
    retractPolicy = "OneSegmentPerAttackV1",
    nodes = {
      {r = 9, c = 3},
      {r = 10, c = 3},
      {r = 10, c = 4}
    }
  },
  {
    id = "Belt.Frontier",
    kind = "Transmission",
    bLoop = true,
    carryPolicy = "MovableContents",
    nodes = {
      {r = 9, c = 1},
      {r = 10, c = 1},
      {r = 11, c = 1}
    }
  },
  {
    id = "Snail.Frontier",
    kind = "SnailPath",
    bLoop = false,
    movementPolicy = "ConsumeLightQueueV1",
    sharedLightPolicy = "AllMembershipsV1",
    collectorIndex = 3,
    initialLights = {2, 3},
    nodes = {
      {r = 9, c = 6},
      {r = 10, c = 6},
      {r = 11, c = 6}
    }
  },
  {
    id = "Snail.Hidden",
    kind = "SnailPath",
    bLoop = false,
    movementPolicy = "ConsumeLightQueueV1",
    sharedLightPolicy = "AllMembershipsV1",
    collectorIndex = 3,
    initialLights = {},
    nodes = {
      {r = 10, c = 8},
      {r = 11, c = 8},
      {r = 12, c = 8}
    },
    producer = {
      type = "CustomProducer",
      productionPolicy = "ValidSwapCreditV1",
      initialCount = 1,
      swapInterval = 1,
      aliveMax = 1,
      totalMax = 1
    }
  }
}
for _, Route in ipairs(Match3DigRouteDemoLevel.routes) do
  if Route.kind == "MusicBox" then
    for NodeIndex, Position in ipairs(Route.nodes) do
      Match3DigRouteDemoLevel.cells[(Position.r - 1) * 9 + Position.c].content = {
        type = "MusicBox",
        routeId = Route.id,
        nodeIndex = NodeIndex
      }
    end
  end
end
Match3DigRouteDemoLevel.cells[78].content = {
  type = "Snail",
  routeId = "Snail.Frontier",
  nodeIndex = 1
}
for RowIndex = 1, 9 do
  Match3DigRouteDemoLevel.cells[(RowIndex - 1) * 9 + 8] = {hole = true}
end
Match3DigRouteDemoLevel.cells[89].content = nil
return Match3DigRouteDemoLevel
