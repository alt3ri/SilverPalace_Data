local Match3FootprintFixtures = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Tests/Match3FootprintFixtures")

local function Match3SeaBearEntityRuleTests(Catalog)
  Match3FootprintFixtures.CheckEntity(Catalog, "SeaBear", nil, 3, 3)
end

return Match3SeaBearEntityRuleTests
