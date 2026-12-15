local LockSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local TargetPreferencePresets = {
  "DefaultSoftLock",
  "DistanceFirst",
  "CharacterFirst",
  "CameraFirst",
  "InputFirst"
}

function LockSystem:OnInitialize()
  self.profileName = "g_LockSystem"
  self.CPPLockTargetSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLockTargetSystem.StaticClass())
  if not self.SettingChangeHandle then
    self.SettingChangeHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  end
end

function LockSystem:OnUnInitialize()
  if self.SettingChangeHandle then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangeHandle)
    self.SettingChangeHandle = nil
  end
  self.CPPLockTargetSystem = nil
end

function LockSystem:OnSettingChanged(changed_setting_id)
  for k, v in pairs(changed_setting_id) do
    if true == v then
      local setting_val = _SP.GameSettingSystem:GetSettingValue(k)
      if setting_val then
        self:ProcessSettingValue(k, setting_val)
      end
    end
  end
end

function LockSystem:ProcessSettingValue(SettingID, SettingValue)
  local typeConfig = _SP.DataManager.DataEnumTypeConfig
  if SettingID == typeConfig.ESettingID.BattleCameraCorrection then
    if self.CPPLockTargetSystem then
      self.CPPLockTargetSystem:EnableSoftLockCorrectCamera(1 == SettingValue and true or false)
    end
  elseif SettingID == typeConfig.ESettingID.LockEnhance then
    if self.CPPLockTargetSystem then
      self.CPPLockTargetSystem:EnableEnhancedHardLock(1 == SettingValue and true or false)
    end
  elseif SettingID == typeConfig.ESettingID.TargetPreference then
    local PresetName = TargetPreferencePresets[SettingValue]
    if nil == PresetName then
      PresetName = TargetPreferencePresets[1]
      _SP.Logger.LogWarn("g_LockSystem: TargetPreference value %s has no preset, falling back to %s", tostring(SettingValue), PresetName)
    end
    if self.CPPLockTargetSystem then
      self.CPPLockTargetSystem:SetSoftLockPreferencePreset(PresetName)
    end
  elseif SettingID == typeConfig.ESettingID.BeHitCameraTurn then
    if self.CPPLockTargetSystem then
      self.CPPLockTargetSystem:SetPlayerBeHitFocusSoftLockEnabled(1 == SettingValue and true or false)
    end
  elseif SettingID == typeConfig.ESettingID.OffscreenEnemyTurn and self.CPPLockTargetSystem then
    self.CPPLockTargetSystem:EnableOffscreenAutoFocus(1 == SettingValue and true or false)
  end
end

function LockSystem:EnableEnhancedHardLock(bEnable)
  if self.CPPLockTargetSystem then
    self.CPPLockTargetSystem:EnableEnhancedHardLock(bEnable)
  end
end

function LockSystem:LockEnhance(bEnable)
  self:EnableEnhancedHardLock(bEnable)
end

function LockSystem:GetLockData()
  if self.CPPLockTargetSystem then
    return self.CPPLockTargetSystem:GetLockData()
  end
end

function LockSystem:GetLockedTarget()
  if self.CPPLockTargetSystem then
    return self.CPPLockTargetSystem:K2_GetLockedTarget()
  end
end

function LockSystem:SetHardLockTarget(Target, SocketName)
  if self.CPPLockTargetSystem then
    self.CPPLockTargetSystem:K2_SetHardLockTarget(Target, SocketName or "")
  end
end

return LockSystem
