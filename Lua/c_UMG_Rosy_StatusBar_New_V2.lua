local c_UMG_Rosy_StatusBar_New_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")

function c_UMG_Rosy_StatusBar_New_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Rosy_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Ultimate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_ProgressBar_Rosy_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Bullet_Bar_HighLight_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.curThornsPercent = 0
  self.IsNiagaraActivate = {}
  self.CurPetalsEnergySet = {}
  self.BarMaterial = self.WidgetBP:GetBarStyleFillImageMaterial()
  if self.BarMaterial then
    self.BarDynMatProcess = self.BarMaterial:K2_GetVectorParameterValue("MaskProcess")
  end
end

function c_UMG_Rosy_StatusBar_New_V2:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Rosy_StatusBar_New_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:ResetData()
  self.bIsInitProgressBar = false
  self:SetWidgetLuaBindingValue("CanvasPanel_Ultimate_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetKeyTipsShow(true)
end

function c_UMG_Rosy_StatusBar_New_V2:PlayResetAnim(percent)
  percent = percent or 0
  if percent > 0 then
    local TotalTime = self.WidgetBP.Anim_Energy_RecoveryAll:GetEndTime()
    self:PlayAnimation("Anim_Energy_RecoveryAll", TotalTime - 0.02)
  else
    self:PlayAnimation("Anim_Energy_Revert")
  end
end

function c_UMG_Rosy_StatusBar_New_V2:ResetData()
  self.bNeedPlayBarAnim = false
  self.CurPetalsCount = nil
  self.BarAnimDeltaTime = 0
  self.CurSpecialBarPercent = nil
  self.AnimTargetBarPercent = 0
  self.AnimStartBarPecent = 0
  self.BarAnimPlayTime = 1
end

function c_UMG_Rosy_StatusBar_New_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self:ResetData()
end

function c_UMG_Rosy_StatusBar_New_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    self:UpdatePetalsBarState(UpdateUIInfoParamTab[1], UpdateUIInfoParamTab[2])
  end
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    self:UpdateThornsBarState(UpdateUIInfoParamTab[3] / UpdateUIInfoParamTab[4])
  end
end

function c_UMG_Rosy_StatusBar_New_V2:UpdatePetalsBarState(curEnergyCount, totalEnergyCount)
  curEnergyCount = math.floor(curEnergyCount)
  totalEnergyCount = math.floor(totalEnergyCount)
  if self.CurPetalsCount and self.CurPetalsCount == curEnergyCount then
    return
  end
  for i = 1, totalEnergyCount do
    local bLastHasPetals = self.CurPetalsEnergySet and self.CurPetalsEnergySet[i]
    local bCurHasPetals = i <= curEnergyCount
    local RosyWidget = self.WidgetBP["UMG_Rosy_Item0" .. i]
    if RosyWidget then
      RosyWidget.Image_Bar_Black:SetVisibility(bCurHasPetals and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      RosyWidget.Image_Bar_Red:SetVisibility(bCurHasPetals and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      RosyWidget.Image_Petals_Black:SetVisibility(bCurHasPetals and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      RosyWidget.Image_Petals_Red:SetVisibility(bCurHasPetals and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      if false == bLastHasPetals and bCurHasPetals then
        RosyWidget:PlayAnimation(RosyWidget.Anim_Energy_Recovery)
      end
    end
    self.CurPetalsEnergySet[i] = bCurHasPetals
  end
  self.CurPetalsCount = curEnergyCount
end

function c_UMG_Rosy_StatusBar_New_V2:UpdateThornsBarState(percent)
  if not self.bIsInitProgressBar then
    self:PlayResetAnim(percent)
    self.bIsInitProgressBar = true
  end
  if self.curThornsPercent and self.curThornsPercent == percent then
    return
  end
  self:SetWidgetLuaBindingValue("CanvasPanel_Ultimate_Visibility", percent > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if self.curThornsPercent <= 0 and percent > 0 then
    self:PlayAnimation("Anim_Energy_RecoveryAll")
  elseif self.curThornsPercent > 0 and percent <= 0 then
    self:PlayAnimation("Anim_Energy_Revert")
  end
  self:SetWidgetLuaBindingValue("ProgressBar_Rosy_Percent", percent)
  self:SetWidgetLuaBindingValue("Bullet_Bar_HighLight_Percent", percent)
  self:SetWidgetLuaBindingValue("Fx_ProgressBar_Rosy_Percent", percent)
  if self.BarMaterial and self.BarDynMatProcess then
    if percent >= 0.5 then
      self.BarDynMatProcess.R = 0.5
    else
      self.BarDynMatProcess.R = 1 - percent
    end
    self.BarMaterial:SetVectorParameterValue("MaskProcess", self.BarDynMatProcess)
  end
  local SlotLeft = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(self.WidgetBP.Spacer_Left)
  local SlotRight = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(self.WidgetBP.Spacer_Right)
  if SlotLeft and SlotRight then
    local LeftSize = UE.FSlateChildSize()
    LeftSize.Value = percent
    LeftSize.SizeRule = UE.ESlateSizeRule.Fill
    SlotLeft:SetSize(LeftSize)
    local RightSize = UE.FSlateChildSize()
    RightSize.Value = 1 - percent
    RightSize.SizeRule = UE.ESlateSizeRule.Fill
    SlotRight:SetSize(RightSize)
  end
  if self.WidgetBP.ShowVXPercent then
    self.WidgetBP.VX:SetVisibility(percent >= self.WidgetBP.ShowVXPercent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  self.curThornsPercent = percent
end

function c_UMG_Rosy_StatusBar_New_V2:RefreshBindKeyState()
  local GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_New:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Key_StrafeSkill", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("SelfSkill")))
  self:SetWidgetLuaBindingValue("HandleKey_Btn_Text", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("Attack")))
end

return c_UMG_Rosy_StatusBar_New_V2
