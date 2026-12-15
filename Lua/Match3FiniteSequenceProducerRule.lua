local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3FiniteSequenceProducerRule = {}

function Match3FiniteSequenceProducerRule.Validate(Producer)
  if not (type(Producer.cycleTimes) == "number" and 0 == Producer.cycleTimes % 1 and Producer.cycleTimes >= 1) or not (Producer.cycleTimes <= 10000) then
    return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167cycleTimes\229\191\133\233\161\187\228\184\1861\226\128\14810000\230\149\180\230\149\176")
  end
  local EntryCount = 0
  for QueueIndex in pairs(Producer.queue) do
    if not (type(QueueIndex) == "number" and 0 == QueueIndex % 1 and QueueIndex >= 1) or not (QueueIndex <= #Producer.queue) then
      return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167queue\229\191\133\233\161\187\228\184\186\232\191\158\231\187\173\230\149\176\231\187\132")
    end
    EntryCount = EntryCount + 1
  end
  if EntryCount ~= #Producer.queue then
    return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167queue\228\184\141\232\131\189\229\144\171\231\169\186\230\180\158")
  end
  for _, Entry in ipairs(Producer.queue) do
    local RepeatCount = Entry.repeatCount == nil and 1 or Entry.repeatCount
    if not (type(RepeatCount) == "number" and 0 == RepeatCount % 1 and RepeatCount >= 1) or not (RepeatCount <= 10000) then
      return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167repeatCount\229\191\133\233\161\187\228\184\1861\226\128\14810000\230\149\180\230\149\176")
    end
  end
end

function Match3FiniteSequenceProducerRule.Choose(Producer, State)
  if (State.completedCycles or 0) >= Producer.cycleTimes then
    return nil
  end
  return Producer.queue[State.cursor], State.cursor
end

function Match3FiniteSequenceProducerRule.Commit(Producer, State, QueueIndex)
  if QueueIndex ~= State.cursor then
    return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167\230\143\144\228\186\164\233\161\185\228\184\142\229\189\147\229\137\141\230\184\184\230\160\135\228\184\141\228\184\128\232\135\180")
  end
  State.repeated = (State.repeated or 0) + 1
  State.completedCycles = State.completedCycles or 0
  if State.repeated == (Producer.queue[QueueIndex].repeatCount or 1) then
    State.repeated = 0
    State.cursor = State.cursor % #Producer.queue + 1
    if 1 == State.cursor then
      State.completedCycles = State.completedCycles + 1
    end
  end
end

function Match3FiniteSequenceProducerRule.Check(Producer, State)
  local CompletedCycles = State.completedCycles == nil and 0 or State.completedCycles
  local Repeated = nil == State.repeated and 0 or State.repeated
  if not (type(State.cursor) == "number" and 0 == State.cursor % 1 and State.cursor >= 1) or not (State.cursor <= #Producer.queue) then
    return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167\230\184\184\230\160\135\230\151\160\230\149\136")
  end
  if not (type(CompletedCycles) == "number" and 0 == CompletedCycles % 1 and CompletedCycles >= 0) or not (CompletedCycles <= Producer.cycleTimes) then
    return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167\229\174\140\230\136\144\232\189\174\230\149\176\230\151\160\230\149\136")
  end
  if not (type(Repeated) == "number" and 0 == Repeated % 1 and Repeated >= 0) or not (Repeated < (Producer.queue[State.cursor].repeatCount or 1)) then
    return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167\229\189\147\229\137\141\233\135\141\229\164\141\230\149\176\230\151\160\230\149\136")
  end
  if not (CompletedCycles < Producer.cycleTimes) and (1 ~= State.cursor or 0 ~= Repeated) then
    return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167\232\128\151\229\176\189\229\167\191\230\128\129\230\151\160\230\149\136")
  end
  for QueueIndex in pairs(State.counts) do
    if not (type(QueueIndex) == "number" and 0 == QueueIndex % 1 and QueueIndex >= 1) or not (QueueIndex <= #Producer.queue) then
      return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167\231\180\175\232\174\161\228\184\139\230\160\135\230\151\160\230\149\136")
    end
  end
  for QueueIndex, Entry in ipairs(Producer.queue) do
    local Expected = CompletedCycles * (Entry.repeatCount or 1)
    if QueueIndex < State.cursor then
      Expected = Expected + (Entry.repeatCount or 1)
    elseif QueueIndex == State.cursor then
      Expected = Expected + Repeated
    end
    if (State.counts[QueueIndex] or 0) ~= Expected then
      return Match3Failure.Reject("\230\156\137\233\153\144\231\148\159\228\186\167\231\180\175\232\174\161\230\149\176\233\135\143\228\184\142\229\186\143\229\136\151\229\137\141\231\188\128\228\184\141\228\184\128\232\135\180")
    end
  end
end

return Match3Failure.Expose(Match3FiniteSequenceProducerRule)
