local c_UMG_Firtho_StatusBar_New_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")

function c_UMG_Firtho_StatusBar_New_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Lorin_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Lorin_Full_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Lorin_Full_Glow_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.SkillThreshold = 0.55
  self.bEnergyEnough = nil
  self.CurBarPercent = 0
  self.bIsEPress = false
  self.PreBarPercent = 0
end

function c_UMG_Firtho_StatusBar_New_V2:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
  self.CurBarPercent = 0
end

function c_UMG_Firtho_StatusBar_New_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self:ResetData()
  self:BindInputEvent()
end

function c_UMG_Firtho_StatusBar_New_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self:ResetData()
  self:UnbindInputEvent()
  self.bIsEPress = false
  self.PreBarPercent = 0
end

function c_UMG_Firtho_StatusBar_New_V2:ResetData()
  self.bIsCastingShortPress = nil
  self.bIsCastingLongPress = nil
  self.bEnergyEnough = nil
  if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Long) or self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Long_Release) then
    self:StopAnimation("Anim_Energy_Long")
    self:StopAnimation("Anim_Energy_Long_Release")
    self.WidgetBP:PlayAnimationTimeRange(self.WidgetBP.Anim_Energy_Long, self.WidgetBP.Anim_Energy_Long:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
  local AnimNameTab = {
    "Anim_Energy_Short",
    "Anim_Energy_Full_Empty",
    "Anim_Energy_Empty",
    "Anim_Energy_Brighten",
    "Anim_Skill_Line"
  }
  for _, AnimName in ipairs(AnimNameTab) do
    if self.WidgetBP[AnimName] and self.WidgetBP:IsAnimationPlaying(self.WidgetBP[AnimName]) then
      self:StopAnimation(AnimName)
    end
  end
end

function c_UMG_Firtho_StatusBar_New_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, deltaTime)
  if nil ~= UpdateUIInfoParamTab[1] and nil ~= UpdateUIInfoParamTab[2] and 0 ~= UpdateUIInfoParamTab[2] then
    local Percent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
    self:UpdateEnergyState(Percent)
    self:UpdateEnergyPercent(Percent)
  end
end

function c_UMG_Firtho_StatusBar_New_V2:UpdateAnimationPlay(Percent, bIsCastingLongPress, bIsCastingShortPress, FocusSkillTimeLength)
  if self.bIsCastingLongPress ~= nil and self.bIsCastingLongPress ~= bIsCastingLongPress and bIsCastingLongPress then
    local playRate = FocusSkillTimeLength > 0 and self.WidgetBP.Anim_Energy_Long:GetEndTime() / FocusSkillTimeLength or 1.0
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Long, 0, 1, UE.EUMGSequencePlayMode.Forward, playRate)
  end
  self.bIsCastingLongPress = bIsCastingLongPress
  if nil ~= self.bIsCastingShortPress and self.bIsCastingShortPress ~= bIsCastingShortPress then
    if bIsCastingShortPress then
      if self.CurBarPercent and self.CurBarPercent >= 0.99 then
        self:PlayAnimSafe("Anim_Energy_Full_Empty")
      end
      self:PlayAnimation("Anim_Energy_Short")
      self.bIsEPress = false
    else
      self:StopAnimation("Anim_Energy_Short")
      self:StopAnimSafe("Anim_Energy_Full_Empty")
    end
  end
  self.bIsCastingShortPress = bIsCastingShortPress
  if self.bIsEPress and self.bIsCastingShortPress and self.PreBarPercent - Percent > 0.1 then
    self:PlayAnimation("Anim_Energy_Short")
    self.bIsEPress = false
    self.PreBarPercent = Percent
  end
  if self.CurBarPercent and self.CurBarPercent > 0.99 and Percent <= 0.1 then
    if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Long) then
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Long)
    end
    if not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Long_Release) then
      self:PlayAnimation("Anim_Energy_Long_Release")
    end
  end
end

function c_UMG_Firtho_StatusBar_New_V2:UpdateEnergyState(Percent)
  local bEnough = Percent >= self.SkillThreshold
  if self.bEnergyEnough ~= nil and self.bEnergyEnough ~= bEnough then
    if bEnough then
      self:PlayAnimSafe("Anim_Energy_Brighten")
      self:PlaySkillLineAnim(false)
    else
      self:StopAnimSafe("Anim_Energy_Brighten")
      self:PlayAnimSafe("Anim_Energy_Switch")
      self:PlaySkillLineAnim(true)
    end
  end
  self.bEnergyEnough = bEnough
