local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local Details = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMResultDetails")
local MacroStyle = require("Module/CommonSubModule/SubModule_QAGM/QAGMMacroStyle").Default
local View = {}
local TIP_SCALE = 0.4

local function IsMobile()
  local cppUtil = _SP and _SP.CPPUtil
  if nil ~= cppUtil and type(cppUtil.IsMobilePlatform) == "function" then
    local ok, mobile = pcall(cppUtil.IsMobilePlatform)
    if ok and true == mobile then
      return true
    end
  end
  return false
end

local MOBILE = IsMobile()

local function TipFontSize(owner, geometry)
  if not MOBILE then
    return 17
  end
  local bridge = owner.WindowBridge
  local window = bridge and bridge.Window
  local compactScale = window and type(window.GetPresentationScale) == "function" and window.Scale * window.CompactScaleFactor * window.PresentationScaleFactor or 0.585
  return MacroStyle.NameFontSize * compactScale / TIP_SCALE
end

local function Distance(a, b)
  return math.sqrt((a.X - b.X) ^ 2 + (a.Y - b.Y) ^ 2)
end

local function Geometry(root)
  local geometry = root:GetCachedGeometry()
  local size = UE.USlateBlueprintLibrary.GetLocalSize(geometry)
  if size.X <= 0 or size.Y <= 0 then
    return nil
  end
  local origin = UE.USlateBlueprintLibrary.LocalToAbsolute(geometry, UE.FVector2D(0, 0))
  local right = UE.USlateBlueprintLibrary.LocalToAbsolute(geometry, UE.FVector2D(size.X, 0))
  local bottom = UE.USlateBlueprintLibrary.LocalToAbsolute(geometry, UE.FVector2D(0, size.Y))
  local sx, sy = Distance(origin, right) / size.X, Distance(origin, bottom) / size.Y
  if sx <= 0 or sy <= 0 then
    return nil
  end
  return {
    Width = size.X * sx,
    Height = size.Y * sy,
    ScaleX = sx,
    ScaleY = sy
  }
end

local function Changed(previous, current)
  if nil == previous then
    return true
  end
  return math.abs(previous.Width - current.Width) > 0.25 or math.abs(previous.Height - current.Height) > 0.25 or math.abs(previous.ScaleX - current.ScaleX) > 1.0E-4 or math.abs(previous.ScaleY - current.ScaleY) > 1.0E-4
end

local function EstimateHeight(value, width)
  local perLine, lines = math.max(1, math.floor(width / 23)), 0
  for line in (value .. "\n"):gmatch("(.-)\n") do
    local characters = 0
    for index = 1, #line do
      local byte = line:byte(index)
      if byte < 128 or byte >= 192 then
        characters = characters + 1
      end
    end
    lines = lines + math.max(1, math.ceil(characters / perLine))
  end
  return math.max(64, lines * 24 + 24)
end

local function Configure(text, border, state, geometry, width, paddingX, paddingY)
  local sx, sy = geometry.ScaleX, geometry.ScaleY
  border:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  text:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  border:SetRenderTransformPivot(UE.FVector2D(0.5, 0))
  border:SetRenderScale(UE.FVector2D(TIP_SCALE, TIP_SCALE))
  Visuals.SetTextFont(text, math.max(1, math.floor(state.FontSize / sy + 0.5)))
  text:SetColorAndOpacity(Visuals.SlateColor({
    0.94,
    0.97,
    1,
    1
  }))
  text:SetJustification(UE.ETextJustify.Center)
  text:SetAutoWrapText(true)
  text.WrapTextAt = math.max(1, width - paddingX * 2 - 24) / sx
  text.WrappingPolicy = UE.ETextWrappingPolicy.AllowPerCharacterWrapping
  text.Margin = Visuals.Margin(0, 0, 0, 0)
  text.LineHeightPercentage = 1.0
  text:SetMinDesiredWidth(0)
  text:SetTextOverflowPolicy(UE.ETextOverflowPolicy.Clip)
  text:SetClipping(UE.EWidgetClipping.Inherit)
  text.Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  text.Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Top)
  border:SetPadding(Visuals.Margin(paddingX / sx, paddingY / sy, paddingX / sx, paddingY / sy))
  border:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  border:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  border:SetBrush(Visuals.Rounded({
    0.2,
    0.2,
    0.2,
    0.2
  }, 12 / sy, {
    0,
    0,
    0,
    0
  }, 0))
  border:SetBrushColor(UE.FLinearColor(1, 1, 1, 1))
  border:SetClipping(UE.EWidgetClipping.ClipToBounds)
  local anchors = UE.FAnchors()
  anchors.Minimum, anchors.Maximum = UE.FVector2D(0.5, 0), UE.FVector2D(0.5, 0)
  border.Slot:SetAnchors(anchors)
  border.Slot:SetAlignment(UE.FVector2D(0.5, 0))
  border.Slot:SetAutoSize(false)
  border.Slot:SetZOrder(100)
