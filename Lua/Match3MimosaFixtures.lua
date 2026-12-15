local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3MimosaFixtures = {}

function Match3MimosaFixtures.Direct(Catalog, State, Row, Column)
  local Level = {
    schemaVersion = 2,
    rows = 7,
    cols = 7,
    moves = 20,
    seed = 466,
    refill = false,
    allowDeadlock = true,
    goals = {
      {kind = "Score", count = 999999}
    },
    cells = {}
  }
  for RowIndex = 1, 7 do
    for ColumnIndex = 1, 7 do
      Level.cells[(RowIndex - 1) * 7 + ColumnIndex] = {
        content = {
          type = "Animal",
          color = (RowIndex + ColumnIndex * 2) % 6 + 1
        }
      }
    end
  end
  Row, Column = Row or 4, Column or 1
  Level.cells[(Row - 1) * 7 + Column].content = {
    type = "Mimosa",
    state = State or 10,
    growthPolicy = "ValidSwapEndV1"
  }
  local Board = Match3BoardModel.New(Level)
  return Board, Match3Context.New(Board, Catalog), Match3DamageResolver.NewRuntime()
end

function Match3MimosaFixtures.Grow(Board, Catalog, Context, Runtime, Row, Column)
  local Cell = Match3BoardModel.Get(Board, Row or 4, Column or 1)
  local Requests = Catalog.Get("Entities", Cell.content.type).Turn(Context, Context:Get(Cell.r, Cell.c).content, Context:Get(Cell.r, Cell.c))
  Match3DamageResolver.Apply(Board, Catalog, Context, Requests, Runtime)
end

function Match3MimosaFixtures.Count(Board, OwnerId)
  local Count = 0
  for _, Cell in ipairs(Board.cells) do
    if Cell.cover and Cell.cover.type == "MimosaVine" and (not OwnerId or Cell.cover.ownerId == OwnerId) then
      Count = Count + 1
    end
  end
  return Count
end

return Match3Failure.Expose(Match3MimosaFixtures)
