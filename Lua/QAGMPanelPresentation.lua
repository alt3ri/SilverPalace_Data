local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local Style = require("Module/CommonSubModule/SubModule_QAGM/QAGMStyle")
local Presentation = {}

local function MobileScale()
  local cppUtil = _SP and _SP.CPPUtil
  if nil == cppUtil or type(cppUtil.IsMobilePlatform) ~= "function" then
    return 1
  end
  local ok, mobile = pcall(cppUtil.IsMobilePlatform)
  return ok and true == mobile and 1.2 or 1
end

local MOBILE_BUTTON_SCALE = MobileScale()

local function TextValue(value)
  if nil == value then
    return ""
  end
  local valueType = type(value)
  if "string" == valueType then
    return value
  end
  if "userdata" == valueType or "table" == valueType then
    local ok, text = pcall(function()
      if type(value.ToString) == "function" then
        return value:ToString()
      end
    end)
    if ok and nil ~= text then
      return tostring(text)
    end
  end
  return tostring(value)
end

local function Canvas(widget, left, top, right, bottom, maxX, maxY, z)
  local slot = widget.Slot
  local anchors = slot:GetAnchors()
  anchors.Minimum, anchors.Maximum = UE.FVector2D(0, 0), UE.FVector2D(maxX or 1, maxY or 0)
  slot:SetAnchors(anchors)
  slot:SetAlignment(UE.FVector2D(0, 0))
  slot:SetOffsets(Visuals.Margin(left, top, right, bottom))
  slot:SetZOrder(z or 0)
end

local function Fill(slot)
  slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
end

local function SnapshotCanvas(widget)
  local slot = widget and widget.Slot
  if not slot then
    return nil
  end
  return {
    Anchors = slot:GetAnchors(),
    Alignment = slot:GetAlignment(),
    Offsets = slot:GetOffsets(),
    ZOrder = slot:GetZOrder()
  }
end

local function RestoreCanvas(widget, layout)
  local slot = widget and widget.Slot
  if not slot or not layout then
    return
  end
  slot:SetAnchors(layout.Anchors)
  slot:SetAlignment(layout.Alignment)
  slot:SetOffsets(layout.Offsets)
  slot:SetZOrder(layout.ZOrder)
end

local function ReadSlotValue(slot, getter, field)
  if type(slot[getter]) == "function" then
    return slot[getter](slot)
  end
  return slot[field]
end

local function SnapshotBoxSlot(slot)
  if not slot then
    return nil
  end
  return {
    Padding = ReadSlotValue(slot, "GetPadding", "Padding"),
    HorizontalAlignment = ReadSlotValue(slot, "GetHorizontalAlignment", "HorizontalAlignment"),
    VerticalAlignment = ReadSlotValue(slot, "GetVerticalAlignment", "VerticalAlignment")
  }
end

local function RestoreBoxSlot(slot, layout)
  if not slot or not layout then
    return
  end
  if type(slot.SetPadding) == "function" then
    slot:SetPadding(layout.Padding)
  else
    slot.Padding = layout.Padding
  end
  if "function" == type(slot.SetHorizontalAlignment) then
    slot:SetHorizontalAlignment(layout.HorizontalAlignment)
  else
    slot.HorizontalAlignment = layout.HorizontalAlignment
  end
  if "function" == type(slot.SetVerticalAlignment) then
    slot:SetVerticalAlignment(layout.VerticalAlignment)
  else
    slot.VerticalAlignment = layout.VerticalAlignment
  end
end

local function Label(owner, text, size)
  local label = UE.NewObject(UE.UTextBlock, owner)
  Visuals.SetTextFont(label, size)
  label:SetText(text)
  label:SetColorAndOpacity(Visuals.SlateColor(Style.Text))
  label:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  return label
end

