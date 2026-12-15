local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Random = {}

function Match3Random.New(Seed)
  local RandomStream = {
    state = 0 ~= Seed & 4294967295 and Seed & 4294967295 or 2463534242
  }
  return RandomStream
end

function Match3Random.Next(Rng)
  local Candidate = Rng.state
  Candidate = (Candidate ~ Candidate << 13) & 4294967295
  Candidate = (Candidate ~ Candidate >> 17) & 4294967295
  Candidate = (Candidate ~ Candidate << 5) & 4294967295
  Rng.state = Candidate
  return Candidate
end

function Match3Random.Index(Rng, Count)
  if not (type(Count) == "number" and Count >= 1 and Count <= 4294967296) or 0 ~= Count % 1 then
    return Match3Failure.Reject("\233\154\143\230\156\186\232\140\131\229\155\180\229\191\133\233\161\187\228\184\1861\226\128\1482^32\229\134\133\231\154\132\230\173\163\230\149\180\230\149\176")
  end
  local Limit = 4294967296 - 4294967296 % Count
  local Candidate = Match3Random.Next(Rng)
  while Limit <= Candidate do
    Candidate = Match3Random.Next(Rng)
  end
  return Candidate % Count + 1
end

function Match3Random.Shuffle(Rng, Values)
  for Index = #Values, 2, -1 do
    local OtherIndex = Match3Random.Index(Rng, Index)
    Values[Index], Values[OtherIndex] = Values[OtherIndex], Values[Index]
  end
end

return Match3Failure.Expose(Match3Random)