end

function View.Update(owner)
  local state, widgets = owner.ResultViewState, owner.WidgetBP
  if nil == state or nil == widgets then
    return false
  end
  local root, border = widgets.CanvasPanel_Root, widgets.Border_ResultSurface
  local text = widgets.Text_Result or widgets.Text_ExecutionResult
  if nil == root or nil == border or nil == border.Slot or nil == text or nil == text.Slot then
    return false
  end
  border:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  text:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  local geometry = Geometry(root)
  if nil == geometry then
    state.NeedsMeasure = true
    return false
  end
  local fontSize = TipFontSize(owner, geometry)
  local changed = state.Dirty or Changed(state.Geometry, geometry) or state.FontSize ~= fontSize
  if not changed and not state.NeedsMeasure then
    return false
  end
  local width = math.max(1, geometry.Width * 0.5 / TIP_SCALE)
  local paddingX, paddingY = math.min(18, width * 0.12), 12
  if changed then
    state.FontSize = fontSize
    Configure(text, border, state, geometry, width, paddingX, paddingY)
    state.EstimatedHeight = EstimateHeight(state.Text, width - paddingX * 2 - 24)
  end
  local visible = text:GetVisibility() ~= UE.ESlateVisibility.Collapsed and border:GetVisibility() ~= UE.ESlateVisibility.Collapsed
  local height = state.EstimatedHeight
  if visible then
    text:ForceLayoutPrepass()
    local desired = text:GetDesiredSize()
    if desired.Y > 0 then
      height = math.max(64, math.ceil(desired.Y * geometry.ScaleY + paddingY * 2))
    else
      visible = false
    end
  end
  local top = math.min(64, math.max(16, geometry.Height * 0.1))
  local available = math.max(1, geometry.Height - top - 16)
  local scrollable = height > math.min(112, available)
  local controlsChanged = changed or state.Scrollable ~= scrollable
  state.Scrollable = scrollable
  if scrollable then
    height = math.min(height + 32, 480, math.max(80, geometry.Height * 0.6))
  end
  height = math.max(1, math.min(height, available))
  if controlsChanged then
    Details.Configure(owner, geometry, scrollable)
  end
  local sx, sy = geometry.ScaleX, geometry.ScaleY
  local key = string.format("%.4f:%.4f:%.4f", width / sx, height / sy, top / sy)
  if key ~= state.LayoutKey then
    border.Slot:SetOffsets(Visuals.Margin(0, top / sy, width / sx, height / sy))
    state.LayoutKey = key
  end
  state.Geometry, state.Dirty, state.NeedsMeasure = geometry, false, not visible
  return true
end

function View.Apply(owner, presentation)
  owner.ResultViewState = {
    Text = presentation.Text or "",
    Tone = presentation.Tone or "info",
    DetailsOpened = presentation.DetailsOpened,
    Dirty = true
  }
  return View.Update(owner)
end

function View.CanExpire(owner)
  local state = owner.ResultViewState
  return nil == state or not state.NeedsMeasure
end

return View
