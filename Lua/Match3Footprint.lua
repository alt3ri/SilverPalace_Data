local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Footprint = {}
local Slots = {
  "content",
  "cover",
  "ground",
  "underlay"
}

function Match3Footprint.CanFullyReveal(Layout, RowIndex, Shape)
  local Definition = (Layout.level or Layout).digMode
  if not Definition then
    return true
  end
  for _, Stage in ipairs(Definition.stages) do
    if RowIndex >= Stage.topRow and RowIndex + Shape.rows <= Stage.topRow + Definition.visibleRows then
      return true
    end
  end
  return false
end

function Match3Footprint.IsFullyActive(Board, RowIndex, ColumnIndex, Slot, Catalog)
  if not Board.digState then
    return true
  end
  local Cell = (Board.cells or {})[(RowIndex - 1) * Board.cols + ColumnIndex]
  local Entity = Cell and Cell[Slot]
  if not Entity then
    return false
  end
  local Definition = Catalog.Get("Entities", Entity.type)
  local State = Board.digState
  if not Definition.footprints and not Definition.isFootprintBody then
    return RowIndex >= State.topRow and RowIndex < State.topRow + State.visibleRows
  end
  local _, Parts = Match3Footprint.Owner(Board, RowIndex, ColumnIndex, Slot, Catalog)
  for _, Part in ipairs(Parts) do
    if Part.r < State.topRow or Part.r >= State.topRow + State.visibleRows then
      return false
    end
  end
  return true
end

function Match3Footprint.FindRetirementBlocker(Board, Catalog, NextTopRow)
  for CellIndex, Cell in ipairs(Board.cells) do
    local RowIndex = math.floor((CellIndex - 1) / Board.cols) + 1
    if NextTopRow <= RowIndex then
      break
    end
    for _, Slot in ipairs(Slots) do
      local Entity = Cell[Slot]
      if Entity and Catalog.Get("Entities", Entity.type).footprints then
        local Blocker = {
          r = RowIndex,
          c = (CellIndex - 1) % Board.cols + 1,
          slot = Slot,
          id = Entity.id,
          type = Entity.type
        }
        return Blocker
      end
    end
  end
end

function Match3Footprint.Shape(Entity, Catalog)
  local Definition = Catalog.Get("Entities", Entity.type)
  local Shape = Definition.footprints and Definition.footprints[Entity.state or 0]
  if not Shape then
    return Match3Failure.Reject("\229\164\154\230\160\188\229\174\158\228\189\147\229\189\162\230\128\129\230\156\170\229\163\176\230\152\142\239\188\154" .. Entity.type .. "/" .. tostring(Entity.state or 0))
  end
  if not (type(Shape.rows) == "number" and 0 == Shape.rows % 1 and Shape.rows >= 1) or not (Shape.rows <= 30) then
    return Match3Failure.Reject("\229\164\154\230\160\188\229\174\158\228\189\147\233\171\152\229\186\166\230\151\160\230\149\136")
  end
  if not ("number" == type(Shape.cols) and 0 == Shape.cols % 1 and Shape.cols >= 1) or not (Shape.cols <= 9) then
    return Match3Failure.Reject("\229\164\154\230\160\188\229\174\158\228\189\147\229\174\189\229\186\166\230\151\160\230\149\136")
  end
  return Shape
end

