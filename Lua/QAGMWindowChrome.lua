local Chrome = require("Module/CommonSubModule/SubModule_GM/Controller/GMWindowChrome")
local WindowChrome = {}
local QAGMTheme = Chrome.Theme("QAGM")

local function MobileButtonScale()
  local cppUtil = _SP and _SP.CPPUtil
  if nil == cppUtil or type(cppUtil.IsMobilePlatform) ~= "function" then
    return 1
  end
  local ok, mobile = pcall(cppUtil.IsMobilePlatform)
  return ok and true == mobile and 1.25 or 1
end

local BUTTON_SCALE = MobileButtonScale() > 1 and 1.5625 or 1
local BUTTON_WIDTH = Chrome.WindowButtonWidth * BUTTON_SCALE
local BUTTON_GAP = BUTTON_WIDTH * 0.5
WindowChrome.MinimalHeight = BUTTON_WIDTH + 20
local MINIMAL_CONTROL_SIZE = BUTTON_WIDTH

local function Gesture(chrome, name)
  return chrome.GestureWidgets and chrome.GestureWidgets[name] or chrome.Widget[name]
end

local function SizeButton(chrome, name, minimal)
  local size = minimal and MINIMAL_CONTROL_SIZE or BUTTON_WIDTH
  local button = chrome.Widget[name]
  local content = button:GetContent()
  local label = content:GetContent()
  chrome.Boxes[name]:SetWidthOverride(size)
  chrome.Boxes[name]:SetHeightOverride(size)
  content:SetWidthOverride(size)
  content:SetHeightOverride(size)
  local style = label.DefaultTextStyleOverride
  style.Font.Size = (minimal and 18 or 24) * BUTTON_SCALE
  label:SetDefaultTextStyle(style)
end

function WindowChrome.Build(widget)
  local row = widget.HorizontalBox_TitleBar
  assert(row and widget.Button_Minimal and widget.Button_Expand, "QAGM compact title controls are incomplete")
  row:ClearChildren()
  Chrome.StyleText(widget.Text_CompactTitle, 26)
  Chrome.StyleText(widget.Text_MinimalSummary, 24)
  Chrome.RowChild(row, widget.Text_CompactTitle, true)
  Chrome.RowChild(row, widget.Text_MinimalSummary, true)
  local result = {
    Widget = widget,
    Boxes = {}
  }
  for index, entry in ipairs({
    {
      "Button_Minimal",
      Chrome.WindowSymbols.Minimize,
      BUTTON_WIDTH,
      "\230\158\129\229\176\143\229\140\150"
    },
    {
      "Button_Expand",
      Chrome.WindowSymbols.Restore,
      BUTTON_WIDTH,
      "\230\148\190\229\164\167"
    },
    {
      "Button_Restore",
      Chrome.WindowSymbols.Restore,
      BUTTON_WIDTH,
      "\230\148\190\229\164\167"
    },
    {
      "Button_Close",
      Chrome.WindowSymbols.Close,
      BUTTON_WIDTH,
      "\229\133\179\233\151\173"
    }
  }) do
    local box = Chrome.Button(widget, widget[entry[1]], entry[2], entry[3], QAGMTheme, entry[4])
    Chrome.RowChild(row, box, false, 1 == index and 6 or BUTTON_GAP)
    result.Boxes[entry[1]] = box
  end
  for _, name in ipairs({
    "Button_Minimal",
    "Button_Expand",
    "Button_Restore",
    "Button_Close"
  }) do
    SizeButton(result, name, false)
  end
  row.Slot:SetPadding(Chrome.Margin(8, 10, 12, 10))
  local size = UE.FSlateChildSize()
  size.SizeRule, size.Value = UE.ESlateSizeRule.Automatic, 1
  row.Slot:SetSize(size)
  result.Theme = QAGMTheme
  return result
end

