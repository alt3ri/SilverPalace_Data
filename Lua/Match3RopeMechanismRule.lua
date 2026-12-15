local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3RopeMechanismRule = {}

function Match3RopeMechanismRule.Blocks(Level, RowIndex, ColumnIndex, TargetRowIndex, TargetColumnIndex)
  local Match3BoardModel = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3BoardModel")
  return (Level.ropes or {})[Match3BoardModel.Edge(RowIndex, ColumnIndex, TargetRowIndex, TargetColumnIndex)] == true
end

return Match3Failure.Expose(Match3RopeMechanismRule)
