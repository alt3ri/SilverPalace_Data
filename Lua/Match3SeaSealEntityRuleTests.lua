local Match3FootprintFixtures = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Tests/Match3FootprintFixtures")

local function Match3SeaSealEntityRuleTests(Catalog)
  Match3FootprintFixtures.CheckEntity(Catalog, "SeaSeal", nil, 3, 2)
  Match3FootprintFixtures.CheckEntity(Catalog, "SeaSeal", 10, 2, 3)
end

return Match3SeaSealEntityRuleTests
