local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Playfield = require(Match3ModulePath .. "Core/Match3Playfield")
local Match3EdgePlayfield = {}

local function UsableCell(Board, Endpoint)
  if Endpoint.r < 1 or Endpoint.r > Board.rows or Endpoint.c < 1 or Endpoint.c > Board.cols then
    return nil
  end
  local Cell = Board.cells[(Endpoint.r - 1) * Board.cols + Endpoint.c]
  return Cell and not Cell.hole and Cell or nil
end

function Match3EdgePlayfield.IsActive(Board, Edge)
  return Match3Playfield.IsActive(Board, UsableCell(Board, Edge.a)) or Match3Playfield.IsActive(Board, UsableCell(Board, Edge.b))
end

function Match3EdgePlayfield.FindRetirementBlocker(Board, NextTopRow)
  local Keys = {}
  for Key in pairs(Board.edgeObstacles or {}) do
    Keys[#Keys + 1] = Key
  end
  table.sort(Keys)
  for _, Key in ipairs(Keys) do
    local Edge = Board.edgeObstacles[Key]
    local CellA, CellB = UsableCell(Board, Edge.a), UsableCell(Board, Edge.b)
    if (not CellA or not (NextTopRow <= CellA.r)) and (not CellB or not (NextTopRow <= CellB.r)) then
      local Cell = CellA or CellB
      local Blocker = {
        key = Key,
        id = Edge.entity.id,
        type = Edge.entity.type,
        r = Cell.r,
        c = Cell.c
      }
      return Blocker
    end
  end
end

return Match3Failure.Expose(Match3EdgePlayfield)
