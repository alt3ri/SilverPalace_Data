local s_CSM_BC_AdaptiveDifficultySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local AdaptiveDifficultySettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID
local DifficultySuggestReason = {SwitchToSimplified = 1, EnableDefenseAssist = 2}

function s_CSM_BC_AdaptiveDifficultySystem:RegisterAdaptiveDifficultySystem()
  self.AdaptiveDifficultySettingsChangedDelegateHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnAdaptiveDifficultySettingsChanged)
  self.HandleID_OnAdaptiveDifficultySystemSuggestDowngrade = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAdaptiveDifficultySystemSuggestDowngrade, self, self.OnDifficultyLevelSuggestDowngrade)
  self.HandleID_OnAdaptiveDifficultySystemSuggestUpgrade = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAdaptiveDifficultySystemSuggestUpgrade, self, self.OnDifficultyLevelSuggestUpgrade)
  self.HandleID_OnAdaptiveDifficultySystemCalculationChanged = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAdaptiveDifficultySystemCalculationChanged, self, self.OnAdaptiveDifficultyCalculationChanged)
  self.HandleID_OnAdaptiveDifficultyWindowStateChanged = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAdaptiveDifficultyWindowStateChanged, self, self.OnAdaptiveDifficultyWindowStateChanged)
end

function s_CSM_BC_AdaptiveDifficultySystem:UnRegisterAdaptiveDifficultySystem()
  _SP.CppEventCenter:UnRegisterCppEvent(self.HandleID_OnAdaptiveDifficultySystemSuggestDowngrade)
  _SP.CppEventCenter:UnRegisterCppEvent(self.HandleID_OnAdaptiveDifficultySystemSuggestUpgrade)
  _SP.CppEventCenter:UnRegisterCppEvent(self.HandleID_OnAdaptiveDifficultySystemCalculationChanged)
  _SP.CppEventCenter:UnRegisterCppEvent(self.HandleID_OnAdaptiveDifficultyWindowStateChanged)
  _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.AdaptiveDifficultySettingsChangedDelegateHandle)
end

function s_CSM_BC_AdaptiveDifficultySystem:DispatcherApplySettingValue_GamepadVibration()
  local setting_val = _SP.GameSettingSystem:GetSettingValue(170004)
  if nil == setting_val then
    return
  end
  local PlayerController = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
  if nil ~= PlayerController then
    local bEnabled = 1 == setting_val
    PlayerController.bForceFeedbackEnabled = bEnabled
    _SP.Logger.Log("s_CSM_BC_AdaptiveDifficultySystem:GamepadVibration setting_val = " .. tostring(setting_val) .. " bForceFeedbackEnabled = " .. tostring(bEnabled))
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:SetSystemEnabled(bEnabled)
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    self.AdaptiveDifficultySystem_CPP:SetSystemEnabled(bEnabled)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:IsSystemEnabled()
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    return self.AdaptiveDifficultySystem_CPP:IsSystemEnabled()
  end
  return false
end

function s_CSM_BC_AdaptiveDifficultySystem:IsDefenseAssistEnabled()
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    return self.AdaptiveDifficultySystem_CPP:IsDefenseAssistEnabled()
  end
  return false
end

function s_CSM_BC_AdaptiveDifficultySystem:IsOffensiveAssistEnabled()
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    return self.AdaptiveDifficultySystem_CPP:IsOffensiveAssistEnabled()
  end
  return false
end

function s_CSM_BC_AdaptiveDifficultySystem:IsOffensiveAssistExecuteEnabled()
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    return self.AdaptiveDifficultySystem_CPP:IsOffensiveAssistExecuteEnabled()
  end
  return false
end

function s_CSM_BC_AdaptiveDifficultySystem:IsOffensiveAssistUltimateEnabled()
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    return self.AdaptiveDifficultySystem_CPP:IsOffensiveAssistUltimateEnabled()
  end
  return false
end

function s_CSM_BC_AdaptiveDifficultySystem:IsOffensiveAssistSwitchCharacterEnabled()
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    return self.AdaptiveDifficultySystem_CPP:IsOffensiveAssistSwitchCharacterEnabled()
  end
  return false
end

