local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3NodeBuilder = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3MechanismNodeBuilder")
local Match3RopeMechanismPresentation = {
  RequiredStyleIds = {
    "Mechanism.Rope"
  },
  RequiredLayerCount = 2
}

function Match3RopeMechanismPresentation.DecorateCells(Board, Nodes, Config)
  local Keys = {}
  for Key in pairs(Board.level.ropes or {}) do
    Keys[#Keys + 1] = Key
  end
  table.sort(Keys)
  for _, Key in ipairs(Keys) do
    local FirstKey, SecondKey = Key:match("^([^:]+):([^:]+)$")
    local FirstRow, FirstColumn = Match3NodeBuilder.ParsePosition(FirstKey)
    local SecondRow, SecondColumn = Match3NodeBuilder.ParsePosition(SecondKey)
    local bHorizontalBar = FirstRow ~= SecondRow
    Match3NodeBuilder.Append(Nodes, Config, "Mechanism.Rope", FirstRow, FirstColumn, bHorizontalBar and 1 or 2, {
      (FirstColumn + SecondColumn) * 0.5 - 0.5,
      (FirstRow + SecondRow) * 0.5 - 0.5
    })
  end
end

return Match3Failure.Expose(Match3RopeMechanismPresentation)