function Match3Footprint.Parts(Layout, RowIndex, ColumnIndex, Slot, Catalog)
  if not (RowIndex >= 1 and RowIndex <= Layout.rows and ColumnIndex >= 1) or not (ColumnIndex <= Layout.cols) then
    return Match3Failure.Reject("\229\164\154\230\160\188\229\164\180\233\131\168\229\157\144\230\160\135\232\182\138\231\149\140")
  end
  local HeadCell = (Layout.cells or {})[(RowIndex - 1) * Layout.cols + ColumnIndex]
  local Head = HeadCell and HeadCell[Slot]
  if not Head or not not HeadCell.hole then
    return Match3Failure.Reject("\229\164\154\230\160\188\229\164\180\233\131\168\231\188\186\229\164\177\230\136\150\228\189\141\228\186\142\231\169\186\230\180\158")
  end
  local Shape = Match3Footprint.Shape(Head, Catalog)
  local Parts = {}
  for RowOffset = 0, Shape.rows - 1 do
    for ColumnOffset = 0, Shape.cols - 1 do
      local PartRow, PartColumn = RowIndex + RowOffset, ColumnIndex + ColumnOffset
      if not (PartRow <= Layout.rows) or not (PartColumn <= Layout.cols) then
        return Match3Failure.Reject("\229\164\154\230\160\188\232\140\131\229\155\180\232\182\138\231\149\140\239\188\154" .. Head.type)
      end
      local Cell = (Layout.cells or {})[(PartRow - 1) * Layout.cols + PartColumn]
      local Entity = Cell and Cell[Slot]
      if not Cell or Cell.hole or not Entity then
        return Match3Failure.Reject("\229\164\154\230\160\188\232\140\131\229\155\180\231\188\186\229\176\145\229\141\160\228\189\141\230\136\150\229\140\133\229\144\171\231\169\186\230\180\158\239\188\154" .. Head.type)
      end
      if 0 ~= RowOffset or 0 ~= ColumnOffset then
        local Definition = Catalog.Get("Entities", Entity.type)
        if not (Definition.isFootprintBody and Entity.headItemType == Head.type and Entity.headPos) or Entity.headPos.r ~= RowIndex or Entity.headPos.c ~= ColumnIndex then
          return Match3Failure.Reject("\229\164\154\230\160\188Body\229\189\146\229\177\158\228\184\141\231\172\166\239\188\154" .. PartRow .. "," .. PartColumn)
        end
      end
      Parts[#Parts + 1] = {
        r = PartRow,
        c = PartColumn,
        slot = Slot,
        entity = Entity
      }
      if Entity.partCleared ~= nil and (not Catalog.Get("Entities", Head.type).segmentedFootprintDamage or Entity.partCleared ~= true) then
        return Match3Failure.Reject("\233\157\158\231\139\172\231\171\139\233\131\168\228\187\182\230\136\150\233\157\158\230\179\149partCleared\231\138\182\230\128\129")
      end
    end
  end
  return Parts, Shape
end

function Match3Footprint.Owner(Layout, RowIndex, ColumnIndex, Slot, Catalog)
  local Cell = (Layout.cells or {})[(RowIndex - 1) * Layout.cols + ColumnIndex]
  local Entity = Cell and Cell[Slot]
  if not Entity or not not Cell.hole then
    return Match3Failure.Reject("\229\164\154\230\160\188\229\145\189\228\184\173\229\175\185\232\177\161\228\184\162\229\164\177")
  end
  local HeadRow, HeadColumn = RowIndex, ColumnIndex
  if Catalog.Get("Entities", Entity.type).isFootprintBody then
    HeadRow, HeadColumn = Entity.headPos.r, Entity.headPos.c
  end
  local Parts = Match3Footprint.Parts(Layout, HeadRow, HeadColumn, Slot, Catalog)
  local bFound = false
  for _, Part in ipairs(Parts) do
    bFound = bFound or Part.r == RowIndex and Part.c == ColumnIndex and Part.entity == Entity
  end
  if not bFound then
    return Match3Failure.Reject("\229\174\158\233\153\133\229\145\189\228\184\173Body\228\184\141\229\156\168\230\137\128\229\177\158\229\164\180\233\131\168\232\140\131\229\155\180")
  end
  local Owner = {
    r = HeadRow,
    c = HeadColumn,
    slot = Slot,
    entity = Parts[1].entity
  }
  return Owner, Parts
end

function Match3Footprint.Check(Layout, Catalog)
  local Owners = {}
  for CellIndex = 1, Layout.rows * Layout.cols do
    local Cell = (Layout.cells or {})[CellIndex] or {}
    for _, Slot in ipairs(Slots) do
      local Entity = Cell[Slot]
      if Entity and Catalog.Get("Entities", Entity.type).footprints then
        local RowIndex = math.floor((CellIndex - 1) / Layout.cols) + 1
        local ColumnIndex = (CellIndex - 1) % Layout.cols + 1
        local Parts = Match3Footprint.Parts(Layout, RowIndex, ColumnIndex, Slot, Catalog)
        for _, Part in ipairs(Parts) do
          local Key = Slot .. ":" .. Part.r .. "," .. Part.c
          if Owners[Key] then
            return Match3Failure.Reject("\229\164\154\230\160\188\229\189\146\229\177\158\233\135\141\229\143\160\239\188\154" .. Key)
          end
          Owners[Key] = true
        end
      end
    end
  end
  for CellIndex = 1, Layout.rows * Layout.cols do
    local Cell = (Layout.cells or {})[CellIndex] or {}
    for _, Slot in ipairs(Slots) do
      local Entity = Cell[Slot]
      if Entity and Catalog.Get("Entities", Entity.type).isFootprintBody then
        local RowIndex = math.floor((CellIndex - 1) / Layout.cols) + 1
        local ColumnIndex = (CellIndex - 1) % Layout.cols + 1
        if not Owners[Slot .. ":" .. RowIndex .. "," .. ColumnIndex] then
          return Match3Failure.Reject("\229\173\164\229\132\191\230\136\150\229\164\154\228\189\153Body")
        end
      end
    end
  end
  return true
end

return Match3Failure.Expose(Match3Footprint)
