local UIUtil = {}

function UIUtil.AppendErrorCode(content, errorCode)
  if nil == errorCode then
    return content
  end
  local errorText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010000202), tostring(errorCode))
  return content .. "\n" .. errorText
end

function UIUtil.AddFullChildToCanvas(NewChild, CanvasParent)
  if nil ~= CanvasParent and nil ~= NewChild then
    local CanvasSlot = CanvasParent:AddChild(NewChild)
    local anchor = UE.FAnchors()
    anchor.Minimum = UE.FVector2D(0, 0)
    anchor.Maximum = UE.FVector2D(1, 1)
    CanvasSlot:SetAnchors(anchor)
    CanvasSlot:SetOffsets(UE.FMargin(0, 0, 0, 0))
  end
end

function UIUtil.AddChildToPanel(TargetPanelWidget, ParentWidget, ParentControllerID, NewChildWidget, NewChildControllerID, bSetLayout, bNotify)
  if ParentWidget and TargetPanelWidget and NewChildWidget then
    if TargetPanelWidget.AddChild == nil then
      _SP.Logger.LogError("UIUtil.AddChildToPanel TargetPanelWidget is not a panel widget, please check it.")
      return nil
    end
    local CanvasSlot = TargetPanelWidget:AddChild(NewChildWidget)
    if bSetLayout then
      local Anchor = UE.FAnchors()
      Anchor.Minimum = UE.FVector2D(0, 0)
      Anchor.Maximum = UE.FVector2D(1, 1)
      CanvasSlot:SetAnchors(Anchor)
      CanvasSlot:SetOffsets(UE.FMargin(0, 0, 0, 0))
    end
    if true == bNotify or nil == bNotify then
      _SP.UIManager:NotifyAddChildToPanel(TargetPanelWidget, ParentWidget, ParentControllerID, NewChildWidget, NewChildControllerID)
    end
    return CanvasSlot
  end
  return nil
end

function UIUtil.RemoveChildFromPanel(TargetPanelWidget, ChildWidget, ChildControllerID)
  if nil == TargetPanelWidget or nil == ChildWidget then
    return
  end
  if nil == TargetPanelWidget.RemoveChild then
    _SP.Logger.LogError("UIUtil.RemoveChildFromPanel TargetPanelWidget is not a panel widget, please check it.")
    return
  end
  local ret = TargetPanelWidget:RemoveChild(ChildWidget)
  _SP.UIManager:NotifyRemoveChildFromPanel(ChildControllerID)
  return ret
end

function UIUtil.RemoveChildAtFromPanel(TargetPanelWidget, ChildIndex, ChildControllerID)
  if nil == TargetPanelWidget or nil == ChildIndex then
    return
  end
  if nil == TargetPanelWidget.RemoveChildAt then
    _SP.Logger.LogError("UIUtil.RemoveChildAtFromPanel TargetPanelWidget is not a panel widget, please check it.")
    return
  end
  local ret = TargetPanelWidget:RemoveChildAt(ChildIndex)
  _SP.UIManager:NotifyRemoveChildFromPanel(ChildControllerID)
  return ret
end

function UIUtil.HexToFLinearColor(hex)
  if nil == hex then
    return
  end
  local hex = hex:gsub("#", "")
  local r = tonumber("0x" .. hex:sub(1, 2)) / 255
  local g = tonumber("0x" .. hex:sub(3, 4)) / 255
  local b = tonumber("0x" .. hex:sub(5, 6)) / 255
  local tempA = hex:sub(7, 8)
  if not tempA or "" == tempA then
    tempA = "FF"
  end
  local a = tonumber("0x" .. tempA) / 255
  local LinearColor = UE.FLinearColor(r, g, b, a)
  return LinearColor
end

