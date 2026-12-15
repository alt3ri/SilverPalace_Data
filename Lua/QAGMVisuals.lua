local Style = require("Module/CommonSubModule/SubModule_QAGM/QAGMStyle")
local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Visuals = {}

function Visuals.Margin(left, top, right, bottom)
  local margin = UE.FMargin()
  margin.Left, margin.Top, margin.Right, margin.Bottom = left, top, right, bottom
  return margin
end

function Visuals.Color(value)
  if type(value) == "string" then
    return _SP.UIUtil.HexToFLinearColor(value)
  end
  return UE.FLinearColor(value.R or value[1] or 0, value.G or value[2] or 0, value.B or value[3] or 0, value.A or value[4] or 1)
end

function Visuals.SlateColor(value)
  local color = UE.FSlateColor()
  color.SpecifiedColor = Visuals.Color(value)
  return color
end

function Visuals.Font()
  local font = UE.LoadObject("/Game/Font/Packs/ZH/SPUIFont_ZH_Default.SPUIFont_ZH_Default")
  assert(nil ~= font, "QAGM Chinese font could not be loaded")
  return font
end

local function IsWidgetType(widget, className)
  return nil ~= widget and nil ~= UE and nil ~= UE[className] and type(widget.IsA) == "function" and widget:IsA(UE[className])
end

function Visuals.SetTextFont(widget, size, font)
  if IsWidgetType(widget, "UMultiLineEditableTextBox") then
    local style = widget.WidgetStyle.TextStyle
    style.Font.FontObject, style.Font.TypefaceFontName = font or Visuals.Font(), "Default"
    style.Font.Size = size or style.Font.Size
    widget:SetTextStyle(style)
    return true
  end
  if nil == widget or type(widget.SetFont) ~= "function" then
    return false
  end
  local localized = IsWidgetType(widget, "USPTextBlock") or IsWidgetType(widget, "USPEditableText")
  local policyChanged = localized and widget.FontLocalizationPolicy ~= UE.ESPFontLocalizationPolicy.KeepLocalFont
  if localized then
    widget.FontLocalizationPolicy = UE.ESPFontLocalizationPolicy.KeepLocalFont
  end
  local info = "function" == type(widget.GetFont) and widget:GetFont() or widget.Font
  if nil == info then
    return false
  end
  local targetFont = font or Visuals.Font()
  local targetSize = size or info.Size
  if info.FontObject == targetFont and info.TypefaceFontName == "Default" and info.Size == targetSize and not policyChanged then
    return true
  end
  info.FontObject, info.TypefaceFontName, info.Size = targetFont, "Default", targetSize
  widget:SetFont(info)
  return true
end

function Visuals.ApplyFonts(widget, font)
  if nil == widget or type(widget.IsA) ~= "function" then
    return
  end
  font = font or Visuals.Font()
  if IsWidgetType(widget, "UComboBoxString") then
    local info = widget.Font
    info.FontObject, info.TypefaceFontName = font, "Default"
    widget.Font = info
  elseif IsWidgetType(widget, "USPRichTextBlock") or IsWidgetType(widget, "URichTextBlock") then
    if IsWidgetType(widget, "USPRichTextBlock") then
      widget.FontLocalizationPolicy = UE.ESPFontLocalizationPolicy.KeepLocalFont
      widget.bOverrideFontFamily = true
      widget.OverrideFontFamily = font
    end
    local info = widget.DefaultTextStyleOverride.Font
    info.FontObject, info.TypefaceFontName = font, "Default"
    widget:SetDefaultFont(info)
    if IsWidgetType(widget, "USPRichTextBlock") then
      widget:RefreshLocalizedResources()
    end
  else
    Visuals.SetTextFont(widget, nil, font)
  end
  local tooltipText = widget.ToolTipText
  if nil ~= tooltipText and tostring(tooltipText) ~= "" then
    Visuals.SetTooltip(widget, tooltipText, font)
  end
  if IsWidgetType(widget, "UUserWidget") then
    local tree = widget.WidgetTree
    if tree then
      Visuals.ApplyFonts(tree.RootWidget, font)
    end
  elseif IsWidgetType(widget, "UPanelWidget") then
    for index = 0, widget:GetChildrenCount() - 1 do
      Visuals.ApplyFonts(widget:GetChildAt(index), font)
    end
  end
end

