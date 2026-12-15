local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SpawnLimitMechanismRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Mechanisms/Match3SpawnLimitMechanismRule")
local Match3FiniteSequenceProducerRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Mechanisms/Match3FiniteSequenceProducerRule")
local Match3ProducerMechanismRule = {}

function Match3ProducerMechanismRule.Choose(RuleContext, Producer, State)
  if Producer.queuePolicy == "FiniteSequenceV1" then
    local Entry, QueueIndex = Match3FiniteSequenceProducerRule.Choose(Producer, State)
    if Entry and Match3SpawnLimitMechanismRule.Allows(RuleContext, Entry, State.counts[QueueIndex] or 0) then
      return Entry.entity, QueueIndex
    end
    return nil
  end
  local Queue = Producer.queue
  for Offset = 1, #Queue do
    local Index = (State.cursor + Offset - 2) % #Queue + 1
    local Entry = Queue[Index]
    if Match3SpawnLimitMechanismRule.Allows(RuleContext, Entry, State.counts[Index] or 0) then
      return Entry.entity, Index
    end
  end
end

function Match3ProducerMechanismRule.Commit(Producer, State, QueueIndex)
  State.counts[QueueIndex] = (State.counts[QueueIndex] or 0) + 1
  if Producer.queuePolicy == "FiniteSequenceV1" then
    Match3FiniteSequenceProducerRule.Commit(Producer, State, QueueIndex)
  else
    State.cursor = QueueIndex % #Producer.queue + 1
  end
end

return Match3Failure.Expose(Match3ProducerMechanismRule)
