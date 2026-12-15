local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3FootprintAbilityResolver = {}

function Match3FootprintAbilityResolver.Apply(Board, Catalog, RuleContext, Request)
  require(Match3ModulePath .. "Core/Match3EntitySpecValidator").CheckArray(Request.sources, 1, 67, "footprintAbility.sources")
  if Request.sources[1].id ~= Request.id then
    return Match3Failure.Reject("\229\164\154\230\160\188\230\138\128\232\131\189\228\184\187\230\157\165\230\186\144\232\186\171\228\187\189\228\184\141\231\172\166")
  end
  local Heads, Seen, Empty = {}, {}, {}
  local TypeId
  for _, Source in ipairs(Request.sources) do
    if not (type(Source.id) == "number" and 0 == Source.id % 1 and Source.id > 0) or not not Seen[Source.id] then
      return Match3Failure.Reject("\229\164\154\230\160\188\230\138\128\232\131\189\230\157\165\230\186\144\233\135\141\229\164\141/\233\157\158\230\179\149")
    end
    Seen[Source.id] = true
    local Cell = Match3BoardModel.Get(Board, Source.r, Source.c)
    local Head = Cell and Cell.content
    if not Head or Head.id ~= Source.id then
      return Empty
    end
    if not Match3Footprint.IsFullyActive(Board, Source.r, Source.c, "content", Catalog) then
      return Empty
    end
    local Definition = Catalog.Get("Entities", Head.type)
    if not Definition.segmentedFootprintDamage then
      return Match3Failure.Reject("\229\164\154\230\160\188\230\138\128\232\131\189\230\157\165\230\186\144\230\156\170\229\163\176\230\152\142\231\139\172\231\171\139\233\131\168\228\187\182")
    end
    TypeId = TypeId or Head.type
    if TypeId ~= Head.type then
      return Match3Failure.Reject("\229\164\154\230\160\188\232\129\148\229\144\136\230\138\128\232\131\189\230\157\165\230\186\144\231\177\187\229\158\139\228\184\141\228\184\128\232\135\180")
    end
    local Parts = Match3Footprint.Parts(Board, Source.r, Source.c, "content", Catalog)
    require(Match3ModulePath .. "Core/Match3EntitySpecValidator").CheckArray(Source.parts, #Parts, #Parts, "footprintAbility.parts")
    for Index, Part in ipairs(Parts) do
      local Expected = Source.parts[Index]
      if Expected.id ~= Part.entity.id or Expected.r ~= Part.r or Expected.c ~= Part.c or not Part.entity.partCleared then
        return Empty
      end
    end
    Heads[#Heads + 1] = {
      entity = Match3Util.Copy(Head),
      cell = {
        r = Cell.r,
        c = Cell.c
      },
      parts = Parts
    }
  end
  local Ability = Catalog.Get("Abilities", Request.ability)
  for _, Head in ipairs(Heads) do
    for _, Part in ipairs(Head.parts) do
      Match3BoardModel.Get(Board, Part.r, Part.c).content = nil
    end
    for _, Kind in ipairs({"reacted", "removed"}) do
      Match3GoalTracker.Emit(Board, Catalog, {
        kind = Kind,
        id = Head.entity.id,
        type = Head.entity.type,
        ability = Request.ability,
        r = Head.cell.r,
        c = Head.cell.c,
        source = "footprintAbility"
      })
    end
  end
  return RuleContext:WithPresentationBinding("entity", TypeId, function()
    return Ability.Build(RuleContext, Heads[1].entity, Heads[1].cell, Request.parameters)
  end)
end

return Match3Failure.Expose(Match3FootprintAbilityResolver)
