local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Random = require(Match3ModulePath .. "Core/Match3Random")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3AreaVolleyResolver = {}

function Match3AreaVolleyResolver.Apply(Board, Catalog, RuleContext, Request)
  local Parameters = {
    count = Request.count,
    rows = Request.rows,
    cols = Request.cols,
    targetPolicy = Request.targetPolicy
  }
  Catalog.Get("Abilities", "AreaVolley").Validate(Parameters)
  if type(Request.id) ~= "number" or 0 ~= Request.id % 1 or not (Request.id > 0) then
    return Match3Failure.Reject("AreaVolley\230\157\165\230\186\144\232\186\171\228\187\189\233\157\158\230\179\149")
  end
  local Candidates = {}
  for RowIndex = 1, Board.rows - Request.rows + 1 do
    for ColumnIndex = 1, Board.cols - Request.cols + 1 do
      local Cells, bTarget, bInsideWindow = {}, false, true
      for RowOffset = 0, Request.rows - 1 do
        for ColumnOffset = 0, Request.cols - 1 do
          local Cell = RuleContext:Get(RowIndex + RowOffset, ColumnIndex + ColumnOffset)
          bInsideWindow = bInsideWindow and nil ~= Cell
          if Cell and not Cell.hole then
            Cells[#Cells + 1] = {
              r = Cell.r,
              c = Cell.c
            }
            for _, Slot in ipairs({
              "cover",
              "content",
              "ground"
            }) do
              if Cell[Slot] and not RuleContext:QuerySlot(Cell.r, Cell.c, Slot, "attackTransparent") then
                if not bTarget then
                  bTarget = RuleContext:QuerySlot(Cell.r, Cell.c, Slot, "attackTarget")
                end
                break
              end
            end
          end
        end
      end
      if bTarget and bInsideWindow then
        Candidates[#Candidates + 1] = Cells
      end
    end
  end
  local Requests = {}
  for SelectionIndex = 1, math.min(Request.count, #Candidates) do
    local CandidateIndex = Match3Random.Index(Board.rng, #Candidates)
    local Cells = table.remove(Candidates, CandidateIndex)
    Match3Util.Append(Requests, RuleContext:WithPresentationBinding("entity", Request.bindingId, function()
      return RuleContext:Attack(Cells, "entity", {
        EntityId = Request.id,
        Origin = {
          r = Request.r,
          c = Request.c
        }
      })
    end))
  end
  return Requests
end

return Match3Failure.Expose(Match3AreaVolleyResolver)
