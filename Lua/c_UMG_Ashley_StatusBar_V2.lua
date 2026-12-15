local c_UMG_Ashley_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local BulletState = {
  Idle = 1,
  Load = 2,
  Shoot = 3,
  Unload = 4
}
local SwordStepAnimation = {
  [1] = "Anim_Sword_01",
  [2] = "Anim_Sword_02",
  [3] = "Anim_Sword_03",
  [4] = "Anim_Sword_04",
  [5] = "Anim_Sword_05"
}

function c_UMG_Ashley_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorizontalBox_AddEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_AddEffect_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_Image_Node_Delay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_Image_Bar_Delay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Bar_Bullet_Loop_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Ashley_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Ashley_Exchange_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Ashley_Exchange_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Ashley_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.NormalHLMat = self.WidgetBP.Fx_Image_Bar_Delay:GetDynamicMaterial()
  self.NodeHLMat = self.WidgetBP.Fx_Image_Node_Delay:GetDynamicMaterial()
  self.SkillDelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV3").New(0, 15014101, 0.2, nil, 1, 1, {0, 0}, self.WidgetBP.ChaseTime, self.WidgetBP.EnergyCurve)
  self.EnergyBarSwitcherVal = 0
  self.EnoughNormalEnergy = false
  self.DepletionNiagaraActive = false
  self.CurSkillBarPercent = nil
  self.CurChargeBarPercent = 0
  self.CurBulletState = BulletState.Idle
  self.SkillCanBeUsed = true
  self.curSwordStep = 0
  self.NodeValue = self.WidgetBP.NodeValue or 0.25
  self:InitNodeSize()
end

