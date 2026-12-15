local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3NodeBuilder = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3MechanismNodeBuilder")
local Match3ProducerMechanismPresentation = {
  RequiredStyleIds = {
    "Mechanism.Producer"
  }
}

function Match3ProducerMechanismPresentation.DecorateCells(Board, Nodes, Config)
  for _, Key in ipairs(Match3NodeBuilder.PositionKeys(Board.level.producers)) do
    local RowIndex, ColumnIndex = Match3NodeBuilder.ParsePosition(Key)
    Match3NodeBuilder.Append(Nodes, Config, "Mechanism.Producer", RowIndex, ColumnIndex)
  end
end

return Match3Failure.Expose(Match3ProducerMechanismPresentation)
