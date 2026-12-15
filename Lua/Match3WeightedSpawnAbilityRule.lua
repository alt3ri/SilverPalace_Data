local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3WeightedSpawnAbilityRule = {}

function Match3WeightedSpawnAbilityRule.ValidateBuilders(Builders, Catalog, Depth)
  Match3EntitySpecValidator.CheckArray(Builders, 1, 32, "SpecialBox.itemBuilders")
  local TotalWeight = 0
  for _, Builder in ipairs(Builders) do
    if type(Builder) ~= "table" then
      return Match3Failure.Reject("\229\128\153\233\128\137\229\191\133\233\161\187\230\152\175\232\161\168")
    end
    for Key in pairs(Builder) do
      if "entity" ~= Key and "weight" ~= Key and "useLevelColors" ~= Key and "colorWeights" ~= Key and "specialWeights" ~= Key then
        return Match3Failure.Reject("\230\156\170\231\159\165\229\128\153\233\128\137\229\173\151\230\174\181\239\188\154" .. tostring(Key))
      end
    end
    if not (type(Builder.weight) == "number" and 0 == Builder.weight % 1 and Builder.weight >= 0) or not (Builder.weight <= 10000) then
      return Match3Failure.Reject("\229\128\153\233\128\137weight\229\191\133\233\161\187\228\184\1860\226\128\14810000\230\149\180\230\149\176")
    end
    TotalWeight = TotalWeight + Builder.weight
    Match3EntitySpecValidator.Check(Builder.entity, "content", Catalog, (Depth or 0) + 1)
    if Builder.useLevelColors ~= nil and type(Builder.useLevelColors) ~= "boolean" then
      return Match3Failure.Reject("useLevelColors\229\191\133\233\161\187\228\184\186\229\184\131\229\176\148")
    end
    if Builder.useLevelColors and Builder.colorWeights then
      return Match3Failure.Reject("\228\184\141\232\131\189\229\144\140\230\151\182\233\133\141\231\189\174\229\133\179\229\141\161\233\162\156\232\137\178\228\184\142\232\135\170\229\174\154\228\185\137\233\162\156\232\137\178\230\157\131\233\135\141")
    end
    local Definition = Catalog.Get("Entities", Builder.entity.type)
    if (Builder.useLevelColors or Builder.colorWeights) and not Definition.matchable then
      return Match3Failure.Reject("\229\143\170\230\156\137\229\143\175\229\140\185\233\133\141\229\174\158\228\189\147\232\131\189\233\154\143\230\156\186\233\162\156\232\137\178")
    end
    if Builder.colorWeights then
      Match3EntitySpecValidator.CheckArray(Builder.colorWeights, 6, 6, "\229\128\153\233\128\137colorWeights")
      local ColorTotal = 0
      for _, Weight in ipairs(Builder.colorWeights) do
        if not (type(Weight) == "number" and 0 == Weight % 1 and Weight >= 0) or not (Weight <= 10000) then
          return Match3Failure.Reject("\233\162\156\232\137\178\230\157\131\233\135\141\229\191\133\233\161\187\228\184\1860\226\128\14810000\230\149\180\230\149\176")
        end
        ColorTotal = ColorTotal + Weight
      end
      if not (ColorTotal > 0) then
        return Match3Failure.Reject("\233\162\156\232\137\178\230\157\131\233\135\141\228\184\141\232\131\189\229\133\168\233\155\182")
      end
    end
    if Builder.specialWeights then
      if not Definition.specialHost then
        return Match3Failure.Reject("\229\128\153\233\128\137\229\174\158\228\189\147\228\184\141\232\131\189\230\137\191\232\189\189\229\138\168\231\137\169\231\137\185\230\149\136")
      end
      Match3EntitySpecValidator.CheckArray(Builder.specialWeights, 1, 5, "\229\128\153\233\128\137specialWeights")
      local SpecialTotal, Seen = 0, {}
      for _, Entry in ipairs(Builder.specialWeights) do
        if type(Entry) ~= "table" then
          return Match3Failure.Reject("\231\137\185\230\174\138\230\157\131\233\135\141\233\161\185\229\191\133\233\161\187\228\184\186\232\161\168")
        end
        for Key in pairs(Entry) do
          if "special" ~= Key and "weight" ~= Key then
            return Match3Failure.Reject("\230\156\170\231\159\165\231\137\185\230\174\138\230\157\131\233\135\141\229\173\151\230\174\181")
          end
        end
        if type(Entry.special) ~= "string" or not not Seen[Entry.special] then
          return Match3Failure.Reject("\231\137\185\230\174\138ID\231\188\186\229\164\177\230\136\150\233\135\141\229\164\141")
        end
        if Entry.special ~= "" then
          Catalog.Get("Specials", Entry.special)
        end
        if not (type(Entry.weight) == "number" and 0 == Entry.weight % 1 and Entry.weight >= 0) or not (Entry.weight <= 10000) then
          return Match3Failure.Reject("\231\137\185\230\174\138\230\157\131\233\135\141\230\151\160\230\149\136")
        end
        SpecialTotal = SpecialTotal + Entry.weight
        Seen[Entry.special] = true
      end
      if not (SpecialTotal > 0) then
        return Match3Failure.Reject("\231\137\185\230\174\138\230\157\131\233\135\141\228\184\141\232\131\189\229\133\168\233\155\182")
      end
    end
  end
  if not (TotalWeight > 0) then
    return Match3Failure.Reject("\229\128\153\233\128\137\230\128\187\230\157\131\233\135\141\228\184\141\232\131\189\228\184\186\233\155\182")
  end
end

function Match3WeightedSpawnAbilityRule.Build(RuleContext, SourceEntity, Origin, Parameters)
  if not Parameters or not Parameters.builders then
    return Match3Failure.Reject("\231\188\186\229\176\145\231\148\159\228\186\167\229\128\153\233\128\137")
  end
  local Requests = {
    {
      kind = "spawnFromBuilders",
      r = Origin.r,
      c = Origin.c,
      builders = Match3Util.Copy(Parameters.builders),
      sourceEntityId = SourceEntity.id,
      source = "box"
    }
  }
  return Requests
end

return Match3Failure.Expose(Match3WeightedSpawnAbilityRule)
