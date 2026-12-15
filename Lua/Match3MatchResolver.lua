local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BoardModel = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3BoardModel")
local Match3MatchResolver = {}

function Match3MatchResolver.Find(Board, Catalog)
  local Runs = {}
  for Axis = 1, 2 do
    local Outer = 1 == Axis and Board.rows or Board.cols
    local Inner = 1 == Axis and Board.cols or Board.rows
    for OuterIndex = 1, Outer do
      local Run, Last = {}
      
      local function Flush()
        if #Run >= 3 then
          Runs[#Runs + 1] = {cells = Run, axis = Axis}
        end
        Run = {}
        Last = nil
      end
      
      for InnerIndex = 1, Inner + 1 do
        local RowIndex, ColumnIndex = 1 == Axis and OuterIndex or InnerIndex, 1 == Axis and InnerIndex or OuterIndex
        local Cell = Match3BoardModel.Get(Board, RowIndex, ColumnIndex)
        local Color = Cell and Match3BoardModel.Query(Board, Cell, "matchable", Catalog) and Cell.content.color or nil
        if Color ~= Last or not Color then
          Flush()
        end
        if Color then
          Run[#Run + 1] = (RowIndex - 1) * Board.cols + ColumnIndex
          Last = Color
        end
      end
    end
  end
  local Groups = {}
  for _, Run in ipairs(Runs) do
    local Group = {
      set = {},
      runs = {Run}
    }
    for _, Index in ipairs(Run.cells) do
      Group.set[Index] = true
    end
    for OtherIndex = #Groups, 1, -1 do
      local Other = Groups[OtherIndex]
      local Intersects = false
      for _, Index in ipairs(Run.cells) do
        if Other.set[Index] then
          Intersects = true
        end
      end
      if Intersects then
        for Index in pairs(Other.set) do
          Group.set[Index] = true
        end
        for _, Line in ipairs(Other.runs) do
          Group.runs[#Group.runs + 1] = Line
        end
        table.remove(Groups, OtherIndex)
      end
    end
    Groups[#Groups + 1] = Group
  end
  for _, Goal in ipairs(Groups) do
    Goal.cells = {}
    local Axes = {}
    for Index in pairs(Goal.set) do
      Goal.cells[#Goal.cells + 1] = Index
    end
    table.sort(Goal.cells)
    for _, Run in ipairs(Goal.runs) do
      Axes[Run.axis] = true
      if #Run.cells >= 5 then
        Goal.special = "Bird"
      elseif #Run.cells >= 4 and not Goal.special then
        Goal.special = 1 == Run.axis and "LineH" or "LineV"
      end
    end
    if Goal.special ~= "Bird" and Axes[1] and Axes[2] then
      Goal.special = "Bomb"
    end
    Goal.set = nil
  end
  table.sort(Groups, function(SourceCell, Board)
    return SourceCell.cells[1] < Board.cells[1]
  end)
  return Groups
end

return Match3Failure.Expose(Match3MatchResolver)
