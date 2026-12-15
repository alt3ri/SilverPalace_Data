local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3NodeBuilder = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3MechanismNodeBuilder")
local Match3CollectorMechanismPresentation = {
  RequiredStyleIds = {
    "Mechanism.Collector"
  }
}

function Match3CollectorMechanismPresentation.DecorateCells(Board, Nodes, Config)
  for _, Key in ipairs(Match3NodeBuilder.PositionKeys(Board.level.collectors)) do
    local RowIndex, ColumnIndex = Match3NodeBuilder.ParsePosition(Key)
    Match3NodeBuilder.Append(Nodes, Config, "Mechanism.Collector", RowIndex, ColumnIndex)
  end
end

return Match3Failure.Expose(Match3CollectorMechanismPresentation)
