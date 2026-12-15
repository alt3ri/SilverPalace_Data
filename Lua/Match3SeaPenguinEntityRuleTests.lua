local Match3FootprintFixtures = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Tests/Match3FootprintFixtures")

local function Match3SeaPenguinEntityRuleTests(Catalog)
  Match3FootprintFixtures.CheckEntity(Catalog, "SeaPenguin", nil, 1, 2)
  Match3FootprintFixtures.CheckEntity(Catalog, "SeaPenguin", 10, 2, 1)
end

return Match3SeaPenguinEntityRuleTests