function Visuals.SetTooltip(widget, value, font)
  if nil == widget then
    return
  end
  local textValue = tostring(value or "")
  widget:SetToolTipText(textValue)
  if "" == textValue then
    widget:SetToolTip(nil)
    return
  end
  local border = widget.ToolTipWidget
  local label
  if IsWidgetType(border, "UBorder") then
    local child = border:GetContent()
    if IsWidgetType(child, "UTextBlock") then
      label = child
    end
  end
  if nil == label then
    border = UE.NewObject(UE.UBorder, widget)
    label = UE.NewObject(UE.UTextBlock, border)
    if type(font) == "function" then
      font = font()
    end
    Visuals.SetTextFont(label, 20, font)
    label:SetColorAndOpacity(Visuals.SlateColor(Style.Text))
    label:SetAutoWrapText(false)
    label.WrapTextAt = 600
    label.WrappingPolicy = UE.ETextWrappingPolicy.AllowPerCharacterWrapping
    border:SetPadding(Visuals.Margin(14, 10, 14, 10))
    border:SetBrush(Visuals.Rounded({
      0.018,
      0.024,
      0.036,
      0.98
    }, 8, Style.Divider, 1))
    border:SetContent(label)
  end
  label:SetText(textValue)
  widget:SetToolTip(border)
end

function Visuals.Rounded(color, radius, outline, width)
  local brush = UE.FSlateBrush()
  brush.DrawAs = UE.ESlateBrushDrawType.RoundedBox
  brush.TintColor = Visuals.SlateColor(color)
  brush.OutlineSettings.CornerRadii = UE.FVector4(radius, radius, radius, radius)
  brush.OutlineSettings.RoundingType = UE.ESlateBrushRoundingType.FixedRadius
  brush.OutlineSettings.Width = width or 1
  brush.OutlineSettings.Color = Visuals.SlateColor(outline or Style.Divider)
  return brush
end

function Visuals.Gradient(name, tint, material)
  local path = "/Game/UI/Common/Materials/QAGM/MI_QAGM_" .. name
  material = material or UE.LoadObject(path .. ".MI_QAGM_" .. name)
  assert(nil ~= material, "QAGM visual material could not be loaded: " .. path)
  local brush = UE.FSlateBrush()
  brush.DrawAs = UE.ESlateBrushDrawType.Image
  brush.ResourceObject = material
  brush.TintColor = Visuals.SlateColor(tint or Style.OnAccentText)
  return brush
end

function Visuals.Button(widget, role, selected)
  local style = widget.WidgetStyle
  if "navigation" == role or "tab" == role then
    widget:SetClickMethod(UE.EButtonClickMethod.PreciseClick)
    widget:SetTouchMethod(UE.EButtonTouchMethod.PreciseTap)
    style.Normal = selected and Visuals.Gradient("Selected") or Visuals.Rounded(Style.Transparent, 14, Style.Transparent, 0)
    local material = selected and style.Normal.ResourceObject or nil
    style.Hovered = selected and Visuals.Gradient("Selected", {
      1,
      1,
      1,
      0.9
    }, material) or Visuals.Rounded({
      1,
      1,
      1,
      0.065
    }, 14, Style.Divider)
    style.Pressed = Visuals.Gradient("Selected", {
      0.78,
      0.86,
      1,
      1
    }, material)
  elseif "primary" == role or "parameters" == role then
    style.Normal = Visuals.Gradient("Primary")
    local material = style.Normal.ResourceObject
    style.Hovered = Visuals.Gradient("Primary", {
      0.87,
      0.95,
      1,
      1
    }, material)
    style.Pressed = Visuals.Gradient("Primary", {
      0.66,
      0.78,
      0.94,
      1
    }, material)
  elseif "secondary" == role or "custom_action" == role then
    style.Normal = Visuals.Gradient("Secondary")
    local material = style.Normal.ResourceObject
    style.Hovered = Visuals.Gradient("Secondary", {
      1,
      1,
      1,
      0.9
    }, material)
    style.Pressed = Visuals.Gradient("Secondary", {
      0.68,
      0.78,
      0.9,
      1
    }, material)
  elseif "window" == role or "window_close" == role then
    style.Normal = Visuals.Rounded({
      0.028,
      0.044,
      0.072,
      0.56
    }, 12, Style.ShellOutline)
    style.Hovered = Visuals.Rounded("window_close" == role and {
      0.5,
      0.075,
      0.1,
      0.9
    } or {
      0.06,
      0.18,
      0.35,
      0.9
    }, 12, Style.Divider)
    style.Pressed = Visuals.Rounded({
      0.018,
      0.032,
      0.052,
      0.92
    }, 12, Style.Accent)
  elseif "quiet" == role then
    style.Normal = Visuals.Rounded({
      1,
      1,
      1,
      0.045
    }, 12, Style.Divider)
    style.Hovered = Visuals.Rounded({
      1,
      1,
      1,
      0.1
    }, 12, Style.Divider)
    style.Pressed = Visuals.Rounded({
      1,
      1,
      1,
      0.025
    }, 12, Style.Divider)
  elseif "execute" == role then
    widget:SetClickMethod(UE.EButtonClickMethod.PreciseClick)
    widget:SetTouchMethod(UE.EButtonTouchMethod.PreciseTap)
    style.Normal = Visuals.Rounded(Style.Transparent, 16, Style.Transparent, 0)
    style.Hovered = Visuals.Rounded({
      1,
      1,
      1,
      0.035
    }, 16, Style.Transparent, 0)
    style.Pressed = Visuals.Rounded({
      0.15,
      0.32,
      0.55,
      0.08
    }, 16, Style.Transparent, 0)
  else
    return
  end
  style.Disabled = Visuals.Rounded("execute" == role and Style.Transparent or Style.DisabledSurface, 12, Style.Transparent, 0)
  style.NormalPadding, style.PressedPadding = UE.FMargin(), UE.FMargin()
  widget:SetBackgroundColor(UE.FLinearColor(1, 1, 1, 1))
  widget:SetStyle(style)
