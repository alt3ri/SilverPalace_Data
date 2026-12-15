local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3NodeBuilder = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3MechanismNodeBuilder")
local Match3ThrowRestrictionMechanismPresentation = {
  RequiredStyleIds = {
    "Mechanism.ThrowRestriction"
  },
  RequiredLayerCount = 4
}

function Match3ThrowRestrictionMechanismPresentation.DecorateCells(Board, Nodes, Config)
  for _, Key in ipairs(Match3NodeBuilder.PositionKeys(Board.level.restrictions)) do
    local RowIndex, ColumnIndex = Match3NodeBuilder.ParsePosition(Key)
    local Flags = Board.level.restrictions[Key]
    if Flags.specialConvertible == false then
      Match3NodeBuilder.Append(Nodes, Config, "Mechanism.ThrowRestriction", RowIndex, ColumnIndex, 1)
    end
    if false == Flags.throwTarget then
      Match3NodeBuilder.Append(Nodes, Config, "Mechanism.ThrowRestriction", RowIndex, ColumnIndex, 2)
    end
    local Priorities = Flags.lowPriorityThrow or {}
    if Priorities.Roost then
      Match3NodeBuilder.Append(Nodes, Config, "Mechanism.ThrowRestriction", RowIndex, ColumnIndex, 3)
    end
    if Priorities.Venom then
      Match3NodeBuilder.Append(Nodes, Config, "Mechanism.ThrowRestriction", RowIndex, ColumnIndex, 4)
    end
  end
end

return Match3Failure.Expose(Match3ThrowRestrictionMechanismPresentation)