function s_CSM_BC_AdaptiveDifficultySystem:SetDefenseAssistEnabled(bEnabled)
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    self.AdaptiveDifficultySystem_CPP:SetDefenseAssistEnabled(bEnabled)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:SetOffensiveAssistEnabled(bEnabled)
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    self.AdaptiveDifficultySystem_CPP:SetOffensiveAssistEnabled(bEnabled)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:SetOffensiveAssistExecuteEnabled(bEnabled)
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    self.AdaptiveDifficultySystem_CPP:SetOffensiveAssistExecuteEnabled(bEnabled)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:SetOffensiveAssistUltimateEnabled(bEnabled)
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    self.AdaptiveDifficultySystem_CPP:SetOffensiveAssistUltimateEnabled(bEnabled)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:SetOffensiveAssistSwitchCharacterEnabled(bEnabled)
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    self.AdaptiveDifficultySystem_CPP:SetOffensiveAssistSwitchCharacterEnabled(bEnabled)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:SetFixedDifficultyLevel(Level)
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    self.AdaptiveDifficultySystem_CPP:SetFixedDifficultyLevel(Level)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:GetCurrentAdaptiveDifficultyLevel()
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    return self.AdaptiveDifficultySystem_CPP:GetCurrentAdaptiveDifficultyLevel()
  end
  return nil
end

function s_CSM_BC_AdaptiveDifficultySystem:RefreshEasyModeSkillButton()
  local SkillButton = self:GetOtherSubModule("UISkillButton")
  if SkillButton then
    local DifficultyLevel = _SP.GameSettingSystem:GetSettingValue(AdaptiveDifficultySettingID.DifficultySelection) or 1
    SkillButton:SwitchToEasyMode(2 == DifficultyLevel)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:HandleInitAdaptiveDifficultySystem()
  self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  local bHaveShow_ByHitNum = _SP.GameSettingSystem:GetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingID.BattleSuggest_DifficultyDowngrade)
  local BattleNumData = _SP.GameSettingSystem:GetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingID.BattleNum)
  local WindowNumData = _SP.GameSettingSystem:GetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingID.WindowNum)
  local AvgReactTimeData = _SP.GameSettingSystem:GetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingID.AvgReactTime)
  self:DispatcherApplySettingValue_Difficulty()
  self:RefreshEasyModeSkillButton()
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    self.AdaptiveDifficultySystem_CPP:SetEnableAdaptiveDifficultySuggestPopups(1 ~= bHaveShow_ByHitNum)
    self.AdaptiveDifficultySystem_CPP:RestoreCalculation(BattleNumData or 0, WindowNumData or 0, AvgReactTimeData or 0.0)
  end
  self:DispatcherApplySettingValue_GamepadVibration()
end

