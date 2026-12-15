local HitFeelSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local ShakeStrengthDivisor = 100

function HitFeelSystem:OnInitialize()
  self.profileName = "g_HitFeelSystem"
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  self.CPPHitFeelPlatformSystem = GameSystemManager:GetGameSystem(UE.USPHitFeelPlatformSystem.StaticClass())
  if not self.SettingChangeHandle then
    self.SettingChangeHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  end
end

function HitFeelSystem:OnUnInitialize()
  if self.SettingChangeHandle then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangeHandle)
    self.SettingChangeHandle = nil
  end
  self.CPPHitFeelPlatformSystem = nil
end

function HitFeelSystem:OnSettingChanged(changed_setting_id)
  for SettingID, bChanged in pairs(changed_setting_id) do
    if true == bChanged then
      local SettingValue = _SP.GameSettingSystem:GetSettingValue(SettingID)
      if nil == SettingValue then
        _SP.Logger.LogWarn("HitFeelSystem: setting %d has no value yet, skipped", SettingID)
      else
        self:ProcessSettingValue(SettingID, SettingValue)
      end
    end
  end
end

function HitFeelSystem:ProcessSettingValue(SettingID, SettingValue)
  local ESettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID
  if SettingID == ESettingID.CameraShakeStrength and self.CPPHitFeelPlatformSystem then
    self.CPPHitFeelPlatformSystem:SetPlayerShakeScale(SettingValue / ShakeStrengthDivisor)
  end
end

return HitFeelSystem