function WindowChrome.SetMode(chrome, minimal, summary)
  local widget = chrome.Widget
  if chrome.MinimalMode ~= minimal then
    Chrome.StyleText(widget.Text_MinimalSummary, minimal and 18 or 24)
    SizeButton(chrome, "Button_Expand", minimal)
    SizeButton(chrome, "Button_Close", minimal)
    chrome.MinimalMode = minimal
  end
  widget.Text_CompactTitle:SetVisibility(minimal and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.HitTestInvisible)
  widget.Text_MinimalSummary:SetVisibility(minimal and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
  if minimal then
    widget.Text_MinimalSummary:SetText(Chrome.SingleLine(summary))
  end
  for name, box in pairs(chrome.Boxes) do
    local visible = "Button_Close" == name or minimal and "Button_Expand" == name or not minimal and "Button_Expand" ~= name
    box:SetVisibility(visible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    widget[name]:SetVisibility(UE.ESlateVisibility.Visible)
  end
  for _, suffix in ipairs({
    "Left",
    "Right",
    "Top",
    "Bottom",
    "TopLeft",
    "TopRight",
    "BottomLeft"
  }) do
    Gesture(chrome, "ResizeHandle_" .. suffix):SetVisibility(minimal and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  end
  local bottomRight = Gesture(chrome, "ResizeHandle_BottomRight")
  if bottomRight then
    bottomRight:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local scaleHandle = Gesture(chrome, "ScaleHandle")
  if scaleHandle then
    scaleHandle:SetVisibility(minimal and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  end
end

function WindowChrome.LayoutHitTargets(chrome, width, height, physicalScale, minimal)
  local widget = chrome.Widget
  physicalScale = math.max(0.001, physicalScale)
  local mobile = BUTTON_SCALE > 1
  local mobileHitScale = mobile and 1.3 or 1
  local edgePixels = (mobile and 44 or 12) * mobileHitScale
  local cornerPixels = (mobile and 48 or 24) * mobileHitScale
  local scaleFraction = mobile and 0.3333333333333333 * mobileHitScale or 0.3333333333333333
  local edge = math.min(edgePixels / physicalScale, width / (mobile and 5 or 8), height / (mobile and 3 or 6))
  local corner = math.min(cornerPixels / physicalScale, width / (mobile and 5 or 6), height * (mobile and 0.35 or 0.3))
  local scaleWidth = math.min(width * scaleFraction, width)
  local scaleHeight = math.min(height * scaleFraction, height)
  local visualEdge = math.min(12 / physicalScale, width / 8, height / 6)
  local visualCorner = math.min(24 / physicalScale, width / 6, height * 0.3)
  local visualScaleSize = math.min(28 / physicalScale, width / 6, height * 0.3)
  local topInset = 10
  local titleHeight = math.min(BUTTON_WIDTH + topInset + 10, height)
  local buttons = (minimal and 2 or 3) * (BUTTON_WIDTH + BUTTON_GAP) + 12
  chrome.HitRegions = {}
  local row = widget.HorizontalBox_TitleBar
  if row and row.Slot and type(row.Slot.SetPadding) == "function" then
    row.Slot:SetPadding(Chrome.Margin(minimal and 8 or visualCorner, topInset, 12, 10))
  end
  
  local function place(surface, x, y, w, h)
    if nil == surface or nil == surface.Slot then
      return
    end
    x, y = math.max(0, x), math.max(0, y)
    w, h = math.max(0, math.min(w, width - x)), math.max(0, math.min(h, height - y))
    local region = {
      X = x,
      Y = y,
      Width = w,
      Height = h
    }
    chrome.HitRegions[surface] = region
    local slot = surface.Slot
    local anchors = UE.FAnchors()
    anchors.Minimum, anchors.Maximum = UE.FVector2D(0, 0), UE.FVector2D(0, 0)
    slot:SetAnchors(anchors)
    slot:SetAlignment(UE.FVector2D(0, 0))
    slot:SetAutoSize(false)
    slot:SetPosition(UE.FVector2D(x, y))
    slot:SetSize(UE.FVector2D(w, h))
  end
  
  local dragLeft = minimal and 12 or visualCorner
  place(Gesture(chrome, "DragSurface_Title"), dragLeft, minimal and 0 or topInset, width - buttons - dragLeft, minimal and height or titleHeight - topInset)
  if minimal then
    return
  end
  place(Gesture(chrome, "ResizeHandle_TopLeft"), 0, 0, corner, corner)
  place(Gesture(chrome, "ResizeHandle_TopRight"), width - corner, 0, corner, topInset)
  local topWidth = math.max(0, width - buttons - corner)
  place(Gesture(chrome, "ResizeHandle_Top"), corner, 0, topWidth, math.max(topInset, math.min(edge, height)))
  place(Gesture(chrome, "ResizeHandle_Left"), 0, corner, edge, height - 2 * corner)
  place(Gesture(chrome, "ResizeHandle_Right"), width - edge, titleHeight, edge, math.max(0, height - titleHeight - scaleHeight))
  place(Gesture(chrome, "ResizeHandle_BottomLeft"), 0, height - corner, corner, corner)
  place(Gesture(chrome, "ScaleHandle"), width - scaleWidth, height - scaleHeight, scaleWidth, scaleHeight)
  place(Gesture(chrome, "ResizeHandle_Bottom"), corner, height - edge, width - 2 * corner - scaleWidth, edge)
  local host = widget.QAGMCompactContentHost
  if host and host.Slot and "function" == type(host.Slot.SetPadding) then
    host.Slot:SetPadding(Chrome.Margin(math.max(24, visualEdge), 12, math.max(24, visualEdge), math.max(24, visualCorner, visualScaleSize)))
  end
end

return WindowChrome
