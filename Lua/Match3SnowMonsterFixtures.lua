local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3SnowMonsterFixtures = {}

function Match3SnowMonsterFixtures.Level(bTwo)
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SnowMonsterDemoLevel"))
  Level.goals = {
    {kind = "Score", count = 99999999},
    {
      kind = "EntityClear",
      type = "SnowMonster",
      count = 9
    }
  }
  if bTwo then
    for RowIndex = 3, 4 do
      for ColumnIndex = 6, 7 do
        local Cell = Level.cells[(RowIndex - 1) * Level.cols + ColumnIndex]
        if 3 == RowIndex and 6 == ColumnIndex then
          Cell.content = {
            type = "SnowMonster",
            targetPolicy = "SeededLegalV1"
          }
        else
          Cell.content = {
            type = "Body",
            headItemType = "SnowMonster",
            headPos = {r = 3, c = 6}
          }
        end
      end
    end
  end
  return Level
end

return Match3Failure.Expose(Match3SnowMonsterFixtures)