local function PageButton(owner, text)
  local button = UE.NewObject(UE.UButton, owner)
  local size = UE.NewObject(UE.USizeBox, owner)
  size:SetWidthOverride(64 * MOBILE_BUTTON_SCALE)
  size:SetHeightOverride(52 * MOBILE_BUTTON_SCALE)
  local label = Label(button, text, 24 * MOBILE_BUTTON_SCALE)
  label:SetJustification(UE.ETextJustify.Center)
  size:SetContent(label)
  label.Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Center)
  label.Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Center)
  button:SetContent(size)
  Visuals.Button(button, "quiet")
  return button, label
end

local function WindowButton(button, close, symbol, tooltip)
  local content = button:GetContent()
  local box
  if content and content:IsA(UE.USizeBox) then
    box = content
  else
    box = UE.NewObject(UE.USizeBox, button)
    button:SetContent(box)
  end
  box:SetWidthOverride(76 * MOBILE_BUTTON_SCALE)
  box:SetHeightOverride(68 * MOBILE_BUTTON_SCALE)
  local label = Label(button, symbol or close and "\195\151" or "\226\136\146", 32 * MOBILE_BUTTON_SCALE)
  label:SetJustification(UE.ETextJustify.Center)
  box:SetContent(label)
  label.Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Center)
  label.Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Center)
  Visuals.Button(button, close and "window_close" or "window")
  button:SetVisibility(UE.ESlateVisibility.Visible)
  Visuals.SetTooltip(button, tooltip or close and "\229\133\179\233\151\173QAGM" or "\231\188\169\229\176\143\228\184\186\230\181\174\229\138\168\233\157\162\230\157\191")
  return label
end

local function SnapshotOperationChildren(widget)
  local layouts = {}
  if nil == widget or type(widget.GetChildrenCount) ~= "function" or "function" ~= type(widget.GetChildAt) then
    return layouts
  end
  for index = 0, widget:GetChildrenCount() - 1 do
    local child = widget:GetChildAt(index)
    layouts[index + 1] = {
      Child = child,
      Slot = SnapshotBoxSlot(child and child.Slot)
    }
  end
  return layouts
end

local function RestoreOperationChildren(widget, layouts)
  if nil == widget or type(widget.AddChild) ~= "function" then
    return
  end
  if "function" == type(widget.ClearChildren) then
    widget:ClearChildren()
  end
  for _, entry in ipairs(layouts or {}) do
    local child = entry and entry.Child
    if child then
      widget:AddChild(child)
      RestoreBoxSlot(child.Slot, entry.Slot or entry)
    end
  end
end

local function ReorderWindowOperations(widget, compact, fullScreen, close)
  if nil == widget or type(widget.ClearChildren) ~= "function" or "function" ~= type(widget.AddChild) then
    return false
  end
  widget:ClearChildren()
  local children = {
    compact,
    fullScreen,
    close
  }
  for _, child in ipairs(children) do
    if child then
      widget:AddChild(child)
    end
  end
  return true
end

local function SpaceWindowOperations(widget)
  if nil == widget or type(widget.GetChildrenCount) ~= "function" or "function" ~= type(widget.GetChildAt) then
    return
  end
  local gap = 24 * MOBILE_BUTTON_SCALE
  for index = 0, widget:GetChildrenCount() - 1 do
    local child = widget:GetChildAt(index)
    local slot = child and child.Slot
    if slot and "function" == type(slot.SetPadding) then
      slot:SetPadding(Visuals.Margin(0 == index and 0 or gap, 0, 0, 0))
    end
  end
end

local function FindNamedWidget(widget, name)
  if not widget then
    return nil
  end
  local ok, direct = pcall(function()
    return widget[name]
  end)
  if ok and direct then
    return direct
  end
  local library = UE.USPUIFunctionLibrary
  local finder = library and library.FindWidgetByName
  if type(finder) ~= "function" then
    return nil
  end
  local foundOk, found = pcall(finder, widget, name)
  if foundOk then
    return found
  end
  return nil
end

