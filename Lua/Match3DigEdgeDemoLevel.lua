local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DigEdgeDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3DigWindowDemoLevel"))
Match3DigEdgeDemoLevel.id = "DigEdgeDemo"
Match3DigEdgeDemoLevel.name = "\230\140\150\229\156\176\229\134\176\232\190\185\239\188\154\231\171\175\231\130\185\230\152\190\233\156\178\239\188\143\233\128\128\229\156\186\228\191\157\230\138\164\239\188\143\229\136\134\229\177\130\229\143\141\233\166\136\239\188\136\233\161\185\231\155\174V1\239\188\137"
Match3DigEdgeDemoLevel.allowDeadlock = nil
Match3DigEdgeDemoLevel.seed = 1882026
Match3DigEdgeDemoLevel.digMode.edgePolicy = "VisibleEndpointV1"
Match3DigEdgeDemoLevel.digMode.stages[1].gates = {
  {
    r = 9,
    c = 9,
    slot = "content"
  }
}
Match3DigEdgeDemoLevel.digMode.stages[2].gates = {
  {
    r = 13,
    c = 9,
    slot = "content"
  }
}
for _, Position in ipairs({
  {r = 9, c = 5},
  {r = 13, c = 5}
}) do
  Match3DigEdgeDemoLevel.cells[(Position.r - 1) * 9 + Position.c].content = {
    type = "Animal",
    color = (Position.r * 2 + Position.c) % 6 + 1
  }
end
Match3DigEdgeDemoLevel.cells[81].content = {type = "Snow", hp = 1}
Match3DigEdgeDemoLevel.cells[117].content = {type = "Snow", hp = 1}
for _, Cell in ipairs(Match3DigEdgeDemoLevel.cells) do
  if Cell.content and Cell.content.type == "Animal" then
    Cell.content, Cell.randomAnimal = nil, true
  end
end
Match3DigEdgeDemoLevel.goals = {
  {
    kind = "EntityClear",
    type = "Icicle",
    count = 7
  },
  {
    kind = "LayerClear",
    type = "Icicle",
    count = 10
  },
  {
    kind = "EntityClear",
    type = "GemCloud",
    count = 1
  }
}
Match3DigEdgeDemoLevel.edgeObstacles = {
  ["0,5:1,5"] = {
    entity = {type = "Icicle", hp = 1}
  },
  ["3,3:3,4"] = {
    entity = {type = "Icicle", hp = 2}
  },
  ["4,7:5,7"] = {
    entity = {type = "Icicle", hp = 1}
  },
  ["10,2:9,2"] = {
    entity = {type = "Icicle", hp = 2},
    blockGenerationA = true
  },
  ["11,6:11,7"] = {
    entity = {type = "Icicle", hp = 2}
  },
  ["8,8:9,8"] = {
    entity = {type = "Icicle", hp = 1}
  },
  ["17,1:18,1"] = {
    entity = {type = "Icicle", hp = 1}
  }
}
return Match3DigEdgeDemoLevel
