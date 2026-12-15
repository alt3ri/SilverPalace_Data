local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3PresentationRegistry = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3PresentationRegistry")
local Match3StyleResolver = {}
local Match3Footprint = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Footprint")
local Match3Catalog = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Catalog/Match3Catalog")

function Match3StyleResolver.GetAppearanceKey(Entity)
  local Presenter = Match3PresentationRegistry.Entities[Entity.type]
  if not Presenter then
    return Match3Failure.Reject("\231\188\186\229\176\145\229\174\158\228\189\147\232\161\168\231\142\176\230\179\168\229\134\140\239\188\154" .. Entity.type)
  end
  return Presenter.GetAppearanceKey and Presenter.GetAppearanceKey(Entity) or ""
end

function Match3StyleResolver.ResolveLayer(Style, LayerIndex)
  local Layer = Style.Layers[LayerIndex]
  if not Layer then
    return Match3Failure.Reject("\233\154\156\231\162\141\230\160\183\229\188\143\231\188\186\229\176\145\229\177\130\230\149\176\239\188\154" .. Style.StyleId .. "/" .. LayerIndex)
  end
  local Result = Match3Util.Copy(Style)
  for _, Key in ipairs({
    "ResourceId",
    "Tint",
    "SizeCells",
    "OffsetCells",
    "Label",
    "VisualStates",
    "StateAnimations"
  }) do
    if nil ~= Layer[Key] then
      if "VisualStates" == Key or "StateAnimations" == Key then
        Result[Key] = Result[Key] or {}
        for StateName, Value in pairs(Layer[Key]) do
          Result[Key][StateName] = Value
        end
      else
        Result[Key] = Match3Util.Copy(Layer[Key])
      end
    end
  end
  Result.Tint[4] = Result.Tint[4] * Layer.Opacity
  return Result
end

function Match3StyleResolver.BuildPreparationStyles(Config)
  local Styles = {}
  for _, Kind in ipairs({
    "GemStyles",
    "ObstacleStyles"
  }) do
    for StyleId, Style in pairs(Config[Kind]) do
      Styles[StyleId] = Match3Util.Copy(Style)
      for LayerIndex in ipairs(Style.Layers or {}) do
        Styles[StyleId .. ".Layer" .. LayerIndex] = Match3StyleResolver.ResolveLayer(Style, LayerIndex)
      end
    end
  end
  for StyleId, Style in pairs(Config.GemStyles) do
    for SpecialId, Special in pairs(Config.SpecialStyles) do
      local Composite = Match3Util.Copy(Style)
      Composite.StateAnimations = Composite.StateAnimations or {}
      for StateName, AnimationName in pairs(Special.StateAnimations or {}) do
        Composite.StateAnimations[StateName] = AnimationName
      end
      local ColorOverride = Special.ColorOverrides[tostring(Style.ColorId)]
      if ColorOverride then
        Composite.ResourceId = ColorOverride.ResourceId or Composite.ResourceId
        for StateName, AnimationName in pairs(ColorOverride.StateAnimations or {}) do
          Composite.StateAnimations[StateName] = AnimationName
        end
      end
      if next(Composite.StateAnimations) == nil then
        Composite.StateAnimations = nil
      end
      Styles[StyleId .. "." .. SpecialId] = Composite
    end
  end
  return Styles
end