function UIUtil.HexToFColor(hex)
  if nil == hex then
    return
  end
  local hex = hex:gsub("#", "")
  local r = tonumber("0x" .. hex:sub(1, 2))
  local g = tonumber("0x" .. hex:sub(3, 4))
  local b = tonumber("0x" .. hex:sub(5, 6))
  local tempA = hex:sub(7, 8)
  if not tempA or "" == tempA then
    tempA = "FF"
  end
  local a = tonumber("0x" .. tempA)
  local LinearColor = UE.FColor(r, g, b, a)
  return LinearColor
end

function UIUtil.InitSlider(Slider, MaxValue, MinValue, Step)
  if not Slider then
    return
  end
  Slider:SetMaxValue(MaxValue)
  Slider:SetMinValue(MinValue)
  Slider:SetStepSize(Step)
end

function UIUtil.ChangeSliderValue(Slider, ChangeValue)
  if not Slider then
    return
  end
  local MaxValue = Slider.MaxValue
  local MinValue = Slider.MinValue
  if ChangeValue < MinValue then
    ChangeValue = MinValue
  elseif MaxValue < ChangeValue then
    ChangeValue = MaxValue
  end
  Slider:SetValue(ChangeValue)
  return ChangeValue
end

function UIUtil.ChangeSliderValueWithoutNotifyChange(Slider, ChangeValue)
  if not Slider then
    return
  end
  local MaxValue = Slider.MaxValue
  local MinValue = Slider.MinValue
  if ChangeValue < MinValue then
    ChangeValue = MinValue
  elseif MaxValue < ChangeValue then
    ChangeValue = MaxValue
  end
  Slider:SetValueWithoutNotifyChange(ChangeValue)
  return ChangeValue
end

function UIUtil.UpdateSliderByStep(Slider, LastValue)
  if not Slider then
    return LastValue
  end
  local curValue = Slider:GetValue()
  local step = Slider.StepSize
  local changeValue = LastValue - curValue
  local changestep = math.abs(changeValue) / step
  local valueA, valueB = math.modf(changestep)
  if valueB > 0.5 then
    valueA = valueA + 1
  end
  changestep = step * valueA
  if changeValue > 0 then
    return _SP.UIUtil.ChangeSliderValue(Slider, LastValue - changestep)
  elseif changeValue < 0 then
    return _SP.UIUtil.ChangeSliderValue(Slider, LastValue + changestep)
  end
  return LastValue
end

function UIUtil.SPScrollBoxNavigationHappened(ScrollBox, AxisValue)
  if not ScrollBox then
    return
  end
  local bScrollAxisUp = false
  if ScrollBox.Orientation == UE.EOrientation.Orient_Horizontal then
    if AxisValue.X < 0 then
      bScrollAxisUp = true
    end
  elseif AxisValue.Y > 0 then
    bScrollAxisUp = true
  end
  local curScrollOffset = ScrollBox:GetSPScrollOffset()
  local maxScrollOffset = ScrollBox:GetSPScrollOffsetOfEnd()
  local TargetScrollOffset = 0
  if bScrollAxisUp then
    TargetScrollOffset = math.max(curScrollOffset - math.max(maxScrollOffset * 0.05, 32), 0)
  else
    TargetScrollOffset = math.min(curScrollOffset + math.max(maxScrollOffset * 0.05, 32), maxScrollOffset)
  end
  ScrollBox:SetSPScrollOffset(TargetScrollOffset)
end

function UIUtil.ScrollBoxNavigationHappened(ScrollBox, AxisValue)
  if not ScrollBox then
    return
  end
  local bScrollAxisUp = false
  if ScrollBox.Orientation == UE.EOrientation.Orient_Horizontal then
    if AxisValue.X < 0 then
      bScrollAxisUp = true
    end
  elseif AxisValue.Y > 0 then
    bScrollAxisUp = true
  end
  local curScrollOffset = ScrollBox:GetScrollOffset()
  local maxScrollOffset = ScrollBox:GetScrollOffsetOfEnd()
  local TargetScrollOffset = 0
  if bScrollAxisUp then
    TargetScrollOffset = math.max(curScrollOffset - math.max(maxScrollOffset * 0.05, 32), 0)
  else
    TargetScrollOffset = math.min(curScrollOffset + math.max(maxScrollOffset * 0.05, 32), maxScrollOffset)
  end
  ScrollBox:SetScrollOffset(TargetScrollOffset)
