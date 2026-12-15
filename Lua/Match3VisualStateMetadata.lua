local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Catalog = require(Match3ModulePath .. "Catalog/Match3Catalog")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3Playfield = require(Match3ModulePath .. "Core/Match3Playfield")
local Match3VisualStateMetadata = {}

function Match3VisualStateMetadata.Apply(Board, Nodes, Config)
  local NodesByEntity = {}
  for _, Node in ipairs(Nodes) do
    NodesByEntity[Node.entityId] = Node
    Node.bPointerTarget = false
  end
  local NextId = 0
  for _, Node in ipairs(Nodes) do
    NextId = math.max(NextId, Node.id)
  end
  for _, Cell in ipairs(Board.cells) do
    if not Cell.hole then
      local TopNode, TopDefinition
      for _, Slot in ipairs({
        "cover",
        "content",
        "ground",
        "underlay"
      }) do
        local Entity = Cell[Slot]
        local Node = Entity and NodesByEntity[Entity.id]
        local Definition = Entity and Match3Catalog.Get("Entities", Entity.type)
        if Definition and Definition.isFootprintBody then
          local Owner = Match3Footprint.Owner(Board, Cell.r, Cell.c, Slot, Match3Catalog)
          if Match3Catalog.Get("Entities", Owner.entity.type).sharedFootprintDamage then
            Node = NodesByEntity[Owner.entity.id]
            Definition = Match3Catalog.Get("Entities", Owner.entity.type)
          end
        end
        if Node and Node.color[4] > 0 then
          TopNode, TopDefinition = Node, Definition
          break
        end
      end
      if TopNode and Match3Playfield.IsActive(Board, Cell) then
        TopNode.bPointerTarget = true
        if TopDefinition.sharedFootprintDamage then
          TopNode.pointerCells = TopNode.pointerCells or {}
          TopNode.pointerCells[#TopNode.pointerCells + 1] = {
            Cell.c - 1,
            Cell.r - 1
          }
        end
      end
      local bLocked = Match3BoardModel.Query(Board, Cell, "visuallyLocked", Match3Catalog)
      for _, Slot in ipairs({
        "underlay",
        "ground",
        "content",
        "cover"
      }) do
        local Entity = Cell[Slot]
        local Node = Entity and NodesByEntity[Entity.id]
        if Node then
          Node.bVisualLocked = "content" == Slot and bLocked or false
          Node.bDraggable = "content" == Slot and Match3BoardModel.Query(Board, Cell, "swappable", Match3Catalog) or false
        end
      end
      NextId = NextId + 1
      Nodes[#Nodes + 1] = {
        id = NextId,
        parent = 0,
        layer = 0,
        entityId = 0,
        cell = {
          Cell.c - 1,
          Cell.r - 1
        },
        position = {
          Cell.c - 1,
          Cell.r - 1
        },
        size = {0.98, 0.98},
        color = {
          0.07,
          0.1,
          0.15,
          1
        },
        resource = "",
        renderer = "Sprite",
        label = "",
        pivot = {0.5, 0.5},
        birth = 0,
        death = 100000,
        bCellFeedback = true,
        visualStates = Match3Util.Copy(Config.VisualStateBindings.Cell),
        stateAnimations = {},
        legacyVisual = {},
        styleSource = "VisualStateBindings.Cell"
      }
    end
  end
  local Registry = require(Match3ModulePath .. "Presentation/Match3PresentationRegistry")
  for _, MechanismId in ipairs(Registry.MechanismOrder) do
    Registry.Mechanisms[MechanismId].DecorateCells(Board, Nodes, Config)
  end
end

return Match3Failure.Expose(Match3VisualStateMetadata)
