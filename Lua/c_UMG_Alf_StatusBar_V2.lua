local c_UMG_Alf_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")
local MAX_AMMO_NUM = 6

function c_UMG_Alf_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Alf_Consumption_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Alf_Dealy_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Alf_Dealy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Alf_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Alf_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Recovery_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Flamethrower_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Flamethrower_Bar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Flamethrower_Bar_HighLight_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Item_Star_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NS_UIFX_Alf_StatusBar_Fire_Burst_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetVMDefaultValue()
  self.CurSGBarPercent = nil
  self.CurSGBarPercentPre = nil
  self.CurSGBarPercentDelay = false
  self.CurSGIsPlayAnim = false
  self.SGBarIncreaseMat = self.WidgetBP.Fx_Img_Progress_Increase:GetDynamicMaterial()
  self.SGBarConsumptionMat = self.WidgetBP.Fx_Img_Consumption_Emptylight01:GetDynamicMaterial()
  self.SGBarBackAmmoMat = self.WidgetBP.Fx_Emote_Item_Star_01:GetDynamicMaterial()
end

function c_UMG_Alf_StatusBar_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("ProgressBar_Alf_Consumption_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar_Alf_Dealy_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar_Alf_Percent", 0)
  self:SetWidgetLuaBindingValue("Flamethrower_1_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CanvasPanel_Recovery_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Panel_Item_Star_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Alf_StatusBar_V2:OnUnInitialize()
  self.CurSGBarPercent = nil
  self.CurSGBarPercentPre = nil
  self.CurSGBarPercentDelay = false
  self.CurSGIsPlayAnim = false
  self.preBackAmmoCount = nil
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Alf_StatusBar_V2:OnShow()
  local AnimTime = self.WidgetBP.Anim_Emote_B_Disappear:GetEndTime() - 0.01
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Emote_B_Disappear, AnimTime)
end

function c_UMG_Alf_StatusBar_V2:OnHidden()
  self.CurSGBarPercent = nil
  self.CurSGBarPercentPre = nil
  self.CurSGBarPercentDelay = false
  self.CurSGIsPlayAnim = false
  self.preBackAmmoCount = nil
end

function c_UMG_Alf_StatusBar_V2:Anim_Energy_Consumption_OnAnimationEnd()
  self.CurSGIsPlayAnim = false
end

function c_UMG_Alf_StatusBar_V2:Anim_Energy_Increase_OnAnimationEnd()
  self.CurSGIsPlayAnim = false
end

function c_UMG_Alf_StatusBar_V2:Anim_Energy_RecoveryAll_OnAnimationEnd()
  self.CurSGIsPlayAnim = false
end

function c_UMG_Alf_StatusBar_V2:Anim_Emote_B_Full_OnAnimationEnd()
  self:PlayAnimation("Anim_Emote_B_Loop", 0, 0)
end

