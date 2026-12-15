local c_UMG_GuideUI_Highlight_Slot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ArrowDirEnum = _SP.DataManager.DataEnumTypeConfig.HighlightArrowDirection
local ArrowAlignEnum = _SP.DataManager.DataEnumTypeConfig.HighlightArrowAlignment
local HighlightBoxTypeEnum = _SP.DataManager.DataEnumTypeConfig.HighlightBoxType
c_UMG_GuideUI_Highlight_Slot.DefaultArrowWidth = 25
c_UMG_GuideUI_Highlight_Slot.DefaultArrowHeight = 45

function c_UMG_GuideUI_Highlight_Slot:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SizeBox_GuideUI_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_GuideUI_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SizeBox_GuideUI_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Motion_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_GuideUI_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  local InputBindingList = {
    {
      LogicKey = "LK_Gamepad_A",
      TriggerType = UE.ESPUIInputTriggerType.Click
    }
  }
  _SP.UIManager:RegisterUIInputBindingList(self.ControllerID, InputBindingList, false)
  self.UISystem = self:GetSubModuleSystem("UISystem")
  if not self.UISystem then
    _SP.Logger.LogWarn("c_UMG_GuideUI_Highlight_Slot:OnInitialize() UISystem is nil")
    return
  end
  self:ResetParam()
  self.CanvasSlot_Box = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.SizeBox_GuideUI)
  self.CanvasSlot_Desc = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.NamedSlot_Desc)
  self.OnCoreTickHandle = self.UISystem.OnCoreTickMultiDelegate:Register(self, self.OnCoreTick)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnDeviceChanged)
  self.HighlightLoopTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.HighlightLoopTimer:Bind(self, self.PlayHighlightLoopAnim)
end

