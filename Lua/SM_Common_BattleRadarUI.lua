local SM_Common_BattleRadarUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_BattleRadarUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BattleRadarUI/SMC_Common_BattleRadarUI"):New()
SM_Common_BattleRadarUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BattleRadarUI/SL_Common_BattleRadarUI"):New()

function SM_Common_BattleRadarUI:OnConstruct(MainModuleConfig, WaitingList)
  self.BigMonsterIconScale = 1.5
  self.bBattleRadarUINeedOpen = false
  self.bSystemFunctionDisabled = false
end

function SM_Common_BattleRadarUI:OnInitialize(MainModuleConfig)
  self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BattleRadarUI,
    WidgetName = "UMG_BattleRadarUI_MiniMap"
  })
  self.RadarModule = self:GetOtherSubModule("BattleRadar")
  if not self.RadarModule then
    _SP.Logger.LogWarn("SM_Common_BattleRadarUI:OnInitialize Can not find BattleRadar SubModule")
  end
  self.Bind_FadeOutEnd = self.Delegate_OnWidgetFadeOutAnimationEnd:Register(self, self.OnRadarFadeOutAnimationEnd)
  self.Bind_CombatRadarSettingChanged = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnCombatRadarSettingChanged)
  self.MapMode = self.SubModuleConfig.MapMode.RotateMode
end

function SM_Common_BattleRadarUI:OnUnInitialize()
  if self.Bind_FadeOutEnd then
    self.Delegate_OnWidgetFadeOutAnimationEnd:UnRegister(self.Bind_FadeOutEnd)
    self.Bind_FadeOutEnd = nil
  end
  if self.Bind_CombatRadarSettingChanged then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.Bind_CombatRadarSettingChanged)
    self.Bind_CombatRadarSettingChanged = nil
  end
end

function SM_Common_BattleRadarUI:NeedAutoTickSystem()
  return true
end

function SM_Common_BattleRadarUI:OpenBattleRadarUI()
  self.bBattleRadarUINeedOpen = true
  if not self.bSystemFunctionDisabled then
    self:OpenWidget("UMG_BattleRadarUI_MiniMap")
  end
end

function SM_Common_BattleRadarUI:OnSystemFunctionActive(Params, SystemFunctionType)
  local SettingValue = _SP.GameSettingSystem:GetSettingValue(self.SubModuleConfig.CombatRadarSwitchSettingID)
  if nil ~= SettingValue and 2 == SettingValue then
  else
    if self.RadarModule then
      self.RadarModule:StartBattleRadar()
    end
    self:OpenBattleRadarUI()
  end
end

function SM_Common_BattleRadarUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.bBattleRadarUINeedOpen = false
  self:CloseWidget("UMG_BattleRadarUI_MiniMap")
end

function SM_Common_BattleRadarUI:OnSystemFunctionEnable(Params, SystemFunctionType)
  self:UpdateSystemFunctionDisableState(false)
end

function SM_Common_BattleRadarUI:OnSystemFunctionDisable(Params, SystemFunctionType)
  self:UpdateSystemFunctionDisableState(true)
end

function SM_Common_BattleRadarUI:UpdateSystemFunctionDisableState(bDisable)
  if self.bSystemFunctionDisabled == bDisable then
    return
  end
  self.bSystemFunctionDisabled = bDisable
  if self.bBattleRadarUINeedOpen then
    if bDisable then
      self:CloseWidget("UMG_BattleRadarUI_MiniMap")
    else
      self:OpenBattleRadarUI()
    end
  end
end

function SM_Common_BattleRadarUI:OnRadarFadeOutAnimationEnd(WidgetName, ControllerID, SystemType)
  if "UMG_BattleRadarUI_MiniMap" == WidgetName and self.RadarModule then
    self.RadarModule:EndBattleRadar()
  end
end

function SM_Common_BattleRadarUI:SetBigMonsterIconScale(InScale)
  if not InScale or InScale <= 0 then
    _SP.Logger.LogWarn("SM_Common_BattleRadarUI:SetBigMonsterIconScale InScale is invalid, InScale: %q", InScale)
    return
  end
  self.BigMonsterIconScale = InScale
end

function SM_Common_BattleRadarUI:GetBigMonsterIconScale()
  return self.BigMonsterIconScale
end

function SM_Common_BattleRadarUI:OnCombatRadarSettingChanged(changed_ids)
  if changed_ids[self.SubModuleConfig.CombatRadarSwitchSettingID] == nil then
    return
  end
  local SettingValue = _SP.GameSettingSystem:GetSettingValue(self.SubModuleConfig.CombatRadarSwitchSettingID)
  if nil ~= SettingValue and 2 == SettingValue then
    self:CloseWidget("UMG_BattleRadarUI_MiniMap")
  else
    if self.RadarModule then
      self.RadarModule:StartBattleRadar()
    end
    self:OpenBattleRadarUI()
  end
end

return SM_Common_BattleRadarUI