function c_UMG_Ashley_StatusBar_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("ProgressBar_Ashley_Percent", 0)
  self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Bullet_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("ProgressBar_Ashley_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("ProgressBar_Ashley_Exchange_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Ashley_StatusBar_V2:OnUnInitialize()
  if self.SkillDelayController then
    self.SkillDelayController:OnDestruct()
  end
  self.CurSkillBarPercent = nil
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Ashley_StatusBar_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:BindInputEvent()
  self:ResetBulletState()
  self:ResetSwordState()
end

function c_UMG_Ashley_StatusBar_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self:UnbindInputEvent()
end

function c_UMG_Ashley_StatusBar_V2:ResetBulletState()
  if self.CurBulletState == BulletState.Shoot then
    _SP.Logger.LogFormat("c_UMG_Ashley_StatusBar_V2: UpdateBulletState Reset Shoot 2 Idle")
    self:PlayAnimation("Anim_Bullet_Out", self.WidgetBP.Anim_Bullet_Out:GetEndTime() - 0.01)
  elseif self.CurBulletState == BulletState.Unload then
    _SP.Logger.LogFormat("c_UMG_Ashley_StatusBar_V2: UpdateBulletState Reset Unload 2 Idle")
    self:PlayAnimation("Anim_Bullet_Unload", self.WidgetBP.Anim_Bullet_Unload:GetEndTime() - 0.01)
  end
end

function c_UMG_Ashley_StatusBar_V2:ResetSwordState()
  if self.curSwordStep > 0 then
    _SP.Logger.LogFormat("c_UMG_Ashley_StatusBar_V2: ResetSwordState Reset to Step %d", self.curSwordStep)
    for step = 1, self.curSwordStep do
      local AnimationName = SwordStepAnimation[step]
      self:PlayAnimation(AnimationName, self.WidgetBP[AnimationName]:GetEndTime() - 0.01)
    end
  else
    _SP.Logger.LogFormat("c_UMG_Ashley_StatusBar_V2: ResetSwordState Reset to Step 0")
    self:PlayAnimation("Anim_Sword_Release", self.WidgetBP.Anim_Sword_Release:GetEndTime() - 0.01)
  end
end

function c_UMG_Ashley_StatusBar_V2:UpdateBulletState(bBulletLoad, bBulletShoot)
  if self.CurBulletState == BulletState.Idle then
    if bBulletLoad then
      _SP.Logger.LogFormat("c_UMG_Ashley_StatusBar_V2: UpdateBulletState Idle 2 Load")
      self:PlayAnimation("Anim_Bullet_In")
      self.CurBulletState = BulletState.Load
    end
  elseif self.CurBulletState == BulletState.Load then
    if bBulletShoot then
      _SP.Logger.LogFormat("c_UMG_Ashley_StatusBar_V2: UpdateBulletState Load 2 Shoot")
      self:StopAnimation("Anim_Bullet_In")
      self:PlayAnimation("Anim_Bullet_Out")
      self.CurBulletState = BulletState.Shoot
    elseif not bBulletLoad then
      _SP.Logger.LogFormat("c_UMG_Ashley_StatusBar_V2: UpdateBulletState Load 2 Unload")
      self:StopAnimation("Anim_Bullet_In")
      self:PlayAnimation("Anim_Bullet_Unload")
      self.CurBulletState = BulletState.Unload
    end
  elseif self.CurBulletState == BulletState.Shoot then
  elseif self.CurBulletState == BulletState.Unload then
  end
end

function c_UMG_Ashley_StatusBar_V2:Anim_Bullet_Out_OnAnimationEnd()
  _SP.Logger.LogFormat("c_UMG_Ashley_StatusBar_V2: UpdateBulletState Shoot 2 Idle")
  self.CurBulletState = BulletState.Idle
end

function c_UMG_Ashley_StatusBar_V2:Anim_Bullet_Unload_OnAnimationEnd()
  _SP.Logger.LogFormat("c_UMG_Ashley_StatusBar_V2: UpdateBulletState Unload 2 Idle")
  self.CurBulletState = BulletState.Idle
end

function c_UMG_Ashley_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, TickDeltaTime)
  if nil ~= UpdateUIInfoParamTab[2] and nil ~= UpdateUIInfoParamTab[3] and 0 ~= UpdateUIInfoParamTab[3] then
    local BarPercent = UpdateUIInfoParamTab[2] / UpdateUIInfoParamTab[3]
    self:UpdateSkillBarState(UpdateUIInfoParamTab[1], BarPercent, UpdateUIInfoParamTab[6], TickDeltaTime)
  end
  if nil ~= UpdateUIInfoParamTab[4] and nil ~= UpdateUIInfoParamTab[5] and 0 ~= UpdateUIInfoParamTab[5] then
    local BarPercent = UpdateUIInfoParamTab[4] / UpdateUIInfoParamTab[5]
    self:UpdateChargeBarState(BarPercent, TickDeltaTime)
  end
  if nil ~= UpdateUIInfoParamTab[6] then
    self:UpdateInSkillState(UpdateUIInfoParamTab[6])
  end
  if nil ~= UpdateUIInfoParamTab[7] then
    self.SkillCanBeUsed = UpdateUIInfoParamTab[7]
  end
end

