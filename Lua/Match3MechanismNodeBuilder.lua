local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3MechanismNodeBuilder = {}

function Match3MechanismNodeBuilder.PositionKeys(Positions)
  local Keys = {}
  for Key in pairs(Positions or {}) do
    Keys[#Keys + 1] = Key
  end
  table.sort(Keys, function(Left, Right)
    local LeftRow, LeftColumn = Match3MechanismNodeBuilder.ParsePosition(Left)
    local RightRow, RightColumn = Match3MechanismNodeBuilder.ParsePosition(Right)
    return LeftRow == RightRow and LeftColumn < RightColumn or LeftRow < RightRow
  end)
  return Keys
end

function Match3MechanismNodeBuilder.ParsePosition(Key)
  local RowText, ColumnText = Key:match("^(%d+),(%d+)$")
  local RowIndex, ColumnIndex = tonumber(RowText), tonumber(ColumnText)
  if not RowIndex or not ColumnIndex then
    return Match3Failure.Reject("\230\156\186\229\136\182\229\157\144\230\160\135\230\151\160\230\149\136\239\188\154" .. Key)
  end
  return RowIndex, ColumnIndex
end

function Match3MechanismNodeBuilder.Append(Nodes, Config, StyleId, RowIndex, ColumnIndex, LayerIndex, AnchorPosition)
  local Style = Config.ObstacleStyles[StyleId]
  if not Style then
    return Match3Failure.Reject("\231\188\186\229\176\145\230\156\186\229\136\182\230\160\183\229\188\143\239\188\154" .. StyleId)
  end
  if LayerIndex then
    Style = require(Match3ModulePath .. "Presentation/Match3StyleResolver").ResolveLayer(Style, LayerIndex)
  end
  local NextId = 0
  for _, ExistingNode in ipairs(Nodes) do
    NextId = math.max(NextId, ExistingNode.id)
  end
  local Anchor = AnchorPosition or {
    ColumnIndex - 1,
    RowIndex - 1
  }
  local Node = {
    id = NextId + 1,
    entityId = 0,
    parent = 0,
    layer = 6,
    cell = {
      ColumnIndex - 1,
      RowIndex - 1
    },
    position = {
      Anchor[1] + Style.OffsetCells[1],
      Anchor[2] + Style.OffsetCells[2]
    },
    size = Match3Util.Copy(Style.SizeCells),
    pivot = Match3Util.Copy(Style.Pivot),
    color = Match3Util.Copy(Style.Tint),
    renderer = Style.Renderer,
    resource = Style.ResourceId,
    label = Style.Label,
    birth = 0,
    death = 100000,
    bPointerTarget = false,
    bDraggable = false,
    bCellFeedback = false,
    visualStates = {
      Normal = Config.VisualStateBindings.Entity.Normal
    },
    legacyVisual = {},
    stateAnimations = {},
    styleSource = Style.StyleId
  }
  Node.material = Match3Util.Copy(Style.Material)
  if Style.Renderer == "UMG" then
    local Widget = Style.Widget or {}
    Node.widget = {
      referenceSize = Match3Util.Copy(Widget.ReferenceSize or {128, 128}),
      animation = Widget.AnimationName or "",
      labelWidgetName = Widget.LabelWidgetName or "",
      duration = Widget.DurationSeconds or 0.2,
      maxConcurrent = Widget.MaxConcurrent or 128
    }
  end
  Nodes[#Nodes + 1] = Node
  return Node
end

return Match3Failure.Expose(Match3MechanismNodeBuilder)
