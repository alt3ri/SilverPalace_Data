local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3NodeBuilder = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3MechanismNodeBuilder")
local Match3PortalMechanismPresentation = {
  RequiredStyleIds = {
    "Mechanism.Portal"
  },
  RequiredLayerCount = 2
}

function Match3PortalMechanismPresentation.DecorateCells(Board, Nodes, Config)
  for PairIndex, Key in ipairs(Match3NodeBuilder.PositionKeys(Board.level.portals)) do
    local RowIndex, ColumnIndex = Match3NodeBuilder.ParsePosition(Key)
    local Target = Board.level.portals[Key]
    local Entrance = Match3NodeBuilder.Append(Nodes, Config, "Mechanism.Portal", RowIndex, ColumnIndex, 1)
    local Exit = Match3NodeBuilder.Append(Nodes, Config, "Mechanism.Portal", Target.r, Target.c, 2)
    Entrance.label = Entrance.label ~= "" and Entrance.label .. PairIndex or ""
    Exit.label = Exit.label ~= "" and Exit.label .. PairIndex or ""
  end
end

return Match3Failure.Expose(Match3PortalMechanismPresentation)