end

function UIUtil.FormatAnnotation_PopupLink(sourceText)
  if nil == sourceText then
    return
  end
  local popTipsList = {}
  local annotation_ids = {}
  for id in string.gmatch(sourceText, "<popuplink id=\"(%d+)\">") do
    table.insert(annotation_ids, tonumber(id))
  end
  for plink_Idx, plink_Id in ipairs(annotation_ids) do
    local annotationConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Annotation, plink_Id)
    if nil ~= annotationConfig then
      local descText = _SP.MultiLanguageManager:GetLanguageTransData(annotationConfig.Desc)
      if annotationConfig.DescValue and #annotationConfig.DescValue > 0 then
        descText = _SP.LocalizeUtil.FormatText(descText, table.unpack(annotationConfig.DescValue))
      end
      local itemIconInfo
      if annotationConfig.ItemID then
        itemIconInfo = {
          ItemType = annotationConfig.ItemType,
          ItemID = annotationConfig.ItemID
        }
      end
      local tipData = {
        ShowStyle = 0,
        ItemInfo = itemIconInfo,
        MainTitle = _SP.MultiLanguageManager:TryGetLocalizedText(annotationConfig.Name),
        Content = descText
      }
      popTipsList[plink_Idx] = tipData
    end
  end
  if #popTipsList > 0 then
    local result = string.gsub(sourceText, "<popuplink id=\"%d+\">", "<popuplink>")
    return _SP.RichTextUtil:MakePopupLinkContent(result, popTipsList)
  else
    return sourceText
  end
end

function UIUtil.GetDynamicNameMaskUnlocked(TransID)
  local SM_Common_TextMask = _SP.ModuleManager:GetSubModule("TextMask")
  if not SM_Common_TextMask then
    _SP.Logger.LogError("UIUtil.GetDynamicNameMaskUnlocked SM_Common_TextMask is nil pls check")
    return
  end
  local bHasTextMaskTag, _, bIsUnmasked, _, UnlockConditionTableKey, MaskID = SM_Common_TextMask:GetTextMaskInfoByTransID(TransID)
  return bHasTextMaskTag, bIsUnmasked, UnlockConditionTableKey, MaskID
end

function UIUtil.GetDynamicNameMaskContent(TransID)
  local MaskID = UIUtil.GetTextMaskID(TransID)
  if not MaskID then
    _SP.Logger.LogError("UIUtil.GetDynamicNameMaskContent MaskID is nil pls check TransID:%s", tostring(TransID))
    return
  end
  local SM_Common_TextMask = _SP.ModuleManager:GetSubModule("TextMask")
  if not SM_Common_TextMask then
    _SP.Logger.LogError("UIUtil.GetDynamicNameMaskContent SM_Common_TextMask is nil pls check")
    return
  end
  return SM_Common_TextMask:GetTextMaskTransID(MaskID)
end

function UIUtil.GetTextMaskID(TransID)
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(TransID, true)
  if not Text then
    _SP.Logger.LogWarn("UIUtil:GetTextMaskID Text is nil TransID:%s", tostring(TransID))
    return
  end
  local MaskID = string.match(Text, "<TextMask MaskID=\"([^\"]+)\">")
  if not MaskID then
    _SP.Logger.LogWarn("UIUtil:GetTextMaskID MaskID is nil TransID:%s", tostring(TransID))
    return
  end
  local NumericMaskID = tonumber(MaskID)
  return NumericMaskID
end