local function Shell(widget, surfaceName)
  local surface = widget[surfaceName]
  assert(surface, "QAGM shell surface missing: " .. surfaceName)
  surface:SetBrush(Visuals.Rounded(Style.Surface, Style.ShellRadius, Style.ShellOutline, 1))
  surface:SetBrushColor(UE.FLinearColor(1, 1, 1, 1))
  local blur = FindNamedWidget(widget, "BackgroundBlur_QAGM")
  if blur then
    blur:SetBlurStrength(Style.BlurStrength)
    blur:SetBlurRadius(6)
    blur:SetCornerRadius(UE.FVector4(Style.ShellRadius, Style.ShellRadius, Style.ShellRadius, Style.ShellRadius))
  end
end

local function Decoration(resources, color)
  local border = UE.NewObject(UE.UBorder, resources.Panel)
  border:SetBrush(Visuals.Rounded(color, 14, Style.Transparent, 0))
  border:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  resources.Parent:AddChild(border)
  resources.Decorations[#resources.Decorations + 1] = border
  return border
end

local function Current(owner, resources)
  return owner.QAGMPanelPresentation == resources and resources.Active and owner.ProductionState == resources.State and not resources.State.Closed
end

local function Bind(owner, resources, delegate, callback)
  local handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(delegate, resources, function(_, _, ...)
    if Current(owner, resources) and not resources.Syncing then
      return callback(...)
    end
  end)
  assert(handle, "QAGM search delegate registration failed")
  resources.Handles[#resources.Handles + 1] = handle
end

function Presentation.Mount(owner)
  if Presentation.Destroy(owner) == false then
    return false, "QAGM previous presentation cleanup failed"
  end
  local panel = owner.WidgetBP.QAGMPanelInstance
  local main = panel.HorizontalBox_MainContent
  local parent = main:GetParent()
  assert(parent:IsA(UE.UCanvasPanel), "QAGM content must be hosted in its density CanvasPanel")
  local operationsWidget = panel.HorizontalBox_WindowOperations
  local resources = {
    Active = true,
    Panel = panel,
    Parent = parent,
    Main = main,
    State = owner.ProductionState,
    Handles = {},
    Decorations = {},
    OriginalMainLayout = SnapshotCanvas(main),
    OriginalHeaderLayout = SnapshotCanvas(panel.ScrollBox_Header),
    OriginalOperationsLayout = SnapshotBoxSlot(operationsWidget and operationsWidget.Slot),
    OriginalOperationChildren = SnapshotOperationChildren(operationsWidget)
  }
  owner.QAGMPanelPresentation = resources
  Shell(panel, "Border_MainPanelSurface")
  Shell(owner.WidgetBP.QAGMCompactInstance, "Border_CompactSurface")
  WindowButton(panel.Button_Compact, false)
  WindowButton(panel.Button_Close, true)
  local operations = panel.HorizontalBox_WindowOperations.Slot
  operations:SetPadding(Visuals.Margin(0, 18, 24, 0))
  operations:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Right)
  operations:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Top)
  local operationReserve = 276 * MOBILE_BUTTON_SCALE + 24
  Canvas(panel.ScrollBox_Header, 304, 20, math.max(208, operationReserve), 72, 1, 0, 4)
  Canvas(Decoration(resources, Style.HeaderSurface), 12, 10, 12, 88, 1, 0, -2)
  Canvas(Decoration(resources, Style.SidebarSurface), 12, 194, 280, 20, 0, 1, -2)
  main.Slot:SetOffsets(Visuals.Margin(24, 204, 24, 24))
  local row = UE.NewObject(UE.UHorizontalBox, panel)
  parent:AddChild(row)
  resources.Row = row
  Canvas(row, 24, 118, 24, 64, 1, 0, 5)
  local input = UE.NewObject(UE.UEditableTextBox, panel)
  local inputStyle = input.WidgetStyle
  inputStyle.TextStyle.Font.FontObject, inputStyle.TextStyle.Font.TypefaceFontName, inputStyle.TextStyle.Font.Size = Visuals.Font(), "Default", 26
  inputStyle.ForegroundColor = Visuals.SlateColor(Style.Text)
  inputStyle.BackgroundColor = Visuals.SlateColor(Style.OnAccentText)
  inputStyle.Padding = Visuals.Margin(18, 8, 18, 8)
  inputStyle.BackgroundImageNormal = Visuals.Rounded({
    0.018,
    0.029,
    0.048,
    0.55
  }, 12, Style.ShellOutline)
  inputStyle.BackgroundImageHovered = Visuals.Rounded(Style.PresetSurface, 12, Style.Divider)
  inputStyle.BackgroundImageFocused = Visuals.Rounded(Style.PresetSurface, 12, Style.Accent)
  input.WidgetStyle = inputStyle
  input:SetHintText("\230\144\156\231\180\162\229\133\168\233\131\168\229\145\189\228\187\164 \194\183 \229\144\141\231\167\176 / ID / \230\143\143\232\191\176")
  input.ClearKeyboardFocusOnCommit = false
  local slot = row:AddChild(input)
  local size = UE.FSlateChildSize()
  size.SizeRule, size.Value = UE.ESlateSizeRule.Fill, 1
  slot:SetSize(size)
  Fill(slot)
  resources.Input = input
  local count = Label(panel, "\229\133\168\233\131\168\229\145\189\228\187\164", 22)
  count:SetColorAndOpacity(Visuals.SlateColor(Style.Muted))
  local countSlot = row:AddChild(count)
  countSlot:SetPadding(Visuals.Margin(18, 0, 18, 0))
  countSlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Center)
  resources.Count = count
  local clear = UE.NewObject(UE.UButton, panel)
  local clearSize = UE.NewObject(UE.USizeBox, panel)
  clearSize:SetWidthOverride(96 * MOBILE_BUTTON_SCALE)
  clearSize:SetContent(Label(panel, "\230\184\133\231\169\186", 23 * MOBILE_BUTTON_SCALE))
  clearSize:GetContent():SetJustification(UE.ETextJustify.Center)
  clearSize:GetContent().Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Center)
  clear:SetContent(clearSize)
  Visuals.Button(clear, "quiet")
  Fill(row:AddChild(clear))
  resources.Clear = clear
  local fullScreen = UE.NewObject(UE.UButton, panel)
  local fullScreenLabel = WindowButton(fullScreen, false, "\226\150\161", "\229\133\168\229\177\143")
  ReorderWindowOperations(operationsWidget, panel.Button_Compact, fullScreen, panel.Button_Close)
  for index = 0, operationsWidget:GetChildrenCount() - 1 do
    Fill(operationsWidget:GetChildAt(index).Slot)
  end
  resources.FullScreen, resources.FullScreenLabel = fullScreen, fullScreenLabel
  SpaceWindowOperations(operationsWidget)
  local previous = PageButton(panel, "<")
  local next = PageButton(panel, ">")
  Fill(row:AddChild(previous))
  Fill(row:AddChild(next))
  resources.PreviousPage, resources.NextPage = previous, next
  Bind(owner, resources, input.OnTextChanged, function(text)
    resources.Editing = true
    local ok, result = xpcall(function()
      local value = TextValue(resources.Input:GetText())
      local changed = resources.State:SetSearchQuery(value, {DeferResults = true})
      Presentation.Sync(owner)
      return changed
    end, debug.traceback)
    resources.Editing = false
    if not ok then
      error(result)
    end
    if type(result) == "table" and result.Changed == true and owner.SearchRefreshTick == nil then
      Presentation.Sync(owner, true)
    end
    return result
  end)
  Bind(owner, resources, clear.OnClicked, function()
    return resources.State:SetSearchQuery("", {DeferResults = true})
  end)
  Bind(owner, resources, previous.OnClicked, function()
    local search = resources.State:GetSearchState()
    local result = resources.State:SetSearchPage(search.Page - 1)
    Presentation.Sync(owner)
    return result
  end)
  Bind(owner, resources, next.OnClicked, function()
    local search = resources.State:GetSearchState()
    local result = resources.State:SetSearchPage(search.Page + 1)
    Presentation.Sync(owner)
    return result
  end)
  Bind(owner, resources, fullScreen.OnClicked, function()
    if type(owner.ToggleFullScreen) ~= "function" then
      return false
    end
    local accepted = owner:ToggleFullScreen()
    if accepted and resources.FullScreenLabel ~= nil then
      local full = owner:IsFullScreen()
      resources.FullScreenLabel:SetText(full and "\226\150\163" or "\226\150\161")
      Visuals.SetTooltip(resources.FullScreen, full and "\232\191\152\229\142\159" or "\229\133\168\229\177\143")
    end
    return accepted
  end)
  Presentation.Sync(owner)
  return true
