local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ProducerColorSelectionRule = {}

function Match3ProducerColorSelectionRule.Validate(Entry, Catalog)
  if Entry.useLevelColors ~= nil and type(Entry.useLevelColors) ~= "boolean" then
    return Match3Failure.Reject("\231\148\159\228\186\167useLevelColors\229\191\133\233\161\187\228\184\186\229\184\131\229\176\148")
  end
  if Entry.useLevelColors and nil ~= Entry.colorWeights then
    return Match3Failure.Reject("\231\148\159\228\186\167\229\133\179\229\141\161\233\162\156\232\137\178\229\146\140\232\135\170\229\174\154\228\185\137\233\162\156\232\137\178\230\157\131\233\135\141\228\184\141\232\131\189\229\144\140\230\151\182\233\133\141\231\189\174")
  end
  local bDynamicColor = Entry.useLevelColors == true or nil ~= Entry.colorWeights
  local ProbeSpec = Match3Util.Copy(Entry.entity)
  if bDynamicColor then
    if type(ProbeSpec) ~= "table" or nil ~= ProbeSpec.color then
      return Match3Failure.Reject("\229\138\168\230\128\129\231\148\159\228\186\167\233\133\141\230\150\185\228\184\141\232\131\189\229\144\140\230\151\182\229\155\186\229\174\154color")
    end
    if not Catalog.Get("Entities", ProbeSpec.type).matchable then
      return Match3Failure.Reject("\233\157\158\229\140\185\233\133\141\229\174\158\228\189\147\228\184\141\232\131\189\233\154\143\230\156\186\229\138\168\231\137\169\233\162\156\232\137\178")
    end
    ProbeSpec.color = 1
  end
  if nil ~= Entry.colorWeights then
    Match3EntitySpecValidator.CheckArray(Entry.colorWeights, 6, 6, "\231\148\159\228\186\167colorWeights")
    local TotalWeight = 0
    for _, Weight in ipairs(Entry.colorWeights) do
      if not (type(Weight) == "number" and 0 == Weight % 1 and Weight >= 0) or not (Weight <= 10000) then
        return Match3Failure.Reject("\231\148\159\228\186\167\233\162\156\232\137\178\230\157\131\233\135\141\229\191\133\233\161\187\228\184\1860\226\128\14810000\230\149\180\230\149\176")
      end
      TotalWeight = TotalWeight + Weight
    end
    if not (TotalWeight > 0) then
      return Match3Failure.Reject("\231\148\159\228\186\167\233\162\156\232\137\178\230\157\131\233\135\141\228\184\141\232\131\189\229\133\168\233\155\182")
    end
  end
  Match3EntitySpecValidator.Check(ProbeSpec, "content", Catalog)
  return ProbeSpec
end

function Match3ProducerColorSelectionRule.Resolve(Board, Entry, Catalog)
  local Spec = Match3Util.Copy(Entry.entity)
  local Weights = not (not Entry.colorWeights and Entry.useLevelColors) or Board.level.colorWeights or {
    1,
    1,
    1,
    1,
    1,
    1
  }
  if Weights then
    local TotalWeight = 0
    for _, Weight in ipairs(Weights) do
      TotalWeight = TotalWeight + Weight
    end
    local Pick = Match3Random.Index(Board.rng, TotalWeight)
    for ColorIndex, Weight in ipairs(Weights) do
      Pick = Pick - Weight
      if Pick <= 0 then
        Spec.color = ColorIndex
        break
      end
    end
  end
  Match3EntitySpecValidator.Check(Spec, "content", Catalog)
  return Spec
end

return Match3Failure.Expose(Match3ProducerColorSelectionRule)