function UIUtil.GetStaticNameMaskText(RichTextBlock, TransID, bForceUseLight)
  local SM_Common_TextMask = _SP.ModuleManager:GetSubModule("TextMask")
  if not SM_Common_TextMask then
    _SP.Logger.LogError("UIUtil.GetStaticNameMaskText SM_Common_TextMask is nil pls check")
    return
  end
  local bHasTextMaskTag, bHasImageTag, bIsUnmasked, CurrentTransID = SM_Common_TextMask:GetTextMaskInfoByTransID(TransID)
  if not bHasTextMaskTag and not bHasImageTag then
    return false, TransID
  end
  local CheckText = UIUtil.GetLocalizedTextMaskTextByID(TransID)
  if not bHasImageTag and CurrentTransID then
    _, bHasImageTag = SM_Common_TextMask:GetTextMaskInfoByTransID(CurrentTransID)
  end
  if bHasImageTag then
    local TextMarks = {
      Dark = "Dark_Static",
      Light = "Light_Static"
    }
    if nil ~= bForceUseLight then
      if bForceUseLight then
        CheckText = string.gsub(CheckText, TextMarks.Dark, TextMarks.Light)
      else
        CheckText = string.gsub(CheckText, TextMarks.Light, TextMarks.Dark)
      end
    elseif RichTextBlock then
      if RichTextBlock.bUseLightVariant then
        CheckText = string.gsub(CheckText, TextMarks.Dark, TextMarks.Light)
      else
        CheckText = string.gsub(CheckText, TextMarks.Light, TextMarks.Dark)
      end
    end
  end
  return true, CheckText
end

function UIUtil.GetLocalizedTextMaskTextByID(TransID)
  if not TransID then
    _SP.Logger.LogError("UIUtil.GetLocalizedTextMaskTextByID is nil pls check", tostring(TransID))
    return
  end
  return _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TransID))
end

UIUtil.ButtonClickToleranceRatio = 0.008
UIUtil.ButtonClickToleranceMinPixels = 8
UIUtil.ButtonClickToleranceMaxPixels = 28
UIUtil.ButtonClickToleranceMinShortSide = 1440

local function GetSlateCursorPos()
  return UE.UWidgetLayoutLibrary.GetMousePositionOnPlatform()
end

local function IsDesktopPlatform()
  local PlatformName = UE.UGameplayStatics.GetPlatformName()
  return "Windows" == PlatformName or "Linux" == PlatformName or "Mac" == PlatformName
end

local function GetViewportSizeSafe(WorldContext)
  local ViewportWidth, ViewportHeight
  pcall(function()
    local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(WorldContext)
    ViewportWidth = ViewportSize.X
    ViewportHeight = ViewportSize.Y
  end)
  if nil == ViewportWidth or nil == ViewportHeight then
    return nil
  end
  return ViewportWidth, ViewportHeight
end

local function IsHighResolution(WorldContext)
  local ViewportWidth, ViewportHeight = GetViewportSizeSafe(WorldContext)
  if nil == ViewportWidth then
    return false
  end
  return math.min(ViewportWidth, ViewportHeight) >= UIUtil.ButtonClickToleranceMinShortSide
end

function UIUtil.GetButtonClickTolerancePixels(WorldContext)
  local ViewportWidth, ViewportHeight = GetViewportSizeSafe(WorldContext)
  if nil == ViewportWidth then
    return UIUtil.ButtonClickToleranceMinPixels
  end
  local ShortSide = math.min(ViewportWidth, ViewportHeight)
  local Pixels = ShortSide * UIUtil.ButtonClickToleranceRatio
  if Pixels < UIUtil.ButtonClickToleranceMinPixels then
    return UIUtil.ButtonClickToleranceMinPixels
  end
  if Pixels > UIUtil.ButtonClickToleranceMaxPixels then
    return UIUtil.ButtonClickToleranceMaxPixels
  end
  return Pixels
end

local function IsLeftClickDragScrollingEnabled(ScrollList)
  if nil == ScrollList then
    return false
  end
  local bEnabled = true
  pcall(function()
    local Value = ScrollList.bEnableLeftClickScrolling
    if type(Value) == "boolean" then
      bEnabled = Value
    end
  end)
  return bEnabled
