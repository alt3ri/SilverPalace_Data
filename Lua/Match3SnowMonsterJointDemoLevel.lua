local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3SnowMonsterJointDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SnowMonsterDemoLevel"))
Match3SnowMonsterJointDemoLevel.id = "SnowMonsterJointDemo"
Match3SnowMonsterJointDemoLevel.name = "\229\143\140\233\155\170\230\128\170\229\144\140\230\137\185\232\129\148\229\144\136\229\133\168\229\177\143"
Match3SnowMonsterJointDemoLevel.goals[1].count = 2
for RowIndex = 3, 4 do
  for ColumnIndex = 6, 7 do
    local Cell = Match3SnowMonsterJointDemoLevel.cells[(RowIndex - 1) * Match3SnowMonsterJointDemoLevel.cols + ColumnIndex]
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
return Match3SnowMonsterJointDemoLevel
