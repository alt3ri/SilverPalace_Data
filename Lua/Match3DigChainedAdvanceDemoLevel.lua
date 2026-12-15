local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DigChainedAdvanceDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3DigWindowDemoLevel"))
Match3DigChainedAdvanceDemoLevel.id = "DigChainedAdvanceDemo"
Match3DigChainedAdvanceDemoLevel.name = "\230\140\150\229\156\176\239\188\154\229\144\140\228\184\128\230\173\165\232\191\158\231\187\173\230\143\173\231\164\186\228\184\164\233\152\182\230\174\181\239\188\136\233\161\185\231\155\174V1\239\188\137"
Match3DigChainedAdvanceDemoLevel.refill = false
Match3DigChainedAdvanceDemoLevel.cells[77].content.hp = 1
Match3DigChainedAdvanceDemoLevel.cells[78].content = {type = "DigCloud", hp = 1}
Match3DigChainedAdvanceDemoLevel.digMode.stages[2].gates = {
  {
    r = 9,
    c = 6,
    slot = "content"
  }
}
return Match3DigChainedAdvanceDemoLevel