end

local function GetNowSeconds(WorldContext)
  local Value = UE.UGameplayStatics.GetRealTimeSeconds(WorldContext)
  if type(Value) ~= "number" or Value <= 0 then
    return os.clock()
  end
  return Value
end

function UIUtil.BindButtonClickWithTolerance(Button, LuaObject, Callback, Tolerance, ScrollList, ...)
  if nil == Button or type(LuaObject) ~= "table" or type(Callback) ~= "function" then
    _SP.Logger.LogError("UIUtil.BindButtonClickWithTolerance: invalid arguments")
    return nil
  end
  local Handle = {Button = Button}
  local BoundArgs = table.pack(...)
  local State = {
    PressPos = nil,
    Pending = false,
    LastFireClock = -1.0
  }
  Handle.ClickId = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnClicked, LuaObject, function(Obj, DelegateId)
    State.Pending = false
    State.PressPos = nil
    if GetNowSeconds(Button) - State.LastFireClock < 0.15 then
      return
    end
    Callback(LuaObject, DelegateId, table.unpack(BoundArgs, 1, BoundArgs.n))
  end)
  if IsLeftClickDragScrollingEnabled(ScrollList) then
    return Handle
  end
  if not (IsDesktopPlatform() and IsHighResolution(Button)) or Button.OnPressed == nil or nil == Button.OnReleased then
    return Handle
  end
  local HasListUpEvent = nil ~= ScrollList and nil ~= ScrollList.BP_OnMouseButtonDownOrUp
  local TolerancePx = Tolerance or UIUtil.GetButtonClickTolerancePixels(Button)
  local ToleranceSq = TolerancePx * TolerancePx
  
  local function IsWithinTolerance(FromPos, NowPos)
    local DeltaX = NowPos.X - FromPos.X
    local DeltaY = NowPos.Y - FromPos.Y
    return DeltaX * DeltaX + DeltaY * DeltaY <= ToleranceSq
  end
  
  Handle.PressId = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnPressed, LuaObject, function()
    State.PressPos = GetSlateCursorPos()
    State.Pending = false
  end)
  Handle.ReleaseId = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnReleased, LuaObject, function(Obj, DelegateId)
    local FromPos = State.PressPos
    if nil == FromPos then
      State.Pending = false
      return
    end
    if not IsWithinTolerance(FromPos, GetSlateCursorPos()) then
      State.Pending = false
      State.PressPos = nil
      return
    end
    if HasListUpEvent then
      State.Pending = true
      return
    end
    State.PressPos = nil
    State.LastFireClock = GetNowSeconds(Button)
    Callback(LuaObject, DelegateId, table.unpack(BoundArgs, 1, BoundArgs.n))
  end)
  if not HasListUpEvent then
    return Handle
  end
  Handle.ListUpId = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(ScrollList.BP_OnMouseButtonDownOrUp, LuaObject, function(Obj, DelegateId, MouseState)
    if 0 ~= MouseState or not State.Pending then
      return
    end
    State.Pending = false
    local FromPos = State.PressPos
    State.PressPos = nil
    if nil == FromPos then
      return
    end
    if IsWithinTolerance(FromPos, GetSlateCursorPos()) then
      State.LastFireClock = GetNowSeconds(Button)
      Callback(LuaObject, DelegateId, table.unpack(BoundArgs, 1, BoundArgs.n))
    end
  end)
  return Handle
end

function UIUtil.UnbindButtonClickWithTolerance(Handle)
  if nil == Handle then
    return
  end
  if type(Handle) == "number" then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    return
  end
  if type(Handle) ~= "table" then
    return
  end
  for _, Key in ipairs({
    "ClickId",
    "PressId",
    "ReleaseId",
    "ListUpId"
  }) do
    local Id = Handle[Key]
    if nil ~= Id then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Id)
      Handle[Key] = nil
    end
  end
end

return UIUtil