function c_UMG_Ashley_StatusBar_V2:UpdateSkillBarState(weaponIndex, percent, bInSkillState, deltaTime)
  if 2 == weaponIndex then
    if not self.CurFlareSkillBarPercent then
      self.CurFlareSkillBarPercent = percent
      return
    end
    if 0 == self.EnergyBarSwitcherVal then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Exchange_Out)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Exchange_In)
      self:SetWidgetLuaBindingValue("ProgressBar_Ashley_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("ProgressBar_Ashley_Exchange_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      local ExUIController = self.ViewModel:GetWidgetLuaObject("UMG_SkillExAshley")
      if ExUIController and ExUIController.ActiveExtraEffect then
        ExUIController:ActiveExtraEffect()
      end
    end
    self.EnergyBarSwitcherVal = 1
    if self.CurFlareSkillBarPercent >= 1 and percent < 1 then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Exchange_Release)
    elseif not (self.CurFlareSkillBarPercent < 1) or percent >= 1 then
    end
    self:SetWidgetLuaBindingValue("ProgressBar_Ashley_Exchange_Percent", percent)
    self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Bullet_Visibility", UE.ESlateVisibility.Collapsed)
    self.CurFlareSkillBarPercent = percent
  else
    if not self.CurSkillBarPercent then
      self.CurSkillBarPercent = percent
      self.SkillDelayController:UpdatePercent(percent, nil)
      return
    end
    if 1 == self.EnergyBarSwitcherVal then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Exchange_In)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Exchange_Out)
      self:SetWidgetLuaBindingValue("ProgressBar_Ashley_Exchange_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("ProgressBar_Ashley_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      local ExUIController = self.ViewModel:GetWidgetLuaObject("UMG_SkillExAshley")
      if ExUIController and ExUIController.DeActiveExtraEffect then
        ExUIController:DeActiveExtraEffect()
      end
      if percent >= 1 and self.CurSkillBarPercent < 1 then
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Full, self.WidgetBP.Anim_Energy_Full:GetEndTime() - 0.01)
      elseif percent <= 0 and self.CurSkillBarPercent > 0 then
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Empty, self.WidgetBP.Anim_Energy_Empty:GetEndTime() - 0.01)
      end
      if percent >= self.NodeValue and self.CurSkillBarPercent < self.NodeValue then
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Change, self.WidgetBP.Anim_Energy_Change:GetEndTime() - 0.01)
        self.EnoughNormalEnergy = true
      elseif percent < self.NodeValue and self.CurSkillBarPercent >= self.NodeValue then
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Change_Revert, self.WidgetBP.Anim_Energy_Change_Revert:GetEndTime() - 0.01)
        self.EnoughNormalEnergy = false
      end
      self.CurSkillBarPercent = percent
    end
    self.EnergyBarSwitcherVal = 0
    if self.CurSkillBarPercent >= 1 and percent < 1 then
    elseif self.CurSkillBarPercent < 1 and percent >= 1 then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Full)
    end
    if percent >= self.NodeValue and not self.EnoughNormalEnergy then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change_Revert)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Change)
      self.EnoughNormalEnergy = true
    elseif percent < self.NodeValue and self.EnoughNormalEnergy and not bInSkillState then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Change)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Change_Revert)
      self.EnoughNormalEnergy = false
    end
    local curPer, delayPer = self.SkillDelayController:UpdatePercent(percent, deltaTime)
    self:SetWidgetLuaBindingValue("ProgressBar_Ashley_Percent", curPer)
    if bInSkillState and curPer > 0.026 and curPer < 0.974 then
      self:SetSpacerPercent(self.WidgetBP.Spacer_AddEffectLeft_1, self.WidgetBP.Spacer_AddEffectRight_1, curPer)
      self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Bullet_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Visibility", UE.ESlateVisibility.Collapsed)
    elseif not bInSkillState and curPer > 0.026 and curPer < 0.974 then
      self:SetSpacerPercent(self.WidgetBP.Spacer_AddEffectLeft, self.WidgetBP.Spacer_AddEffectRight, curPer)
      self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Bullet_Visibility", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("HorizontalBox_AddEffect_Bullet_Visibility", UE.ESlateVisibility.Collapsed)
    end
    if percent > 0 and percent < 1 and curPer ~= delayPer then
      if percent >= self.NodeValue then
        if self.NormalHLMat then
          local left, right = 0.04, 0.012
          local matPer = delayPer * (1 - left - right) + left
          self.NormalHLMat:SetScalarParameterValue("Percent", matPer)
        end
        self:SetWidgetLuaBindingValue("Fx_Image_Bar_Delay_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingValue("Fx_Image_Node_Delay_Visibility", UE.ESlateVisibility.Collapsed)
      else
        if self.NodeHLMat then
          local left, right = 0.06, 0.02
          local matPer = math.min(delayPer / self.NodeValue, 1) * (1 - left - right) + left
          self.NodeHLMat:SetScalarParameterValue("Percent", matPer)
        end
        self:SetWidgetLuaBindingValue("Fx_Image_Bar_Delay_Visibility", UE.ESlateVisibility.Collapsed)
        self:SetWidgetLuaBindingValue("Fx_Image_Node_Delay_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      end
    else
      self:SetWidgetLuaBindingValue("Fx_Image_Bar_Delay_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("Fx_Image_Node_Delay_Visibility", UE.ESlateVisibility.Collapsed)
    end
    self.CurSkillBarPercent = percent
  end
end

function c_UMG_Ashley_StatusBar_V2:UpdateChargeBarState(percent, deltaTime)
  self:SetSwordStep(percent)
  self.CurChargeBarPercent = percent
end

function c_UMG_Ashley_StatusBar_V2:SetSwordStep(percent)
  local curStep = math.floor(percent * #SwordStepAnimation)
  if self.curSwordStep == curStep then
    return
  end
  local lastStep = self.curSwordStep
  self.curSwordStep = curStep
  _SP.Logger.LogFormat("c_UMG_Ashley_StatusBar_V2: SetSwordStep %d -> %d", lastStep, curStep)
  if curStep > lastStep then
    self:StopAnimation("Anim_Sword_Release")
    for step = lastStep + 1, curStep do
      self:PlayAnimation(SwordStepAnimation[step])
    end
  elseif curStep < lastStep then
    self:PlayAnimation("Anim_Sword_Release")
  end
end

function c_UMG_Ashley_StatusBar_V2:UpdateInSkillState(bInSkillState)
  local NiagaraWidget = self.WidgetBP.NS_UIFX_Bullet
  if bInSkillState then
    if not self.DepletionNiagaraActive then
      NiagaraWidget:ActivateSystem(true)
      self:SetWidgetLuaBindingValue("Image_Bar_Bullet_Loop_Bg_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.DepletionNiagaraActive = true
    end
  elseif not bInSkillState and self.DepletionNiagaraActive then
    NiagaraWidget:DeactivateSystem()
    self:SetWidgetLuaBindingValue("Image_Bar_Bullet_Loop_Bg_Visibility", UE.ESlateVisibility.Collapsed)
    self.DepletionNiagaraActive = false
  end
end

function c_UMG_Ashley_StatusBar_V2:SetSpacerPercent(spacerLeft, spacerRight, percent)
  if not spacerLeft then
    return
  end
  if not spacerRight then
    return
  end
  percent = percent or 0
  local SlotLeft = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(spacerLeft)
  local SlotRight = UE.UWidgetLayoutLibrary.SlotAsHorizontalBoxSlot(spacerRight)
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
end

function c_UMG_Ashley_StatusBar_V2:InitNodeSize()
  self:SetSpacerPercent(self.WidgetBP.Spacer_NodeLeft, self.WidgetBP.Spacer_NodeRight, self.NodeValue)
end

function c_UMG_Ashley_StatusBar_V2:CheckIsFireFail()
  if not self.SkillCanBeUsed then
    if 0 == self.EnergyBarSwitcherVal then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Empty)
    elseif 1 == self.EnergyBarSwitcherVal then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Exchange_Empty)
    end
  end
end

function c_UMG_Ashley_StatusBar_V2:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and not self.LK_Key_E_Handle then
    self.LK_Key_E_Handle = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, function(Controller)
      Controller:CheckIsFireFail()
    end)
  end
end

function c_UMG_Ashley_StatusBar_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Key_E_Handle then
    InputSys:UnBindLogicKeyEvent(self.LK_Key_E_Handle)
    self.LK_Key_E_Handle = nil
  end
end

return c_UMG_Ashley_StatusBar_V2
