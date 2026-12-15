local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local Details = {}

local function SetRichTextColor(widget, color)
  if nil == widget then
    return false
  end
  local getterOk, setter = pcall(function()
    return widget.SetColorAndOpacity
  end)
  if getterOk and type(setter) == "function" then
    local ok = pcall(setter, widget, color)
    if ok then
      return true
    end
  end
  local styleGetterOk, styleSetter = pcall(function()
    return widget.DefaultTextStyleOverride, widget.SetDefaultTextStyle
  end)
  if styleGetterOk and type(styleSetter) == "function" then
    local style = widget.DefaultTextStyleOverride
    if nil ~= style then
      local ok = pcall(function()
        style.ColorAndOpacity = color
        styleSetter(widget, style)
      end)
      if ok then
        return true
      end
    end
  end
  return false
end

function Details.Unbind(owner)
  local controls = owner.ResultControls
  if controls and controls.CloseHandle then
    local handle = controls.CloseHandle
    local ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, handle)
    if ok and false ~= result then
      controls.CloseHandle = nil
    end
    return ok and false ~= result
  end
  return true
end

function Details.Open(owner, close)
  local widgets = owner.WidgetBP
  local border = widgets and widgets.Border_ResultSurface
  local text = widgets and (widgets.Text_Result or widgets.Text_ExecutionResult)
  if nil == border or nil == text then
    return
  end
  local controls = owner.ResultControls
  if nil == controls then
    local registry = owner.Registry
    local parser = registry and registry:GetParserModule()
    if nil == parser then
      return false
    end
    if nil == parser.CPPUIManager then
      parser = parser:GetSubModuleSystem("WidgetParserSystem")
    end
    local manager = parser and parser.CPPUIManager
    if nil == manager then
      return false
    end
    controls = {
      Root = manager:CreateUWidgetByType("verticalbox"),
      Scroll = manager:CreateUWidgetByType("scrollbox"),
      Close = manager:CreateUWidgetByType("button"),
      Label = manager:CreateUWidgetByType("richtext"),
      Text = text,
      Border = border
    }
    owner.ResultControls = controls
    text:RemoveFromParent()
    border:AddChild(controls.Root)
    controls.Root:AddChild(controls.Close)
    controls.Close:AddChild(controls.Label)
    controls.Root:AddChild(controls.Scroll)
    controls.Scroll:AddChild(text)
    local fill = UE.FSlateChildSize()
    fill.SizeRule, fill.Value = UE.ESlateSizeRule.Fill, 1
    controls.Scroll.Slot:SetSize(fill)
    controls.Close.Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Right)
    controls.Label:SetText("X")
    controls.Label:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    controls.Scroll:SetConsumeMouseWheel(UE.EConsumeMouseWheel.Always)
    controls.Scroll:SetClipping(UE.EWidgetClipping.ClipToBounds)
    controls.Root:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    controls.Scroll:SetVisibility(UE.ESlateVisibility.Visible)
  end
  if not Details.Unbind(owner) then
    return false
  end
  local generation, state = owner.ResultGeneration, owner.ProductionState
  controls.CloseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(controls.Close.OnClicked, owner, function()
    if owner.ResultGeneration == generation and owner.ProductionState == state and nil ~= state and not state.Closed and owner.ResultControls == controls then
      close(owner)
    end
  end)
  assert(controls.CloseHandle ~= nil, "QAGM result close delegate unavailable")
  controls.Scroll:ScrollToStart()
  return true
end

function Details.Configure(owner, geometry, persistent)
  local controls = owner.ResultControls
  if nil == controls then
    return
  end
  local sx, sy = geometry.ScaleX, geometry.ScaleY
  Visuals.SetTextFont(controls.Label, math.max(1, math.floor(14 / sy + 0.5)))
  SetRichTextColor(controls.Label, Visuals.SlateColor({
    0.94,
    0.97,
    1,
    1
  }))
  controls.Label.Slot:SetPadding(Visuals.Margin(8 / sx, 4 / sy, 8 / sx, 4 / sy))
  Visuals.Button(controls.Close, "quiet")
  controls.Close.Slot:SetPadding(Visuals.Margin(0, 0, 0, 4 / sy))
  controls.Close:SetVisibility(persistent and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  controls.Scroll:SetScrollbarThickness(UE.FVector2D(12 / sx, 12 / sy))
  controls.Scroll:SetAlwaysShowScrollbar(persistent)
  controls.Root.Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  controls.Root.Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
end

function Details.Destroy(owner)
  if not Details.Unbind(owner) then
    return false
  end
  local controls = owner.ResultControls
  if nil == controls then
    return true
  end
  local ok = xpcall(function()
    controls.Text:RemoveFromParent()
    controls.Root:RemoveFromParent()
    controls.Border:AddChild(controls.Text)
    controls.Label:RemoveFromParent()
    controls.Close:RemoveFromParent()
    controls.Scroll:RemoveFromParent()
  end, debug.traceback)
  if not ok then
    return false
  end
  owner.ResultControls = nil
  return true
end

return Details
