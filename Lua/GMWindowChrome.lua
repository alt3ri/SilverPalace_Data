local Chrome = {}
Chrome.WindowSymbols = {
  Minimize = "\226\128\148",
  Restore = "\226\150\161",
  Close = "\195\151"
}
Chrome.WindowButtonWidth = 52
Chrome.WindowButtonGap = Chrome.WindowButtonWidth * 0.5

function Chrome.Margin(left, top, right, bottom)
  local value = UE.FMargin()
  value.Left, value.Top, value.Right, value.Bottom = left, top, right, bottom
  return value
end

local function Color(r, g, b, a)
  local value = UE.FSlateColor()
  value.SpecifiedColor = UE.FLinearColor(r, g, b, a or 1)
  return value
end

local function Brush(r, g, b, a, outline, radius)
  local value = UE.FSlateBrush()
  value.DrawAs = UE.ESlateBrushDrawType.RoundedBox
  value.TintColor = Color(r, g, b, a or 1)
  radius = radius or 10
  value.OutlineSettings.CornerRadii = UE.FVector4(radius, radius, radius, radius)
  value.OutlineSettings.RoundingType = UE.ESlateBrushRoundingType.FixedRadius
  value.OutlineSettings.Width = 1
  local edge = outline or {
    0.22,
    0.34,
    0.5,
    math.min(a or 1, 0.85)
  }
  value.OutlineSettings.Color = Color(edge[1], edge[2], edge[3], edge[4])
  return value
end

function Chrome.Theme(name)
  if tostring(name or "DEBUGGM"):upper() == "QAGM" then
    return {
      Name = "QAGM",
      Surface = {
        0.055,
        0.09,
        0.16,
        0.3
      },
      Normal = {
        0.1,
        0.18,
        0.31,
        0.72
      },
      Hovered = {
        0.16,
        0.29,
        0.46,
        0.84
      },
      Pressed = {
        0.07,
        0.12,
        0.22,
        0.92
      },
      Outline = {
        0.32,
        0.52,
        0.78,
        0.7
      },
      ButtonText = {
        0.94,
        0.97,
        1,
        1
      },
      CornerRadius = 10,
      ButtonPadding = {
        10,
        4,
        10,
        4
      }
    }
  end
  return {
    Name = "DEBUGGM",
    Surface = {
      0.025,
      0.04,
      0.065,
      0.55
    },
    Normal = {
      0.495466,
      0.495466,
      0.495466,
      1.0
    },
    Hovered = {
      0.724268,
      0.724268,
      0.724268,
      1.0
    },
    Pressed = {
      0.384266,
      0.384266,
      0.384266,
      1.0
    },
    Outline = {
      0.695111,
      0.695111,
      0.695111,
      1.0
    },
    ButtonText = {
      0.035,
      0.045,
      0.06,
      1
    },
    CornerRadius = 4,
    ButtonPadding = {
      12,
      1.5,
      12,
      1.5
    }
  }
end

function Chrome.StyleText(widget, size)
  local font = UE.LoadObject("/Game/Font/Packs/ZH/SPUIFont_ZH_Default.SPUIFont_ZH_Default")
  assert(nil ~= font, "developer panel Chinese font is unavailable")
  if widget:IsA(UE.URichTextBlock) then
    if UE.USPRichTextBlock and widget:IsA(UE.USPRichTextBlock) then
      widget.FontLocalizationPolicy = UE.ESPFontLocalizationPolicy.KeepLocalFont
      widget.bOverrideFontFamily, widget.OverrideFontFamily = true, font
    end
    local style = widget.DefaultTextStyleOverride
    style.Font.FontObject, style.Font.TypefaceFontName, style.Font.Size = font, "Default", size
    style.ColorAndOpacity = Color(0.94, 0.97, 1)
    widget:SetDefaultTextStyle(style)
  else
    if UE.USPTextBlock and widget:IsA(UE.USPTextBlock) then
      widget.FontLocalizationPolicy = UE.ESPFontLocalizationPolicy.KeepLocalFont
    end
    local info = widget.Font
    info.FontObject, info.TypefaceFontName, info.Size = font, "Default", size
    widget:SetFont(info)
    widget:SetColorAndOpacity(Color(0.94, 0.97, 1))
  end
  widget:SetAutoWrapText(false)
  widget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  widget:SetClipping(UE.EWidgetClipping.ClipToBounds)
