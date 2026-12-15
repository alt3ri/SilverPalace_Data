local c_UMG_Track_Progress_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local AlertStates = {
  Normal = "Normal",
  AlertUp = "AlertUp",
  AlertDown = "AlertDown",
  Discovered = "Discovered"
}
local AlertTransTable = {
  [AlertStates.Normal] = 1760100008,
  [AlertStates.AlertUp] = 1760100009,
  [AlertStates.AlertDown] = 1760100010,
  [AlertStates.Discovered] = 1760100011
}
local StateAnimNames = {
  [AlertStates.Normal] = "Eyes_Loop_Slow",
  [AlertStates.AlertUp] = "Eyes_Loop_Quick",
  [AlertStates.AlertDown] = "Eyes_Loop_Slow"
}
local MaxAlertValue = 1

function c_UMG_Track_Progress_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pro_Time_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Time_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.bStartAnimPlaying = true
  self.HideProgressValue = 0.02
end

function c_UMG_Track_Progress_New:OnUnInitialize()
end

function c_UMG_Track_Progress_New:OnShow()
  self.AlertState = nil
  if self.Cur_LoopAnim then
    self:StopAnimation(self.Cur_LoopAnim)
    self.Cur_LoopAnim = nil
  end
  self:StopAnimation("Discoloration_Red")
  local AnimArgs = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Alert_In",
    LuaObject = self,
    Callback = self.OnAlertInAnimFinished
  }
  self:PlayUserWidgetAnimation(AnimArgs)
  self.bStartAnimPlaying = true
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", AlertTransTable[AlertStates.Normal])
end

function c_UMG_Track_Progress_New:OnAlertInAnimFinished()
  _SP.Logger.LogError("c_UMG_Track_Progress_New:OnAlertInAnimFinished")
  self.bStartAnimPlaying = false
end

function c_UMG_Track_Progress_New:OnHidden()
  local AnimInst = self.WidgetBP.Alert_In
  if AnimInst and self.WidgetBP and self.WidgetBP.UnbindAllFromAnimationFinished then
    self.WidgetBP:UnbindAllFromAnimationFinished(AnimInst)
  end
  if self.Cur_LoopAnim then
    self:StopAnimation(self.Cur_LoopAnim)
    self.Cur_LoopAnim = nil
  end
  self:PlayAnimation("Alert_Out")
end

function c_UMG_Track_Progress_New:OnStateChanged(AlertState)
  if self.Cur_LoopAnim and StateAnimNames[AlertState] ~= self.Cur_LoopAnim then
    self:StopAnimation(self.Cur_LoopAnim)
  end
  self:StopAnimation("Discoloration_Glod")
  if StateAnimNames[AlertState] and StateAnimNames[AlertState] ~= self.Cur_LoopAnim then
    self.Cur_LoopAnim = StateAnimNames[AlertState]
    if not self.Cur_LoopAnim then
      _SP.Logger.LogError("c_UMG_Track_Progress_New AnimInst %s Is InValid pls Check", StateAnimNames[AlertState])
      return
    end
    self:PlayAnimation(StateAnimNames[AlertState], 0, 0)
  elseif AlertState == AlertStates.Discovered then
    self:PlayAnimation("Discoloration_Glod", 0, 1, UE.EUMGSequencePlayMode.Forward, 0)
    self:StopAnimation("Discoloration_Glod")
    self:PlayAnimation("Discoloration_Red")
    self.Cur_LoopAnim = nil
  end
  local SlideVisible = UE.ESlateVisibility.Collapsed
  if self.AlertState == AlertStates.AlertUp and AlertState == AlertStates.AlertDown then
    self:PlayAnimation("Discoloration_Glod", 0, 1, UE.EUMGSequencePlayMode.Reverse)
  elseif AlertState == AlertStates.AlertUp then
    self:PlayAnimation("Discoloration_Glod")
    SlideVisible = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:SetWidgetLuaBindingValue("Slider_Time_Visibility", SlideVisible)
  if AlertTransTable[AlertState] then
    self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", AlertTransTable[AlertState])
    self.AlertState = AlertState
  end
end

function c_UMG_Track_Progress_New:SetTrackingProgress(AlertValue, LastAlertValue)
  if self.AlertState == AlertStates.Discovered then
    return
  end
  self:SetWidgetLuaBindingValue("Slider_Time_Value", AlertValue)
  self:SetWidgetLuaBindingValue("Pro_Time_Percent", AlertValue)
  local AlertState = AlertStates.Normal
  if AlertValue == MaxAlertValue then
    AlertState = AlertStates.Discovered
  elseif LastAlertValue and 0 ~= AlertValue and 0 ~= LastAlertValue then
    if AlertValue < LastAlertValue then
      AlertState = AlertStates.AlertDown
    else
      AlertState = AlertStates.AlertUp
    end
  end
  if self.AlertState ~= AlertState and not self.bStartAnimPlaying then
    self:OnStateChanged(AlertState)
  end
  if self.bHideProgressBar == nil or AlertValue <= self.HideProgressValue ~= self.bHideProgressBar then
    self.bHideProgressBar = AlertValue <= self.HideProgressValue
    self:SetWidgetLuaBindingValue("CanvasPanel_Progress_Visibility", self.bHideProgressBar and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return c_UMG_Track_Progress_New
