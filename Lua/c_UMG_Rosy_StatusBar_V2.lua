local c_UMG_Rosy_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")

function c_UMG_Rosy_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PetalsBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    PetalsBarVal_HighLight = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarKeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ThornsBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    PetalsBarVal_Recovery = _SP.CommonDefine.WidgetLuaBindingType.float,
    HandleKey_Btn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.PetalsBarConsumptionDynMat = self.WidgetBP.Fx_Img_Bullet_Bar:GetDynamicMaterial()
  self.PetalsBarConsumptionDynMat:SetScalarParameterValue("Direction", 0.014)
  self.PetalsBarConsumptionDynMat:SetScalarParameterValue("Padding", 0.028)
  self.PetalsBarWhiteLineDynMat = self.WidgetBP.Fx_Img_Bullet_Bar_WhiteLine:GetDynamicMaterial()
  self.PetalsBarWhiteLineDynMat:SetScalarParameterValue("Direction", 0.008)
  self.PetalsBarWhiteLineDynMat:SetScalarParameterValue("Padding", 0.018)
  self.curIntegerPercent = 0
  self.curThornsPercent = 0
  self.IsNiagaraActivate = {}
end

function c_UMG_Rosy_StatusBar_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("EnergyBarKeyTipsVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("PetalsBarVal", 0)
  self:SetWidgetLuaBindingValue("PetalsBarVal_Recovery", 0)
  self:SetWidgetLuaBindingValue("PetalsBarVal_HighLight", 0)
  self:SetWidgetLuaBindingValue("ThornsBarVal", 0)
end

function c_UMG_Rosy_StatusBar_V2:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Rosy_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:SetKeyTipsShow(true)
end

function c_UMG_Rosy_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
end

function c_UMG_Rosy_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local BarPercent, BarPercent2 = 0, 0
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  else
    return
  end
  if nil ~= UpdateUIInfoParamTab[3] and nil ~= UpdateUIInfoParamTab[4] and 0 ~= UpdateUIInfoParamTab[4] then
    BarPercent2 = UpdateUIInfoParamTab[3] / UpdateUIInfoParamTab[4]
  else
    return
  end
  self:UpdatePetalsBarState(BarPercent)
  self:UpdateThornsBarState(BarPercent2)
end

function c_UMG_Rosy_StatusBar_V2:UpdatePetalsBarState(percent)
  self:SetWidgetLuaBindingValue("PetalsBarVal_Recovery", percent)
  self:SetWidgetLuaBindingValue("PetalsBarVal_HighLight", percent)
  self.PetalsBarWhiteLineDynMat:SetScalarParameterValue("Percent", percent)
  self:SetPercentBarNiagaraPos(self.WidgetBP.NS_UIFX_BulletBar, percent, 0, 330)
  if percent > 0 and percent < 1 then
    self:_tryActivateNiagara("NS_UIFX_BulletBar", true)
  else
    self:_tryActivateNiagara("NS_UIFX_BulletBar", false)
  end
  local integerPercent = math.floor(percent * 6)
  for i = 1, 5 do
    local Color = i <= integerPercent and self.WidgetBP.Star_Color[2] or self.WidgetBP.Star_Color[1]
    self.WidgetBP["Interval_Star_" .. i]:SetColorAndOpacity(Color)
  end
  self:SetWidgetLuaBindingValue("PetalsBarVal", integerPercent / 6)
  if self.curIntegerPercent ~= integerPercent then
    if 6 == self.curIntegerPercent then
      self.WidgetBP.NS_UIFX_RecoveryAll:DeactivateSystem()
    end
    if 6 == integerPercent then
      self:PlayAnimation("Anim_Energy_RecoveryAll")
      self.WidgetBP.NS_UIFX_RecoveryAll:ActivateSystem(true)
    elseif integerPercent > self.curIntegerPercent then
      self.PetalsBarConsumptionDynMat:SetScalarParameterValue("Percent", integerPercent / 6)
      self.PetalsBarConsumptionDynMat:SetScalarParameterValue("Percent2", self.curIntegerPercent / 6)
      self:PlayAnimation("Anim_Energy_consumption")
    end
    self.curIntegerPercent = integerPercent
  end
end

function c_UMG_Rosy_StatusBar_V2:UpdateThornsBarState(percent)
  if 0 == self.curThornsPercent and percent > 0 then
    self:PlayAnimation("Anim_EnergyBar_In")
  end
  self:SetWidgetLuaBindingValue("ThornsBarVal", 0.05 + 0.8899999999999999 * percent)
  self:SetPercentBarNiagaraPos(self.WidgetBP.NS_UIFX_EnergyBar, percent, 15, 268)
  if percent > 0 then
    self:SetWidgetLuaBindingValue("Overlay_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:_tryActivateNiagara("NS_UIFX_EnergyBar", true)
  else
    self:SetWidgetLuaBindingValue("Overlay_Left_Visibility", UE.ESlateVisibility.Collapsed)
    self:_tryActivateNiagara("NS_UIFX_EnergyBar", false)
  end
  self.curThornsPercent = percent
end

function c_UMG_Rosy_StatusBar_V2:SetPercentBarNiagaraPos(NiagaraWidget, percent, leftX, rightX)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(NiagaraWidget)
  local Pos = Slot:GetPosition()
  Pos.X = leftX + (rightX - leftX) * percent
  Slot:SetPosition(Pos)
end

function c_UMG_Rosy_StatusBar_V2:_tryActivateNiagara(NiagaraName, bActivate)
  if not self.IsNiagaraActivate[NiagaraName] then
    self.IsNiagaraActivate[NiagaraName] = false
  end
  if self.IsNiagaraActivate[NiagaraName] ~= bActivate then
    if bActivate then
      self.WidgetBP[NiagaraName]:ActivateSystem(true)
    else
      self.WidgetBP[NiagaraName]:DeactivateSystem()
    end
    self.IsNiagaraActivate[NiagaraName] = bActivate
  end
end

function c_UMG_Rosy_StatusBar_V2:RefreshBindKeyState()
  local GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if nil == GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Key_StrafeSkill", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("SelfSkill")))
  self:SetWidgetLuaBindingValue("HandleKey_Btn_Text", self:MatchKeyImg(GameSettingSubModule:GetPlayerMappingCurrentKey("Attack")))
end

return c_UMG_Rosy_StatusBar_V2