function c_UMG_GuideUI_Highlight_Slot:OnUnInitialize()
  if self.HighlightLoopTimer then
    self.HighlightLoopTimer:UnBind()
    self.HighlightLoopTimer = nil
  end
  if self.OnCoreTickHandle then
    self.UISystem.OnCoreTickMultiDelegate:UnRegister(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
end

function c_UMG_GuideUI_Highlight_Slot:OnHidden()
  self:ResetParam()
  self.HighlightLoopTimer:Reset()
  self.WidgetBP:StopAllAnimations()
  self.ViewModel:CloseWidget("UMG_GuideUI_HighlightDesc")
end

function c_UMG_GuideUI_Highlight_Slot:GetWidgetAnimationConfig(WidgetBP)
  local Config = c_UMG_GuideUI_Highlight_Slot.Super.GetWidgetAnimationConfig(self, WidgetBP)
  if not self.bShown then
    Config.bAutoPlayCommonIn = false
    Config.bAutoPlayCommonLoop = false
  end
  return Config
end

function c_UMG_GuideUI_Highlight_Slot:ResetParam()
  self._widget_finder = nil
  self.bCoreTick = false
  self.bShown = false
  self.WidgetBinding.SizeBox_GuideUI_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP.Btn_HighLight:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  self.ShowMotion = false
  self.NeedShowDragWidget = false
  self.WidgetHoleNeedUpdate = false
  self.HighlitMaskWidgetCache = false
  self._target_clicked = nil
  self._click_param_bound = nil
  self.MainHighlightWidget = nil
  self._guide_dispatcher = nil
  self.HighlightOverlayWidget = nil
  self._overlay_resolved = false
end

function c_UMG_GuideUI_Highlight_Slot:OnCoreTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  self.HighlightLoopTimer:TickEvent(DeltaTime)
  if not self.MainHighlightWidget then
    self:RefreshTargetWidget()
  end
  local bLayoutReady = self:UpdateBoxLayout()
  if not self.bShown then
    if not bLayoutReady then
      return
    end
    self:ShowHighlightBox()
  end
  self:_TryBindCardDragTarget()
  self:_TryBindDragWidgetTarget()
  self:_TryBindClickParamTarget()
  self:ProcessMaskHole()
  if self.HighlitMaskWidgetCache then
    self.HighlitMaskWidgetCache:RefreshHoles()
  end
  _SP.UIManager:SetNextNavigationTo(self.WidgetBP)
end

function c_UMG_GuideUI_Highlight_Slot:ProcessMaskHole()
  if not self.WidgetHoleNeedUpdate or not self.HighlitMaskWidgetCache then
    return
  end
  if self.HighlightBoxType == HighlightBoxTypeEnum.Frame then
    self.HighlitMaskWidgetCache:AddHole(self.WidgetBP.Btn_HighLight, UE.EMultiHoleMaskShape.Rectangle)
  elseif self.HighlightBoxType == HighlightBoxTypeEnum.Circle then
    self.HighlitMaskWidgetCache:AddHole(self.WidgetBP.Btn_HighLight, UE.EMultiHoleMaskShape.Circle)
  end
  self.WidgetHoleNeedUpdate = false
end

function c_UMG_GuideUI_Highlight_Slot:OnDeviceChanged(Device)
  local TargetVisibility = UE.ESlateVisibility.Collapsed
  if self.ShowMotion and 2 ~= Device then
    TargetVisibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self.WidgetBinding.CanvasPanel_Motion_Visibility = TargetVisibility
end

function c_UMG_GuideUI_Highlight_Slot:PlayHighlightLoopAnim()
  if self.HighlightBoxType == HighlightBoxTypeEnum.Frame then
    self.WidgetBP.Box:PlayAnimation(self.WidgetBP.Box.Common_Loop, 0, 0)
  elseif self.HighlightBoxType == HighlightBoxTypeEnum.Circle then
    self.WidgetBP.Circle:PlayAnimation(self.WidgetBP.Circle.Common_Loop, 0, 0)
  end
end

function c_UMG_GuideUI_Highlight_Slot:StartHighlightLoopTimer()
  if self.HighlightBoxType == HighlightBoxTypeEnum.Frame then
    self.HighlightLoopTimer:Start(false, self.WidgetBP.Box.Common_In:GetEndTime())
  elseif self.HighlightBoxType == HighlightBoxTypeEnum.Circle then
    self.HighlightLoopTimer:Start(false, self.WidgetBP.Circle.Common_In:GetEndTime())
  end
end

function c_UMG_GuideUI_Highlight_Slot:UpdateHighLightInfo(GuideInfo, Index, widget_finder, bNeedHole, Img_MultiHoleMask, guide_dispatcher)
  if not GuideInfo then
    return
  end
  if self.WidgetBP and self.WidgetBP.Btn_HighLight then
    self.WidgetBP.Btn_HighLight:UnBindWidget()
  end
  self._target_clicked = nil
  self._click_param_bound = nil
  self.GuideInfo = GuideInfo
  self._widget_finder = widget_finder
  self._guide_dispatcher = guide_dispatcher
  self.BoxIndex = Index
  self.MainHighlightWidget = nil
  self.HighlightOverlayWidget = nil
  self._overlay_resolved = false
  self.HighlightWidgetType = GuideInfo.HighlightWidgetType
  self.HLWidgetName = GuideInfo.HighLightWidget[Index]
  self:_UpdateHighlightButtonVisibility()
  self:_SetupBoxShape()
  self:_SetupMotion()
  self:OnDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:RefreshTargetWidget()
  self.WidgetHoleNeedUpdate = bNeedHole
  self.HighlitMaskWidgetCache = Img_MultiHoleMask
  self.bCoreTick = true
  if self:UpdateBoxLayout() then
    self:ShowHighlightBox()
  end
end

function c_UMG_GuideUI_Highlight_Slot:_CreateDescWidget(guide_dispatcher)
  local GuideInfo = self.GuideInfo
  if 1 ~= self.BoxIndex or GuideInfo.TextFrameAlignment ~= nil or GuideInfo.TextFrameType ~= _SP.DataManager.DataEnumTypeConfig.GuideTextFrameType.Normal then
    return
  end
  local HighlightDesc_BP = self.ViewModel:GetWidgetBlueprintObject("UMG_GuideUI_HighlightDesc")
  if HighlightDesc_BP then
    self.WidgetBP.NamedSlot_Desc:AddChild(HighlightDesc_BP)
  end
  self.HighlightDesc_Lua = self.ViewModel:GetWidgetLuaObject("UMG_GuideUI_HighlightDesc")
  self.HighlightDesc_Lua:SetGuideInfo(self.GuideInfo, true, guide_dispatcher)
end

function c_UMG_GuideUI_Highlight_Slot:_SetupBoxShape()
  if self.GuideInfo.HighlightBoxType and self.BoxIndex then
    self.HighlightBoxType = self.GuideInfo.HighlightBoxType[self.BoxIndex]
  else
    self.HighlightBoxType = nil
  end
  if self.HighlightBoxType == HighlightBoxTypeEnum.Frame then
    self.WidgetBinding.Switcher_GuideUI_ActiveWidgetIndex = 0
  elseif self.HighlightBoxType == HighlightBoxTypeEnum.Circle then
    self.WidgetBinding.Switcher_GuideUI_ActiveWidgetIndex = 1
  else
    self.WidgetBinding.Switcher_GuideUI_ActiveWidgetIndex = 2
  end
end

function c_UMG_GuideUI_Highlight_Slot:_SetupMotion()
  local MotionType = self.GuideInfo.MotionType
  if nil == MotionType or MotionType == _SP.DataManager.DataEnumTypeConfig.EMotionType.None then
    self.ShowMotion = false
  elseif MotionType == _SP.DataManager.DataEnumTypeConfig.EMotionType.Gesture and 1 == self.BoxIndex then
    self.ShowMotion = true
    local MotionFlipValue = self.GuideInfo.MotionFlip and -1 or 1
    local MotionOffsetX = self.GuideInfo.MotionOffsetX or 0
    local MotionOffsetY = self.GuideInfo.MotionOffsetY or 0
    self.WidgetBP.CanvasPanel_Motion:SetRenderTranslation(UE.FVector2D(MotionOffsetX, MotionOffsetY))
    local MotionScaleValue = (self.GuideInfo.MotionScale or 10000) / 10000
    self.WidgetBP.CanvasPanel_Motion:SetRenderScale(UE.FVector2D(MotionScaleValue * MotionFlipValue, MotionScaleValue))
    self.WidgetBP.GuideUI_Gesture:PlayAnimation(self.WidgetBP.GuideUI_Gesture.Common_Loop, 0, 0)
  elseif MotionType == _SP.DataManager.DataEnumTypeConfig.EMotionType.DragWidget and 2 == self.BoxIndex then
    self.NeedShowDragWidget = true
  end
end

function c_UMG_GuideUI_Highlight_Slot:RefreshTargetWidget()
  if self.MainHighlightWidget then
    return
  end
  if not self._widget_finder then
    return
  end
  local GuideInfo = self.GuideInfo
  local EWidgetFindTypeEnum = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType
  local FindType = GuideInfo.HighlightWidgetFindType and GuideInfo.HighlightWidgetFindType[self.BoxIndex] or EWidgetFindTypeEnum.Default
  self.MainHighlightWidget = self._widget_finder:FindWidgetByAreaType(GuideInfo.UMG_Widget, self.HLWidgetName, FindType)
  if self.MainHighlightWidget then
    self:_ResolveHighlightOverlay()
  end
  self:SetupHighlightClickBinding()
end

function c_UMG_GuideUI_Highlight_Slot:_ResolveHighlightOverlay()
end

function c_UMG_GuideUI_Highlight_Slot:_TryBindCardDragTarget()
  if not (self._guide_dispatcher and self._widget_finder and self.WidgetBP) or not self.WidgetBP.Btn_HighLight then
    return
  end
  local HasCardDrag, CardDragParam = self._guide_dispatcher:GetCurrentStepTriggerInfo(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.CardDrag)
  if not HasCardDrag then
    return
  end
  local Btn = self.WidgetBP.Btn_HighLight
  if Btn.TargetType == UE.EButtonImitatorTargetType.Card then
    return
  end
  local _, _, _, TargetWidget = self._widget_finder:ResolveCardDragParam(CardDragParam)
  if not TargetWidget then
    return
  end
  Btn:SetTargetWidgetByType(TargetWidget, UE.EButtonImitatorTargetType.Card, false)
end

function c_UMG_GuideUI_Highlight_Slot:_TryBindDragWidgetTarget()
  if not (self._guide_dispatcher and self._widget_finder and self.WidgetBP) or not self.WidgetBP.Btn_HighLight then
    return
  end
  local HasDragWidget, DragWidgetParam = self._guide_dispatcher:GetCurrentStepTriggerInfo(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.DragWidget)
  if not HasDragWidget then
    return
  end
  local Btn = self.WidgetBP.Btn_HighLight
  if Btn.TargetType == UE.EButtonImitatorTargetType.DragWidget then
    return
  end
  local SourceWidget, ReceiverWidget = self._widget_finder:ResolveDragWidgetParam(DragWidgetParam)
  local TargetWidget
  if 1 == self.BoxIndex then
    TargetWidget = SourceWidget
  elseif 2 == self.BoxIndex then
    TargetWidget = ReceiverWidget
  end
  if not TargetWidget then
    return
  end
  Btn:SetTargetWidgetByType(TargetWidget, UE.EButtonImitatorTargetType.DragWidget, false)
end

function c_UMG_GuideUI_Highlight_Slot:_TryBindClickParamTarget()
  if not (1 == self.BoxIndex and self._widget_finder and self.UISystem) or not self.WidgetBP then
    return false
  end
  local Btn = self.WidgetBP.Btn_HighLight
  if not Btn then
    return false
  end
  local TriggerEnum = _SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger
  if self._guide_dispatcher and (self._guide_dispatcher:GetCurrentStepTriggerInfo(TriggerEnum.CardDrag) or self._guide_dispatcher:GetCurrentStepTriggerInfo(TriggerEnum.DragWidget)) then
    return false
  end
  local Param = self.UISystem:GetStepClickWidgetParam()
  if not Param then
    return false
  end
  if self._click_param_bound == Param then
    return true
  end
  local FindTypes = self.GuideInfo and self.GuideInfo.HighlightWidgetFindType
  local DefaultFindType = FindTypes and FindTypes[self.BoxIndex] or _SP.DataManager.DataEnumTypeConfig.EWidgetFindType.Default
  local TargetWidget = self._widget_finder:ResolveClickWidgetParam(Param, self.GuideInfo and self.GuideInfo.UMG_Widget, DefaultFindType)
  if not TargetWidget then
    return false
  end
  self._click_param_bound = Param
  Btn:SetTargetWidget(TargetWidget, false)
  _SP.Logger.LogWithGFrameNumber("[Guide] Highlight_Slot: click target from param, param=%q", tostring(Param))
  return true
end

function c_UMG_GuideUI_Highlight_Slot:_UpdateHighlightButtonVisibility()
  if not (self.WidgetBP and self.WidgetBP.Btn_HighLight) or not self.GuideInfo then
    return
  end
  if not (not self._target_clicked and self.UISystem) or not self._guide_dispatcher then
    self.WidgetBP.Btn_HighLight:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    return
  end
  local TriggerEnum = _SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger
  if self.UISystem:HasStepClickTrigger() or self._guide_dispatcher:GetCurrentStepTriggerInfo(TriggerEnum.CardDrag) or self._guide_dispatcher:GetCurrentStepTriggerInfo(TriggerEnum.DragWidget) or 1 == self.GuideInfo.CoverType then
    self.WidgetBP.Btn_HighLight:SetVisibility(UE.ESlateVisibility.Visible)
  else
    self.WidgetBP.Btn_HighLight:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  end
end

function c_UMG_GuideUI_Highlight_Slot:SetupHighlightClickBinding()
  if not self.UISystem or not self.MainHighlightWidget then
    return
  end
  local HasCardDrag = self._guide_dispatcher and self._guide_dispatcher:GetCurrentStepTriggerInfo(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.CardDrag)
  if HasCardDrag then
    self:_TryBindCardDragTarget()
    return
  end
  local HasDragWidget = self._guide_dispatcher and self._guide_dispatcher:GetCurrentStepTriggerInfo(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.DragWidget)
  if HasDragWidget then
    self:_TryBindDragWidgetTarget()
    return
  end
  if self.UISystem:IsStepClickAnyHighlightArea() or self.UISystem:IsStepClickAnySimulateButtons() then
    self.WidgetBP.Btn_HighLight:UnBindWidget()
  elseif self.UISystem:IsStepClickAnywhere() then
  elseif not self:_TryBindClickParamTarget() then
    self.WidgetBP.Btn_HighLight:SetTargetWidget(self.MainHighlightWidget, false)
  end
end

function c_UMG_GuideUI_Highlight_Slot:ShowHighlightBox()
  if self.bShown then
    return
  end
  self.bShown = true
  self.WidgetBinding.SizeBox_GuideUI_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:PlayCommonStateAnimation("Common_In")
  if self.WidgetBP.FlushAnimations then
    self.WidgetBP:FlushAnimations()
  end
  self:StartHighlightLoopTimer()
  self:_CreateDescWidget(self._guide_dispatcher)
end

function c_UMG_GuideUI_Highlight_Slot:UpdateBoxSize()
  if not self.MainHighlightWidget then
    return false
  end
  local HighlightWidgetTypeEnum = _SP.DataManager.DataEnumTypeConfig.HighlightWidgetType
  local WidgetSize = _SP.BaseType.FVector2D:new(0, 0)
  self.HighlightBeginPos = _SP.BaseType.FVector2D:new(0, 0)
  local bRectReady = true
  if self.HighlightWidgetType == HighlightWidgetTypeEnum.Amount then
    bRectReady = false
    local MinX, MaxX, MinY, MaxY
    local UMG_Widgets = self.GuideInfo.UMG_Widget
    local HLWidgetNameList = self.GuideInfo.HighLightWidget
    local HighlightWidgetFindType = self.GuideInfo.HighlightWidgetFindType
    local EWidgetFindTypeEnum = _SP.DataManager.DataEnumTypeConfig.EWidgetFindType
    for i, HLWidgetName in ipairs(HLWidgetNameList) do
      local FindType = HighlightWidgetFindType and HighlightWidgetFindType[i] or EWidgetFindTypeEnum.Default
      local HighlightWidget = self._widget_finder and self._widget_finder:FindWidgetByAreaType(UMG_Widgets, HLWidgetName, FindType) or nil
      if HighlightWidget then
        local Ret, ScreenStartPos, ScreenEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(HighlightWidget)
        if Ret then
          if not MinX then
            MinX, MaxX, MinY, MaxY = ScreenStartPos.X, ScreenEndPos.X, ScreenStartPos.Y, ScreenEndPos.Y
          else
            MinX = math.min(MinX, ScreenStartPos.X)
            MaxX = math.max(MaxX, ScreenEndPos.X)
            MinY = math.min(MinY, ScreenStartPos.Y)
            MaxY = math.max(MaxY, ScreenEndPos.Y)
          end
        end
      end
    end
    if MinX then
      bRectReady = true
      WidgetSize = _SP.BaseType.FVector2D:new(MaxX - MinX, MaxY - MinY)
      self.HighlightBeginPos = _SP.BaseType.FVector2D:new(MinX, MinY)
    end
  elseif self.HighlightWidgetType == HighlightWidgetTypeEnum.Single then
    bRectReady = false
    local RectWidget = self.HighlightOverlayWidget or self.MainHighlightWidget
    local Ret, ScreenStartPos, ScreenEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(RectWidget)
    if Ret then
      bRectReady = true
      local WidgetUESize = UE.UKismetMathLibrary.GetAbs2D(ScreenStartPos - ScreenEndPos)
      WidgetSize = _SP.BaseType.FVector2D:new(WidgetUESize.X, WidgetUESize.Y)
      self.HighlightBeginPos = _SP.BaseType.FVector2D:new(ScreenStartPos.X, ScreenStartPos.Y)
    end
  end
  local OffsetX = self.GuideInfo.HighLightBoxOffsetX and self.GuideInfo.HighLightBoxOffsetX[self.BoxIndex] or 0
  local OffsetY = self.GuideInfo.HighLightBoxOffsetY and self.GuideInfo.HighLightBoxOffsetY[self.BoxIndex] or 0
  self.BoxPosOffset = _SP.BaseType.FVector2D:new(OffsetX, OffsetY)
  self.BoxSize = self.BoxPosOffset * 2 + WidgetSize
  if not bRectReady then
    return false
  end
  self.WidgetBinding.SizeBox_GuideUI_WidthOverride = self.BoxSize.x
  self.WidgetBinding.SizeBox_GuideUI_HeightOverride = self.BoxSize.y
  return true
end

function c_UMG_GuideUI_Highlight_Slot:UpdateBoxLayout()
  if not self:UpdateBoxSize() then
    return false
  end
  self:UpdateHighlightAndDescPos()
  return true
end

function c_UMG_GuideUI_Highlight_Slot:GetHighLightSlotPos()
  return self.HighlightBeginPos - self.BoxPosOffset + self.BoxSize / 2
end

function c_UMG_GuideUI_Highlight_Slot:GetHighlightWidget()
  return self.MainHighlightWidget
end

function c_UMG_GuideUI_Highlight_Slot:UpdateHighlightAndDescPos()
  if not self.MainHighlightWidget then
    return
  end
  local BoxPos = self.HighlightBeginPos - self.BoxPosOffset
  self.CanvasSlot_Box:SetPosition(_SP.TypeConversion.toUEVector2D(BoxPos))
  if self.NeedShowDragWidget and 2 == self.BoxIndex then
    self.ViewModel:OpenWidget("UMG_GuideUI_Arrow")
    self.NeedShowDragWidget = false
  end
  if 1 ~= self.BoxIndex then
    return
  end
  self:CalcDescWidgetPosition(BoxPos)
end

local function CalcVerticalPos(Y, Height, Alignment)
  if Alignment == ArrowAlignEnum.Start then
    return Y + Height * 0.5 - c_UMG_GuideUI_Highlight_Slot.DefaultArrowHeight / 2, 0
  elseif Alignment == ArrowAlignEnum.End then
    return Y + Height + c_UMG_GuideUI_Highlight_Slot.DefaultArrowHeight, 1
  else
    return Y + Height * 0.5, 0.5
  end
end

local function CalcHorizontalPos(X, Width, Alignment)
  if Alignment == ArrowAlignEnum.Start then
    return X + Width * 0.5 - c_UMG_GuideUI_Highlight_Slot.DefaultArrowWidth, 0
  elseif Alignment == ArrowAlignEnum.End then
    return X + Width * 0.5 + c_UMG_GuideUI_Highlight_Slot.DefaultArrowWidth, 1
  else
    return X + Width * 0.5, 0.5
  end
end

function c_UMG_GuideUI_Highlight_Slot:CalcDescWidgetPosition(BoxPos)
  local GuideInfo = self.GuideInfo
  local ArrowOffset = GuideInfo.ArrowOffset or 0
  local ArrowDirection = GuideInfo.ArrowDirection
  local ArrowAlignment = GuideInfo.ArrowAlignment
  local Pos = UE.FVector2D(0, 0)
  local Alignment = UE.FVector2D(0.5, 0.5)
  if ArrowDirection == ArrowDirEnum.Left then
    local posY, alignY = CalcVerticalPos(BoxPos.y, self.BoxSize.y, ArrowAlignment)
    Pos = UE.FVector2D(BoxPos.x + self.BoxSize.x + ArrowOffset, posY)
    Alignment = UE.FVector2D(0, alignY)
  elseif ArrowDirection == ArrowDirEnum.Right then
    local posY, alignY = CalcVerticalPos(BoxPos.y, self.BoxSize.y, ArrowAlignment)
    Pos = UE.FVector2D(BoxPos.x - ArrowOffset, posY)
    Alignment = UE.FVector2D(1, alignY)
  elseif ArrowDirection == ArrowDirEnum.Top then
    local posX, alignX = CalcHorizontalPos(BoxPos.x, self.BoxSize.x, ArrowAlignment)
    Pos = UE.FVector2D(posX, BoxPos.y + self.BoxSize.y + ArrowOffset)
    Alignment = UE.FVector2D(alignX, 0)
  elseif ArrowDirection == ArrowDirEnum.Bottom then
    local posX, alignX = CalcHorizontalPos(BoxPos.x, self.BoxSize.x, ArrowAlignment)
    Pos = UE.FVector2D(posX, BoxPos.y - ArrowOffset)
    Alignment = UE.FVector2D(alignX, 1)
  end
  self.CanvasSlot_Desc:SetPosition(Pos)
  self.CanvasSlot_Desc:SetAlignment(Alignment)
end

function c_UMG_GuideUI_Highlight_Slot:OnHighlightAreaClicked()
  if self._target_clicked then
    return false
  end
  if self.MainHighlightWidget == nil then
    return false
  end
  if not self.WidgetBP.Btn_HighLight then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] c_UMG_GuideUI_Highlight_Slot:OnHighlightAreaClicked")
  _SP.AudioUtil.PlayAudioAt2DSync(14005)
  self.WidgetBP.Btn_HighLight:DoClicked()
  self.WidgetBP.Btn_HighLight:UnBindWidget()
  self:Btn_ClickLogin_OnButtonClicked()
  return true