function Match3StyleResolver.Build(State, Config, NodeId)
  local Entity = State.Entity
  local Presenter = Match3PresentationRegistry.Entities[Entity.type]
  if not Presenter then
    return Match3Failure.Reject("\231\188\186\229\176\145\229\174\158\228\189\147\232\161\168\231\142\176\230\179\168\229\134\140\239\188\154" .. Entity.type)
  end
  local Style = Presenter.GetStyle(Config, Entity)
  if not Style then
    return Match3Failure.Reject("\229\174\158\228\189\147\231\188\186\229\164\177\230\160\183\229\188\143\239\188\154" .. Entity.type)
  end
  if Entity.hp and Style.Layers then
    Style = Match3StyleResolver.ResolveLayer(Style, Entity.hp)
  end
  local Node = {
    id = NodeId,
    entityId = Entity.id,
    parent = 0,
    layer = ({
      underlay = 1,
      ground = 2,
      content = 3,
      cover = 4,
      edge = 5,
      routeNode = 1,
      routeProducer = 5
    })[State.Slot],
    position = {
      State.Column - 1 + Style.OffsetCells[1],
      State.Row - 1 + Style.OffsetCells[2]
    },
    size = Match3Util.Copy(Style.SizeCells),
    color = Match3Util.Copy(Style.Tint),
    label = Entity.ready and Style.ReadyLabel or Style.Label,
    resource = Style.ResourceId,
    renderer = Style.Renderer,
    pivot = Match3Util.Copy(Style.Pivot),
    birth = 0,
    death = 100000,
    cell = "edge" == State.Slot and {
      math.max(0, math.floor(State.Column) - 1),
      math.max(0, math.floor(State.Row) - 1)
    } or {
      State.Column - 1,
      State.Row - 1
    },
    visualStates = Match3Util.Copy(Config.VisualStateBindings.Entity),
    stateAnimations = Match3Util.Copy(Style.StateAnimations or {}),
    styleSource = Style.StyleId
  }
  if Match3Catalog.Get("Entities", Entity.type).footprints and not Presenter.bDrawFootprintAsParts then
    local Shape = Match3Footprint.Shape(Entity, Match3Catalog)
    Node.size = {
      Shape.cols * Style.SizeCells[1],
      Shape.rows * Style.SizeCells[2]
    }
  end
  for StateName, StateId in pairs(Style.VisualStates or {}) do
    Node.visualStates[StateName] = StateId
  end
  Node.legacyVisual = {}
  if not Style.VisualStates or not Style.VisualStates.Selected then
    Node.legacyVisual.SelectedScale = Style.SelectedScale or Config.Input.SelectedScale
  end
  if not Style.VisualStates or not Style.VisualStates.Hinted then
    Node.legacyVisual.HintScale = Style.HintScale
  end
  if not Style.VisualStates or not Style.VisualStates.Locked then
    Node.legacyVisual.LockedOpacity = Style.LockedOpacity
  end
  if Style.Material then
    Node.material = Match3Util.Copy(Style.Material)
  end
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
  if Entity.special then
    local SpecialPresenter = Match3PresentationRegistry.Specials[Entity.special]
    if not SpecialPresenter then
      return Match3Failure.Reject("\231\188\186\229\176\145\231\137\185\230\149\136\232\161\168\231\142\176\230\179\168\229\134\140\239\188\154" .. Entity.special)
    end
    local SpecialStyle = SpecialPresenter.GetStyle(Config)
    if not SpecialStyle then
      return Match3Failure.Reject("\231\188\186\229\176\145\231\137\185\230\174\138\230\160\183\229\188\143\239\188\154" .. Entity.special)
    end
    Node.label = SpecialStyle.Label
    for StateName, StateId in pairs(SpecialStyle.VisualStates or {}) do
      Node.visualStates[StateName] = StateId
      if "Selected" == StateName then
        Node.legacyVisual.SelectedScale = nil
      end
      if "Hinted" == StateName then
        Node.legacyVisual.HintScale = nil
      end
      if "Locked" == StateName then
        Node.legacyVisual.LockedOpacity = nil
      end
    end
    for StateName, AnimationName in pairs(SpecialStyle.StateAnimations or {}) do
      Node.stateAnimations[StateName] = AnimationName
    end
    for Index = 1, 4 do
      Node.color[Index] = Node.color[Index] * SpecialStyle.TintMultiplier[Index]
    end
    Node.size = {
      Node.size[1] * SpecialStyle.Scale,
      Node.size[2] * SpecialStyle.Scale
    }
    local Override = SpecialStyle.ColorOverrides[tostring(Entity.color or 1)]
    if Override then
      for StateName, StateId in pairs(Override.VisualStates or {}) do
        Node.visualStates[StateName] = StateId
        if "Selected" == StateName then
          Node.legacyVisual.SelectedScale = nil
        end
        if "Hinted" == StateName then
          Node.legacyVisual.HintScale = nil
        end
        if "Locked" == StateName then
          Node.legacyVisual.LockedOpacity = nil
        end
      end
      for StateName, AnimationName in pairs(Override.StateAnimations or {}) do
        Node.stateAnimations[StateName] = AnimationName
      end
      Node.resource = Override.ResourceId or Node.resource
      Node.color = Match3Util.Copy(Override.Tint or Node.color)
      Node.label = Override.Label or Node.label
    end
  end
  return Node
end

return Match3Failure.Expose(Match3StyleResolver)