end

function Visuals.Combo(widget, params, font)
  local info = widget.Font
  info.FontObject, info.TypefaceFontName, info.Size = font, "Default", params.fontsize or 26
  widget.Font = info
  widget.ForegroundColor = Visuals.SlateColor(Style.ParameterText)
  widget.ContentPadding = Visuals.Margin(18, 10, 18, 10)
  widget.MaxListHeight = 480
  local style = widget.WidgetStyle
  local button = style.ComboButtonStyle.ButtonStyle
  button.Normal = Visuals.Rounded(Style.PresetSurface, 10, Style.Divider)
  button.Hovered = Visuals.Rounded({
    0.075,
    0.095,
    0.125,
    1
  }, 10, Style.Accent)
  button.Pressed = Visuals.Rounded(Style.PresetSurface, 10, Style.Accent)
  button.NormalPadding, button.PressedPadding = UE.FMargin(), UE.FMargin()
  style.ComboButtonStyle.ButtonStyle = button
  style.ComboButtonStyle.ContentPadding = Visuals.Margin(0, 0, 12, 0)
  style.ComboButtonStyle.DownArrowPadding = Visuals.Margin(12, 0, 4, 0)
  style.ComboButtonStyle.MenuBorderPadding = Visuals.Margin(4, 4, 4, 4)
  style.ComboButtonStyle.MenuBorderBrush = Visuals.Rounded({
    0.018,
    0.023,
    0.032,
    0.99
  }, 12, Style.Divider)
  style.MenuRowPadding = Visuals.Margin(14, 10, 14, 10)
  widget.WidgetStyle = style
  local row = widget.ItemStyle
  row.TextColor = Visuals.SlateColor(Style.ParameterText)
  row.SelectedTextColor = Visuals.SlateColor(Style.OnAccentText)
  row.EvenRowBackgroundBrush = Visuals.Rounded({
    0.018,
    0.023,
    0.032,
    1
  }, 6, Style.Transparent, 0)
  row.OddRowBackgroundBrush = row.EvenRowBackgroundBrush
  row.EvenRowBackgroundHoveredBrush = Visuals.Rounded({
    0.05,
    0.09,
    0.15,
    1
  }, 6, Style.Transparent, 0)
  row.OddRowBackgroundHoveredBrush = row.EvenRowBackgroundHoveredBrush
  row.ActiveBrush = Visuals.Rounded({
    0.035,
    0.17,
    0.34,
    1
  }, 6, Style.Transparent, 0)
  row.ActiveHoveredBrush, row.InactiveBrush, row.InactiveHoveredBrush = row.ActiveBrush, row.ActiveBrush, row.ActiveBrush
  widget.ItemStyle = row
end

