local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Playfield = {}

function Match3Playfield.IsActive(Board, Cell)
  if not Cell then
    return false
  end
  local State = Board and Board.digState
  return not State or Cell.r >= State.topRow and Cell.r < State.topRow + State.visibleRows
end

function Match3Playfield.Cells(Board)
  if not Board.digState then
    return Board.cells
  end
  local Cells = {}
  for _, Cell in ipairs(Board.cells) do
    if Match3Playfield.IsActive(Board, Cell) then
      Cells[#Cells + 1] = Cell
    end
  end
  return Cells
end

return Match3Failure.Expose(Match3Playfield)