end

function c_UMG_Firtho_StatusBar_New_V2:PlaySkillLineAnim(bShow)
  if not self.WidgetBP.Anim_Skill_Line then
    return
  end
  if bShow then
    self:PlayAnimation("Anim_Skill_Line", 0, 1, UE.EUMGSequencePlayMode.Reverse)
  else
    self:PlayAnimation("Anim_Skill_Line", 0, 1, UE.EUMGSequencePlayMode.Forward)
  end
end

function c_UMG_Firtho_StatusBar_New_V2:SetSkillThreshold(Threshold)
  self.SkillThreshold = Threshold
  self:InitSkillLinePos()
end

function c_UMG_Firtho_StatusBar_New_V2:PlayAnimSafe(AnimName)
  if self.WidgetBP[AnimName] then
    self:PlayAnimation(AnimName)
  end
end

function c_UMG_Firtho_StatusBar_New_V2:StopAnimSafe(AnimName)
  if self.WidgetBP[AnimName] and self.WidgetBP:IsAnimationPlaying(self.WidgetBP[AnimName]) then
    self:StopAnimation(AnimName)
  end
end

function c_UMG_Firtho_StatusBar_New_V2:InitSkillLinePos()
  if not self.WidgetBP.Img_Skill_Line or not self.WidgetBP.ProgressBar_Lorin_Full then
    return
  end
  local FullSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.ProgressBar_Lorin_Full)
  local LineSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Img_Skill_Line)
  if not FullSlot or not LineSlot then
    return
  end
  local FullPos = FullSlot:GetPosition()
  local FullSize = FullSlot:GetSize()
  local FullAlignment = FullSlot:GetAlignment()
  local LeftX = FullPos.X - FullSize.X * FullAlignment.X
  local LinePos = LineSlot:GetPosition()
  LinePos.X = LeftX + FullSize.X * self.SkillThreshold
  LineSlot:SetPosition(LinePos)
end

function c_UMG_Firtho_StatusBar_New_V2:UpdateEnergyPercent(Percent)
  self:SetWidgetLuaBindingValue("ProgressBar_Lorin_Percent", Percent)
  self:SetWidgetLuaBindingValue("ProgressBar_Lorin_Full_Percent", Percent)
  self:SetWidgetLuaBindingValue("ProgressBar_Lorin_Full_Glow_Percent", Percent)
  if not self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Energy_Full) and self.CurBarPercent < 0.99 and Percent >= 0.99 then
    self:PlayAnimation("Anim_Energy_Full")
  end
  if self.CurBarPercent and self.CurBarPercent >= 0.99 and Percent < 0.99 then
    self:StopAnimation("Anim_Energy_Full")
  end
  self.CurBarPercent = Percent
end

function c_UMG_Firtho_StatusBar_New_V2:BindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  local InputState = _SP.DataManager.DataEnumTypeConfig.InputState.Fighting
  local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local InputTriggerType = UE.ESPInputTriggerType
  self.SkillInputBindHandle = nil
  local BindHandle = InputSys:BindLogicKeyClickEvent(InputState, InputLogicKey.LK_Key_E, InputTriggerType.Pressed, self, function(Controller)
    Controller:CheckIsFireFail()
    if self.bIsCastingShortPress and self.CurBarPercent > self.SkillThreshold then
      self.bIsEPress = true
      self.PreBarPercent = self.CurBarPercent
    end
  end)
  if BindHandle then
    self.SkillInputBindHandle = BindHandle
  end
end

function c_UMG_Firtho_StatusBar_New_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  if not self.SkillInputBindHandle then
    return
  end
  if self.SkillInputBindHandle then
    InputSys:UnBindLogicKeyEvent(self.SkillInputBindHandle)
    self.SkillInputBindHandle = nil
  end
end

function c_UMG_Firtho_StatusBar_New_V2:CheckIsFireFail()
  if self.CurBarPercent and self.CurBarPercent < self.SkillThreshold then
    self:PlayAnimSafe("Anim_Energy_Empty")
  end
end

return c_UMG_Firtho_StatusBar_New_V2