function Visuals.Apply(widget, node, font)
  local params, kind = node.params, node.type
  if "text" == kind or "richtext" == kind then
    Visuals.ApplyFonts(widget, font)
  elseif "button" == kind then
    Visuals.Button(widget, params.visualRole or params.role, params.selected)
  elseif "border" == kind and params.visualRole then
    if params.visualRole == "dialog" then
      widget:SetBrush(Visuals.Gradient("Surface"))
    elseif params.visualRole == "card" then
      widget:SetBrush(Visuals.Gradient("Card"))
    elseif params.visualRole == "input" then
      widget:SetBrush(Visuals.Rounded(Style.PresetSurface, 10, Style.Divider))
    end
    widget:SetBrushColor(UE.FLinearColor(1, 1, 1, 1))
  elseif "input" == kind or "checkbox" == kind or "gmcombobox" == kind then
    Visuals.ApplyFonts(widget, font)
    local label = "checkbox" == kind and widget.TextBlock_RecentCommand or Support.GetInputEditor(widget)
    local multiline = IsWidgetType(label, "UMultiLineEditableTextBox")
    if label then
      if "checkbox" == kind then
        label:SetColorAndOpacity(Visuals.SlateColor(params.fontcolor or Style.Muted))
      elseif multiline then
        local editableStyle = label.WidgetStyle
        editableStyle.ForegroundColor = Visuals.SlateColor(params.fontcolor or Style.ParameterText)
        editableStyle.TextStyle.ColorAndOpacity = editableStyle.ForegroundColor
        editableStyle.Padding = Visuals.Margin(18, 12, 18, 12)
        editableStyle.BackgroundImageNormal = Visuals.Rounded(Style.PresetSurface, 10, Style.Divider)
        editableStyle.BackgroundImageHovered = Visuals.Rounded(Style.PresetSurface, 10, Style.Accent)
        editableStyle.BackgroundImageFocused = editableStyle.BackgroundImageHovered
        editableStyle.BackgroundImageReadOnly = editableStyle.BackgroundImageNormal
        label.WidgetStyle = editableStyle
      else
        local editableStyle = label.WidgetStyle
        editableStyle.ColorAndOpacity = Visuals.SlateColor(params.fontcolor or Style.ParameterText)
        label.WidgetStyle = editableStyle
      end
      Visuals.SetTextFont(label, params.fontsize or 28, font)
    end
    if "input" == kind then
      if multiline then
        widget:SetHeightOverride(params.height or 68)
      else
        if widget.SizeBox then
          widget.SizeBox:SetHeightOverride(params.height or 68)
        end
        local overlay = label and label:GetParent()
        local background = overlay and overlay:GetChildAt(0)
        if background and type(background.SetBrush) == "function" then
          background:SetBrush(Visuals.Rounded(Style.PresetSurface, 10, Style.Divider))
          background:SetColorAndOpacity(UE.FLinearColor(1, 1, 1, 1))
        end
        if label and label.Slot then
          label.Slot:SetPadding(Visuals.Margin(18, 8, 18, 8))
        end
      end
    elseif "checkbox" == kind then
      local trigger = params.role == "continuous"
      local controlScale = trigger and 1.5 or 1
      widget.Button_RecentCommand.Slot:SetSize(UE.FVector2D(196 * controlScale, 56 * controlScale))
      local button = widget.Button_RecentCommand.WidgetStyle
      for _, field in ipairs({
        "Normal",
        "Hovered",
        "Pressed",
        "Disabled"
      }) do
        button[field] = Visuals.Rounded(Style.Transparent, 0, Style.Transparent, 0)
      end
      widget.Button_RecentCommand:SetStyle(button)
      local contentSlot = widget.Button_RecentCommand:GetChildAt(0).Slot
      contentSlot:SetPadding(UE.FMargin())
      contentSlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
      contentSlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
      local checkbox = widget.CheckBox_RecentEntry
      local row = checkbox:GetParent()
      row.Slot:SetOffsets(Visuals.Margin(2, 0, 2, 0))
      checkbox.Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Center)
      local checkStyle = checkbox.WidgetStyle
      for _, field in ipairs({
        "UncheckedImage",
        "UncheckedHoveredImage",
        "UncheckedPressedImage"
      }) do
        checkStyle[field] = Visuals.Rounded({
          0.025,
          0.032,
          0.045,
          0.8
        }, 5, {
          0.55,
          0.65,
          0.77,
          0.8
        }, 1.5)
        local size = checkStyle[field].ImageSize
        size.X, size.Y = 28 * controlScale, 28 * controlScale
      end
      for _, field in ipairs({
        "CheckedImage",
        "CheckedHoveredImage",
        "CheckedPressedImage"
      }) do
        local size = checkStyle[field].ImageSize
        size.X, size.Y = 28 * controlScale, 28 * controlScale
      end
      checkbox.WidgetStyle = checkStyle
      local scale = label:GetParent()
      scale:SetStretch(UE.EStretch.ScaleToFit)
      scale:SetStretchDirection(UE.EStretchDirection.DownOnly)
      scale.Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Center)
    end
  end
end

return Visuals