end

function Presentation.Sync(owner, preserveInput)
  local resources = owner.QAGMPanelPresentation
  if not resources or not Current(owner, resources) then
    return
  end
  local search = resources.State:GetSearchState(resources.Editing == true)
  resources.Syncing = true
  if not resources.Editing and not preserveInput and TextValue(resources.Input:GetText()) ~= search.Query then
    resources.Input:SetText(search.Query)
  end
  if search.Active and search.ResultsDeferred then
    resources.Count:SetText("\230\144\156\231\180\162\228\184\173...")
  else
    local count = search.Active and tostring(search.Count) .. "\233\161\185\231\187\147\230\158\156" or "\229\133\168\233\131\168\229\145\189\228\187\164"
    if search.Active and search.PageCount > 1 then
      count = count .. "  " .. tostring(search.Page) .. "/" .. tostring(search.PageCount)
    end
    resources.Count:SetText(count)
  end
  resources.Clear:SetIsEnabled(search.Active)
  resources.PreviousPage:SetIsEnabled(search.Active and search.Page > 1)
  resources.NextPage:SetIsEnabled(search.Active and search.Page < search.PageCount)
  resources.PreviousPage:SetVisibility(search.Active and search.Page > 1 and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  resources.NextPage:SetVisibility(search.Active and search.Page < search.PageCount and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  resources.Syncing = false
end

function Presentation.Destroy(owner)
  local resources = owner.QAGMPanelPresentation
  if not resources then
    return true
  end
  resources.Active = false
  local failed = false
  for index = #resources.Handles, 1, -1 do
    local handle = resources.Handles[index]
    local ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, handle)
    if ok and false ~= result then
      table.remove(resources.Handles, index)
    else
      failed = true
    end
  end
  if resources.Row then
    local ok, result = pcall(resources.Row.RemoveFromParent, resources.Row)
    if not ok or false == result then
      failed = true
    end
  end
  if resources.FullScreen then
    local ok, result = pcall(resources.FullScreen.RemoveFromParent, resources.FullScreen)
    if not ok or false == result then
      failed = true
    end
  end
  for index = #resources.Decorations, 1, -1 do
    local widget = resources.Decorations[index]
    local ok, result = pcall(widget.RemoveFromParent, widget)
    if ok and false ~= result then
      table.remove(resources.Decorations, index)
    else
      failed = true
    end
  end
  
  local function restoreMain()
    RestoreCanvas(resources.Main, resources.OriginalMainLayout)
  end
  
  local ok = pcall(restoreMain)
  if not ok then
    failed = true
  end
  
  local function restoreHeader()
    RestoreCanvas(resources.Panel.ScrollBox_Header, resources.OriginalHeaderLayout)
  end
  
  ok = pcall(restoreHeader)
  if not ok then
    failed = true
  end
  
  local function restoreOperations()
    RestoreBoxSlot(resources.Panel.HorizontalBox_WindowOperations and resources.Panel.HorizontalBox_WindowOperations.Slot, resources.OriginalOperationsLayout)
  end
  
  ok = pcall(restoreOperations)
  if not ok then
    failed = true
  end
  
  local function restoreOperationChildren()
    RestoreOperationChildren(resources.Panel.HorizontalBox_WindowOperations, resources.OriginalOperationChildren)
  end
  
  ok = pcall(restoreOperationChildren)
  if not ok then
    failed = true
  end
  if not failed then
    owner.QAGMPanelPresentation = nil
  end
  return not failed
end

return Presentation
