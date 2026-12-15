local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3FootprintResolver = {}

function Match3FootprintResolver.Remove(Board, Catalog, RowIndex, ColumnIndex, Slot)
  local Parts = Match3Footprint.Parts(Board, RowIndex, ColumnIndex, Slot, Catalog)
  for _, Part in ipairs(Parts) do
    Match3BoardModel.Get(Board, Part.r, Part.c)[Slot] = nil
  end
end

function Match3FootprintResolver.Rescue(Board, Catalog, Request)
  local Cell = Match3BoardModel.Get(Board, Request.r, Request.c)
  local Head = Cell and Cell[Request.slot]
  if not Head or Head.id ~= Request.id then
    return false
  end
  if not Match3Footprint.IsFullyActive(Board, Request.r, Request.c, Request.slot, Catalog) then
    return false
  end
  if not Catalog.Get("Entities", Head.type).rescuable then
    return Match3Failure.Reject("\229\174\158\228\189\147\230\156\170\229\163\176\230\152\142\230\149\180\229\157\151\230\149\145\230\143\180\232\181\132\230\160\188")
  end
  local Parts = Match3Footprint.Parts(Board, Request.r, Request.c, Request.slot, Catalog)
  if type(Request.parts) ~= "table" or #Request.parts ~= #Parts then
    return Match3Failure.Reject("\230\149\145\230\143\180\232\175\183\230\177\130\232\186\171\228\187\189\233\155\134\229\144\136\230\151\160\230\149\136")
  end
  for Index, Part in ipairs(Parts) do
    local Expected = Request.parts[Index]
    if Expected.id ~= Part.entity.id or Expected.r ~= Part.r or Expected.c ~= Part.c then
      return false
    end
    if Match3BoardModel.QuerySlot(Board, Match3BoardModel.Get(Board, Part.r, Part.c), "ground", "rescueBlocker", Catalog) then
      return false
    end
  end
  for _, Part in ipairs(Parts) do
    Match3BoardModel.Get(Board, Part.r, Part.c)[Request.slot] = nil
  end
  Match3GoalTracker.Emit(Board, Catalog, {
    kind = "rescued",
    type = Head.type,
    id = Head.id,
    r = Cell.r,
    c = Cell.c,
    amount = 1
  })
  return true
end

return Match3Failure.Expose(Match3FootprintResolver)