end

function Chrome.Label(owner, text, size)
  local label = UE.NewObject(UE.URichTextBlock, owner)
  Chrome.StyleText(label, size or 24)
  label:SetText(text or "")
  return label
end

function Chrome.SingleLine(value)
  local text = tostring(value or ""):gsub("[\r\n\t]+", " "):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
  return text
end

function Chrome.Button(owner, button, text, width, theme, tooltip, height)
  theme = theme or Chrome.Theme("DEBUGGM")
  local labelSize = height and math.max(12, math.floor(height - 4)) or 24
  local label = Chrome.Label(owner, text, labelSize)
  if theme and theme.ButtonText then
    local color = Color(theme.ButtonText[1], theme.ButtonText[2], theme.ButtonText[3], theme.ButtonText[4])
    local style = label.DefaultTextStyleOverride
    style.ColorAndOpacity = color
    label:SetDefaultTextStyle(style)
  end
  local content = UE.NewObject(UE.USizeBox, owner)
  content:SetWidthOverride(width or 120)
  content:SetHeightOverride(height or 52)
  content:SetContent(label)
  label:SetJustification(UE.ETextJustify.Center)
  label.Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Center)
  label.Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Center)
  button:SetContent(content)
  local style = button.WidgetStyle
  style.Normal, style.Hovered, style.Pressed = Brush(theme.Normal[1], theme.Normal[2], theme.Normal[3], theme.Normal[4], theme.Outline, theme.CornerRadius), Brush(theme.Hovered[1], theme.Hovered[2], theme.Hovered[3], theme.Hovered[4], theme.Outline, theme.CornerRadius), Brush(theme.Pressed[1], theme.Pressed[2], theme.Pressed[3], theme.Pressed[4], theme.Outline, theme.CornerRadius)
  local padding = theme.ButtonPadding or {
    10,
    4,
    10,
    4
  }
  style.NormalPadding, style.PressedPadding = Chrome.Margin(padding[1], padding[2], padding[3], padding[4]), Chrome.Margin(padding[1], padding[2], padding[3], padding[4])
  button:SetStyle(style)
  button:SetBackgroundColor(UE.FLinearColor(1, 1, 1, 1))
  if nil ~= tooltip and type(button.SetToolTipText) == "function" then
    button:SetToolTipText(tostring(tooltip))
  end
  button:SetVisibility(UE.ESlateVisibility.Visible)
  local box = UE.NewObject(UE.USizeBox, owner)
  box:SetWidthOverride(width or 120)
  box:SetHeightOverride(height or 52)
  box:AddChild(button)
  return box
end

function Chrome.RowChild(row, child, fill, leftPadding)
  leftPadding = leftPadding or 6
  local slot = row:AddChild(child)
  slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Center)
  slot:SetPadding(Chrome.Margin(nil ~= leftPadding and leftPadding or fill and 12 or 6, 0, 0, 0))
  local size = UE.FSlateChildSize()
  size.SizeRule = fill and UE.ESlateSizeRule.Fill or UE.ESlateSizeRule.Automatic
  size.Value = 1
  slot:SetSize(size)
  return slot
end

function Chrome.Surface(owner, row, theme, alpha, padding)
  theme = theme or Chrome.Theme("DEBUGGM")
  local surface = theme.Surface
  local border = UE.NewObject(UE.UBorder, owner)
  border:SetBrush(Brush(surface[1], surface[2], surface[3], alpha or surface[4], theme.Outline, theme.CornerRadius))
  border:SetPadding(padding or Chrome.Margin(8, 10, 8, 10))
  border:SetContent(row)
  return border
end

return Chrome
