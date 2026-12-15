local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Footprint = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Footprint")
local Match3FootprintOwnerTraitRule = {}

function Match3FootprintOwnerTraitRule.Validate(Entity, Catalog)
  if Entity.state ~= nil and (type(Entity.state) ~= "number" or 0 ~= Entity.state % 1) then
    return Match3Failure.Reject("\229\164\154\230\160\188\229\189\162\230\128\129state\229\191\133\233\161\187\230\152\175\230\149\180\230\149\176")
  end
  if nil ~= Entity.hp or nil ~= Entity.color or nil ~= Entity.special or nil ~= Entity.throwCount then
    return Match3Failure.Reject("\230\149\145\230\143\180\229\164\180\233\131\168\228\184\141\230\142\165\229\143\151\232\128\144\228\185\133/\233\162\156\232\137\178/\231\137\185\230\174\138/\230\138\149\230\148\190\229\173\151\230\174\181")
  end
  Match3Footprint.Shape(Entity, Catalog)
end

return Match3Failure.Expose(Match3FootprintOwnerTraitRule)