function s_CSM_BC_AdaptiveDifficultySystem:DispatcherApplySettingValue_Difficulty()
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    local DifficultyLevel = _SP.GameSettingSystem:GetSettingValue(AdaptiveDifficultySettingID.DifficultySelection) or 1
    local DefenseAssist = _SP.GameSettingSystem:GetSettingValue(AdaptiveDifficultySettingID.DefenseAssist)
    local OffensiveAssist = _SP.GameSettingSystem:GetSettingValue(AdaptiveDifficultySettingID.OffensiveAssist)
    local Execute = _SP.GameSettingSystem:GetSettingValue(AdaptiveDifficultySettingID.AutoExecute)
    local Ultimate = _SP.GameSettingSystem:GetSettingValue(AdaptiveDifficultySettingID.AutoUltimate)
    local SwitchCharacter = _SP.GameSettingSystem:GetSettingValue(AdaptiveDifficultySettingID.AutoSwitch)
    local bDefenseAssistEnabled = 1 == DefenseAssist
    local bOffensiveAssistEnabled = 1 == OffensiveAssist
    local bOffensiveAssistExecuteEnabled = 1 == Execute
    local bOffensiveAssistUltimateEnabled = 1 == Ultimate
    local bOffensiveAssistSwitchCharacterEnabled = 1 == SwitchCharacter
    local OffensiveAssistDamageRate = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "OffensiveAssist")) or 0.04
    local DefenseAssistDamageRate = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "DefenseAssist")) or 0.04
    local AttackModeDamageRate = 10000
    if 2 == DifficultyLevel then
      if bOffensiveAssistEnabled then
        AttackModeDamageRate = AttackModeDamageRate - OffensiveAssistDamageRate * 10000
      end
      if bDefenseAssistEnabled then
        AttackModeDamageRate = AttackModeDamageRate - DefenseAssistDamageRate * 10000
      end
    end
    self.AdaptiveDifficultySystem_CPP:SetFixedDifficultyLevel(DifficultyLevel)
    self.AdaptiveDifficultySystem_CPP:SetDefenseAssistEnabled(bDefenseAssistEnabled)
    self.AdaptiveDifficultySystem_CPP:SetOffensiveAssistEnabled(bOffensiveAssistEnabled)
    self.AdaptiveDifficultySystem_CPP:SetOffensiveAssistExecuteEnabled(bOffensiveAssistExecuteEnabled)
    self.AdaptiveDifficultySystem_CPP:SetOffensiveAssistUltimateEnabled(bOffensiveAssistUltimateEnabled)
    self.AdaptiveDifficultySystem_CPP:SetOffensiveAssistSwitchCharacterEnabled(bOffensiveAssistSwitchCharacterEnabled)
    self.AdaptiveDifficultySystem_CPP:SetAttackModeDamageRate(AttackModeDamageRate)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:OnAdaptiveDifficultySettingsChanged(changed_setting_id)
  for k, v in pairs(changed_setting_id) do
    if true == v and 170004 == k then
      self:DispatcherApplySettingValue_GamepadVibration()
    elseif true == v and (k == AdaptiveDifficultySettingID.DifficultySelection or k >= AdaptiveDifficultySettingID.DefenseAssist and k <= AdaptiveDifficultySettingID.AutoSwitch) then
      self:DispatcherApplySettingValue_Difficulty()
    end
  end
  if true == changed_setting_id[AdaptiveDifficultySettingID.DifficultySelection] then
    self:RefreshEasyModeSkillButton()
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:OnDifficultyLevelSuggestDowngrade(Param)
  local SuggestReason = tonumber(Param) or DifficultySuggestReason.SwitchToSimplified
  if SuggestReason ~= DifficultySuggestReason.EnableDefenseAssist then
    SuggestReason = DifficultySuggestReason.SwitchToSimplified
  end
  local data = {version = 1, value = 1}
  _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.BattleSuggest_DifficultyDowngrade, data)
  _SP.GameSettingSystem:SaveCustomCommonSetting()
  local BattleDynamicUI = self:GetOtherSubModule("BattleDynamicUI")
  if not BattleDynamicUI then
    _SP.Logger.LogError("s_CSM_BC_AdaptiveDifficultySystem:OnDifficultyLevelSuggestDowngrade() BattleDynamicUI is nil")
    return
  end
  self.PendingSuggestReason = SuggestReason
  self.PendingSuggestTargetLevel = 2
  if self.AdaptiveDifficultySystem_CPP then
    self.AdaptiveDifficultySystem_CPP:ReportSuggestWindowOpened(self.PendingSuggestTargetLevel)
  end
  BattleDynamicUI:ShowDifficultyDowngradeDialogue(self, self.OnChangeDifficulty_Confirm, self.OnChangeDifficulty_Close, self.OnChangeDifficulty_Close)
  local TimeDilation = _SP.ModuleManager.CurrentModule:GetSubModule("TimeDilation")
  if TimeDilation then
    TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.BattleDialogue)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:OnDifficultyLevelSuggestUpgrade(Param)
  local BattleDynamicUI = self:GetOtherSubModule("BattleDynamicUI")
  if not BattleDynamicUI then
    _SP.Logger.LogError("s_CSM_BC_AdaptiveDifficultySystem:OnDifficultyLevelSuggestUpgrade() BattleDynamicUI is nil")
    return
  end
  self.PendingSuggestReason = nil
  self.PendingSuggestTargetLevel = 1
  if self.AdaptiveDifficultySystem_CPP then
    self.AdaptiveDifficultySystem_CPP:ReportSuggestWindowOpened(self.PendingSuggestTargetLevel)
  end
  BattleDynamicUI:ShowDifficultyUpgradeDialogue(self, self.OnChangeDifficulty_Confirm, self.OnChangeDifficulty_Close, self.OnChangeDifficulty_Close)
  local TimeDilation = _SP.ModuleManager.CurrentModule:GetSubModule("TimeDilation")
  if TimeDilation then
    TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.BattleDialogue)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:OnChangeDifficulty_Confirm(selectedIndex)
  local SuggestReason = self.PendingSuggestReason or DifficultySuggestReason.SwitchToSimplified
  local TargetDifficultyLevel = self.PendingSuggestTargetLevel
  if nil ~= TargetDifficultyLevel then
    if self.AdaptiveDifficultySystem_CPP then
      self.AdaptiveDifficultySystem_CPP:ReportSuggestWindowClosed(TargetDifficultyLevel, true)
    end
    if SuggestReason == DifficultySuggestReason.EnableDefenseAssist then
      _SP.GameSettingSystem:SetSettingValue(AdaptiveDifficultySettingID.DefenseAssist, 1, true)
    else
      _SP.GameSettingSystem:SetSettingValue(AdaptiveDifficultySettingID.DifficultySelection, TargetDifficultyLevel, true)
      if 2 == TargetDifficultyLevel then
        _SP.GameSettingSystem:SetSettingValue(AdaptiveDifficultySettingID.DefenseAssist, 1, true)
      end
    end
    self:DispatcherApplySettingValue_Difficulty()
  end
  self.PendingSuggestReason = nil
  self.PendingSuggestTargetLevel = nil
  local TimeDilation = _SP.ModuleManager.CurrentModule:GetSubModule("TimeDilation")
  if TimeDilation then
    TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.BattleDialogue)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:OnChangeDifficulty_Close()
  if self.PendingSuggestTargetLevel ~= nil then
    if self.AdaptiveDifficultySystem_CPP then
      self.AdaptiveDifficultySystem_CPP:ReportSuggestWindowClosed(self.PendingSuggestTargetLevel, false)
    end
    self.PendingSuggestTargetLevel = nil
  end
  self.PendingSuggestReason = nil
  local TimeDilation = _SP.ModuleManager.CurrentModule:GetSubModule("TimeDilation")
  if TimeDilation then
    TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.BattleDialogue)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:OnAdaptiveDifficultyWindowStateChanged(Param)
  local BattleDynamicUI = self:GetOtherSubModule("BattleDynamicUI")
  if not BattleDynamicUI then
    _SP.Logger.LogError("s_CSM_BC_AdaptiveDifficultySystem:OnAdaptiveDifficultyWindowStateChanged() BattleDynamicUI is nil")
    return
  end
  BattleDynamicUI:ShowBattleTips(Param)