function c_UMG_Alf_StatusBar_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab)
  local BarPercent, BarPercent2 = 0, 0
  if nil ~= UpdateUIInfoParamTab[2] and nil ~= UpdateUIInfoParamTab[3] and 0 ~= UpdateUIInfoParamTab[3] then
    BarPercent = UpdateUIInfoParamTab[2] / UpdateUIInfoParamTab[3]
  else
    return
  end
  if nil ~= UpdateUIInfoParamTab[4] and nil ~= UpdateUIInfoParamTab[5] and 0 ~= UpdateUIInfoParamTab[5] then
    BarPercent2 = UpdateUIInfoParamTab[4]
  else
    return
  end
  if 0 == UpdateUIInfoParamTab[1] then
    self:SetWidgetLuaBindingValue("ProgressBar_Alf_Dealy_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("ProgressBar_Alf_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Flamethrower_1_Visibility", UE.ESlateVisibility.Collapsed)
    self:UpdateSGBarState(BarPercent)
  elseif 1 == UpdateUIInfoParamTab[1] then
    self:SetWidgetLuaBindingValue("ProgressBar_Alf_Dealy_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("ProgressBar_Alf_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Flamethrower_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Flamethrower_Bar_HighLight_Percent", BarPercent)
    self:SetWidgetLuaBindingValue("Flamethrower_Bar_Percent", BarPercent)
    self:SetWidgetLuaBindingValue("CanvasPanel_Recovery_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetFTBarNiagaraPos(BarPercent)
  else
    self:SetWidgetLuaBindingValue("ProgressBar_Alf_Dealy_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("ProgressBar_Alf_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Flamethrower_1_Visibility", UE.ESlateVisibility.Collapsed)
    self:UpdateSGBarState(BarPercent)
  end
  self:UpdateSGBackBarState(BarPercent2)
end

function c_UMG_Alf_StatusBar_V2:UpdateSGBarState(BarPercent)
  if self.CurSGBarPercent == BarPercent then
    local isPlayRecoveryAnim = self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Increase)
    if isPlayRecoveryAnim then
      self:StopAnimation("Anim_Energy_Increase")
      self:SetWidgetLuaBindingValue("ProgressBar_Alf_Dealy_Percent", BarPercent)
      self.CurSGBarPercent = BarPercent
      self.CurSGBarPercentPre = BarPercent
      self.CurSGBarPercentDelay = false
      self.CurSGIsPlayAnim = false
      return
    end
  end
  if self.CurSGBarPercent == nil then
    self.CurSGBarPercent = BarPercent
    self.CurSGBarPercentPre = BarPercent
    self:SetWidgetLuaBindingValue("ProgressBar_Alf_Percent", self.CurSGBarPercent)
    self:SetWidgetLuaBindingValue("ProgressBar_Alf_Dealy_Percent", self.CurSGBarPercent)
    for i = 1, MAX_AMMO_NUM do
      self:SetWidgetLuaBindingValue("NS_UIFX_Alf_StatusBar_Fire_Burst_" .. i .. "_Visibility", UE.ESlateVisibility.Collapsed)
    end
    return
  end
  if self.CurSGBarPercentPre ~= BarPercent then
    self.CurSGIsPlayAnim = false
  end
  if not self.CurSGBarPercentDelay then
    self.CurSGBarPercentDelay = true
    self.CurSGIsPlayAnim = true
    if BarPercent > self.CurSGBarPercent then
      self.SGBarIncreaseMat:SetScalarParameterValue("Percent", 0.985 * BarPercent + 0.015)
      self.SGBarIncreaseMat:SetScalarParameterValue("Percent2", 0.985 * self.CurSGBarPercent - 0.025)
      self.SGBarConsumptionMat:SetScalarParameterValue("Percent", BarPercent)
      self.SGBarConsumptionMat:SetScalarParameterValue("Percent2", self.CurSGBarPercent)
      self:SetWidgetLuaBindingValue("ProgressBar_Alf_Percent", BarPercent)
      if self.CurSGBarPercent < 1 and 1 == BarPercent then
        self:StopAnimation("Anim_Energy_Consumption")
        self:StopAnimation("Anim_Energy_Increase")
        self:PlayAnimation("Anim_Energy_RecoveryAll")
        self:SetWidgetLuaBindingValue("CanvasPanel_Recovery_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self:StopAnimation("Anim_Energy_Consumption")
        self:StopAnimation("Anim_Energy_RecoveryAll")
        self:PlayAnimation("Anim_Energy_Increase")
        self:SetWidgetLuaBindingValue("CanvasPanel_Recovery_Visibility", UE.ESlateVisibility.Collapsed)
      end
    elseif BarPercent < self.CurSGBarPercent then
      self:SetWidgetLuaBindingValue("ProgressBar_Alf_Percent", BarPercent)
      self:SetWidgetLuaBindingValue("CanvasPanel_Recovery_Visibility", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("ProgressBar_Alf_Dealy_Percent", 0)
      self.SGBarConsumptionMat:SetScalarParameterValue("Percent", 0.985 * self.CurSGBarPercent + 0.015)
      self.SGBarConsumptionMat:SetScalarParameterValue("Percent2", 0.985 * BarPercent - 0.025)
      local index1 = self.CurSGBarPercent * MAX_AMMO_NUM
      local index2 = BarPercent * MAX_AMMO_NUM
      for i = 1, MAX_AMMO_NUM do
        if i <= index1 and i > index2 then
          self:SetWidgetLuaBindingValue("NS_UIFX_Alf_StatusBar_Fire_Burst_" .. i .. "_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
          self.WidgetBP["NS_UIFX_Alf_StatusBar_Fire_Burst_" .. i]:ActivateSystem(true)
        else
          self:SetWidgetLuaBindingValue("NS_UIFX_Alf_StatusBar_Fire_Burst_" .. i .. "_Visibility", UE.ESlateVisibility.Collapsed)
          self.WidgetBP["NS_UIFX_Alf_StatusBar_Fire_Burst_" .. i]:ActivateSystem(false)
        end
      end
      self:SetWidgetLuaBindingValue("ProgressBar_Alf_Consumption_Percent", self.CurSGBarPercent)
      self:StopAnimation("Anim_Energy_Increase")
      self:StopAnimation("Anim_Energy_RecoveryAll")
      self:PlayAnimation("Anim_Energy_Consumption")
    end
    self.CurSGBarPercentPre = BarPercent
  elseif not self.CurSGIsPlayAnim then
    self.CurSGBarPercentDelay = false
    self.SGBarConsumptionMat:SetScalarParameterValue("Percent", 0)
    self.SGBarConsumptionMat:SetScalarParameterValue("Percent2", 0)
    self.SGBarIncreaseMat:SetScalarParameterValue("Percent", 0)
    self.SGBarIncreaseMat:SetScalarParameterValue("Percent2", 0)
    self:SetWidgetLuaBindingValue("ProgressBar_Alf_Percent", self.CurSGBarPercentPre)
    self:SetWidgetLuaBindingValue("ProgressBar_Alf_Dealy_Percent", self.CurSGBarPercentPre)
    self.CurSGBarPercent = self.CurSGBarPercentPre
  end
end

function c_UMG_Alf_StatusBar_V2:InitSGBackBarStatePre(BarPercent)
  self.SGBarBackAmmoMat:SetScalarParameterValue("Mask2_Offset_U", BarPercent / MAX_AMMO_NUM)
  self:SetWidgetLuaBindingValue("Panel_Item_Star_Visibility", 0 ~= BarPercent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  for i = self.preBackAmmoCount + 1, BarPercent do
    local widget = self.WidgetBP["UMG_Alf_StatusBar_0" .. i]
    if widget then
      widget:StopAnimation(widget.Anim_Disappear)
      widget:PlayAnimation(widget.Anim_Light, widget.Anim_Light:GetEndTime() - 0.01)
    end
  end
  for i = BarPercent + 1, MAX_AMMO_NUM do
    local widget = self.WidgetBP["UMG_Alf_StatusBar_0" .. i]
    if widget then
      widget:StopAnimation(widget.Anim_Light)
      widget:PlayAnimation(widget.Anim_Disappear, widget.Anim_Disappear:GetEndTime() - 0.01)
    end
  end
  if BarPercent == MAX_AMMO_NUM then
    self:StopAnimation("Anim_Emote_B_Disappear")
    self:StopAnimation("Anim_Emote_B_Loop")
    self:PlayAnimation("Anim_Emote_B_Full", self.WidgetBP.Anim_Emote_B_Full:GetEndTime() - 0.01)
  else
    self:StopAnimation("Anim_Emote_B_Full")
    self:StopAnimation("Anim_Emote_B_Loop")
    self:PlayAnimation("Anim_Emote_B_Disappear", self.WidgetBP.Anim_Emote_B_Disappear:GetEndTime() - 0.01)
  end
  self.preBackAmmoCount = BarPercent
end

function c_UMG_Alf_StatusBar_V2:UpdateSGBackBarState(BarPercent)
  BarPercent = math.tointeger(BarPercent)
  if not self.preBackAmmoCount then
    self.preBackAmmoCount = 0
    self:InitSGBackBarStatePre(BarPercent)
    return
  elseif BarPercent == self.preBackAmmoCount then
    return
  end
  self.SGBarBackAmmoMat:SetScalarParameterValue("Mask2_Offset_U", BarPercent / MAX_AMMO_NUM)
  self:SetWidgetLuaBindingValue("Panel_Item_Star_Visibility", 0 ~= BarPercent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if BarPercent > self.preBackAmmoCount then
    for i = self.preBackAmmoCount + 1, BarPercent do
      local widget = self.WidgetBP["UMG_Alf_StatusBar_0" .. i]
      if widget then
        widget:StopAnimation(widget.Anim_Disappear)
        widget:PlayAnimation(widget.Anim_Light)
      end
    end
    if BarPercent == MAX_AMMO_NUM then
      self:StopAnimation("Anim_Emote_B_Disappear")
      self:StopAnimation("Anim_Emote_B_Loop")
      self:PlayAnimation("Anim_Emote_B_Full")
    end
    self.preBackAmmoCount = BarPercent
  elseif BarPercent < self.preBackAmmoCount then
    for i = BarPercent + 1, self.preBackAmmoCount do
      local widget = self.WidgetBP["UMG_Alf_StatusBar_0" .. i]
      if widget then
        widget:StopAnimation(widget.Anim_Light)
        widget:PlayAnimation(widget.Anim_Disappear)
      end
    end
    if self.preBackAmmoCount == MAX_AMMO_NUM then
      self:StopAnimation("Anim_Emote_B_Full")
      self:StopAnimation("Anim_Emote_B_Loop")
      self:PlayAnimation("Anim_Emote_B_Disappear")
    end
    self.preBackAmmoCount = BarPercent
  end
end

function c_UMG_Alf_StatusBar_V2:SetFTBarNiagaraPos(percent)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.NS_UIFX_Alf_Flamethrower_Fire)
  local Pos = Slot:GetPosition()
  Pos.X = -578 - -548 * percent
  Slot:SetPosition(Pos)
end

return c_UMG_Alf_StatusBar_V2
