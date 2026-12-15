local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3SnailProductionDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SnailDemoLevel"))
Match3SnailProductionDemoLevel.id = "SnailProductionDemo"
Match3SnailProductionDemoLevel.name = "\232\156\151\231\137\155\230\156\137\230\149\136\228\186\164\230\141\162\231\148\159\228\186\167\228\184\142\228\184\147\229\177\158\229\133\165\229\143\163"
Match3SnailProductionDemoLevel.routes[1].producer.initialCount = 0
Match3SnailProductionDemoLevel.routes[1].producer.swapInterval = 1
for RowIndex = 1, 5 do
  Match3SnailProductionDemoLevel.cells[(RowIndex - 1) * 5 + 1].content = nil
end
Match3SnailProductionDemoLevel.cells[2].content.color = 1
Match3SnailProductionDemoLevel.cells[3].content.color = 2
Match3SnailProductionDemoLevel.cells[4].content.color = 1
Match3SnailProductionDemoLevel.cells[8].content.color = 1
return Match3SnailProductionDemoLevel