end

function s_CSM_BC_AdaptiveDifficultySystem:OnAdaptiveDifficultyCalculationChanged()
  if self.AdaptiveDifficultySystem_CPP == nil then
    _SP.Logger.LogError("s_CSM_BC_AdaptiveDifficultySystem:OnAdaptiveDifficultyCalculationChanged() AdaptiveDifficultySystem_CPP is nil")
    return
  end
  local BattleNum, WindowNum, AvgReactTime = self.AdaptiveDifficultySystem_CPP:GetCurrentCalculationState()
  local BattleNumData = {version = 1, value = BattleNum}
  _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.BattleNum, BattleNumData)
  local WindowNumData = {version = 1, value = WindowNum}
  _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.WindowNum, WindowNumData)
  local AvgReactTimeData = {version = 1, value = AvgReactTime}
  _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, _SP.DataManager.DataEnumTypeConfig.ECustomSettingID.AvgReactTime, AvgReactTimeData)
  _SP.GameSettingSystem:SaveCustomCommonSetting()
end

function s_CSM_BC_AdaptiveDifficultySystem:SetDisableOffensiveAssistSwitchCharacterAndUltimate(bDisable)
  if self.AdaptiveDifficultySystem_CPP == nil then
    self.AdaptiveDifficultySystem_CPP = _SP.GetSPGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  end
  if self.AdaptiveDifficultySystem_CPP ~= nil then
    self.AdaptiveDifficultySystem_CPP:SetDisableOffensiveAssistSwitchCharacterAndUltimate(bDisable)
  end
end

function s_CSM_BC_AdaptiveDifficultySystem:RequestShowChangeOffensiveAssistWindow()
  _SP.Logger.Log("s_CSM_BC_AdaptiveDifficultySystem:RequestShowChangeOffensiveAssistWindow() is called, but the feature has been removed, no action is taken.")
end

return s_CSM_BC_AdaptiveDifficultySystem