end

function c_UMG_GuideUI_Highlight_Slot:Btn_ClickLogin_OnButtonClicked()
  if not self.MainHighlightWidget then
    _SP.Logger.LogWarn("[Guide] c_UMG_GuideUI_Highlight_Slot:Btn_ClickLogin_OnButtonClicked MainHighlightWidget is nil")
    return
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] c_UMG_GuideUI_Highlight_Slot:Btn_ClickLogin_OnButtonClicked")
  if self.UISystem then
    self.UISystem:BroadcastGuideHighlightAreaClicked(self.HLWidgetName)
  end
  self:_TryLockClickedTarget()
end

function c_UMG_GuideUI_Highlight_Slot:_TryLockClickedTarget()
  if self._target_clicked then
    return
  end
  if not self.UISystem or not self.UISystem:IsStepClickAllWidgets() then
    return
  end
  self._target_clicked = true
  self:_UpdateHighlightButtonVisibility()
end

function c_UMG_GuideUI_Highlight_Slot:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if self._target_clicked then
    return false
  end
  if not self.UISystem or not self.UISystem:HasStepClickTrigger() then
    return false
  end
  if UIInputEvent.NavInputKey == UE.EUINavigationInputKey.FaceButton_Bottom then
    if bIsTrigger and self:OnHighlightAreaClicked() then
      return true
    end
    return true
  end
  return false
end

return c_UMG_GuideUI_Highlight_Slot
