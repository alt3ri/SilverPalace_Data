local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3NodeBuilder = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3MechanismNodeBuilder")
local Match3SpawnLimitMechanismPresentation = {
  RequiredStyleIds = {
    "Mechanism.SpawnLimit"
  }
}

function Match3SpawnLimitMechanismPresentation.DecorateCells(Board, Nodes, Config)
  for _, Key in ipairs(Match3NodeBuilder.PositionKeys(Board.level.producers)) do
    local Producer = Board.level.producers[Key]
    local bLimited = false
    for _, Entry in ipairs(Producer.queue or {}) do
      if Entry.aliveMax ~= nil or nil ~= Entry.totalMax then
        bLimited = true
        break
      end
    end
    if Producer.sharedGroup then
      local Configuration = Board.level.sharedProduction
      for _, RuleId in ipairs(Configuration.groups[Producer.sharedGroup]) do
        local Rule = Configuration.rules[RuleId]
        bLimited = bLimited or Rule.aliveMax ~= nil or nil ~= Rule.totalMax or nil ~= Rule.perCommandMax or (Rule.minimumSwaps or 0) > 0 or (Rule.intervalSwaps or 0) > 0
      end
    end
    if bLimited then
      local RowIndex, ColumnIndex = Match3NodeBuilder.ParsePosition(Key)
      Match3NodeBuilder.Append(Nodes, Config, "Mechanism.SpawnLimit", RowIndex, ColumnIndex)
    end
  end
end

return Match3Failure.Expose(Match3SpawnLimitMechanismPresentation)
