local s_CSM_CS_ControlSettings = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ExplicitInputMode_Hold = UE.ESPExplicitInputMode.Hold
local ExplicitInputMode_HoldLatch = UE.ESPExplicitInputMode.HoldLatch
local ExplicitInputMode_Toggle = UE.ESPExplicitInputMode.PressToggle
local ESettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID
local ESubSystemType = _SP.DataManager.DataEnumTypeConfig.ESubSystemType
local ESettingSaveLevel = _SP.DataManager.DataEnumTypeConfig.ESettingSaveLevel
local SprintSetting_Hold = 1
local SprintSetting_HoldLatch = 2
local SprintSetting_Toggle = 3
local DefaultCharacterSprintSetting = SprintSetting_HoldLatch
local DefaultVehicleSprintSetting = SprintSetting_Hold
local SprintSettingIDs = {
  ESettingID.CharacterSprintInputMode,
  ESettingID.VehicleSprintInputMode
}
local SprintSettingIDLookup = {
  [ESettingID.CharacterSprintInputMode] = true,
  [ESettingID.VehicleSprintInputMode] = true
}

local function ResolveExplicitInputMode(SettingValue)
  if SettingValue == SprintSetting_HoldLatch then
    return ExplicitInputMode_HoldLatch
  end
  if SettingValue == SprintSetting_Toggle then
    return ExplicitInputMode_Toggle
  end
  return ExplicitInputMode_Hold
end

function s_CSM_CS_ControlSettings:OnConstruct()
  self.SettingCalOptionHandle = _SP.GameSettingSystem:RegisterGameSettingCalOptionDelegate(self, self.CalOption)
  self.SettingChangeHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  self.PostureInputBehaviorSystem = _SP.GetSPGameSystem(UE.USPPostureInputBehaviorSystem.StaticClass())
end

function s_CSM_CS_ControlSettings:OnInitialize()
  self:RefreshPlayerControlSettings()
  self.bCanApplyPlayerControlSettings = false
end

function s_CSM_CS_ControlSettings:OnActive()
  self.bCanApplyPlayerControlSettings = true
  if not self:ApplyPlayerControlSettings("OnActive") then
    _SP.Logger.LogWarn("s_CSM_CS_ControlSettings:OnActive setting submission failed")
  end
end

local function GetSettingValueOrDefault(SettingID, DefaultValue)
  if not _SP.GameSettingSystem:HasInitialized() then
    return DefaultValue
  end
  local Value = _SP.GameSettingSystem:GetSettingValue(SettingID)
  if nil == Value then
    return DefaultValue
  end
  return Value
end

function s_CSM_CS_ControlSettings:CalOption(DefaultOption, LuaObj, OptionCallback)
  local Options = {}
  for _, SettingID in ipairs(SprintSettingIDs) do
    local DefaultSettingOption = DefaultOption and DefaultOption[SettingID]
    if nil ~= DefaultSettingOption then
      Options[SettingID] = {}
      _SP.DeepCopyTable(DefaultSettingOption, Options[SettingID])
    end
  end
  if nil ~= Options[ESettingID.CharacterSprintInputMode] then
    Options[ESettingID.CharacterSprintInputMode].Default = DefaultCharacterSprintSetting
  end
  if nil ~= Options[ESettingID.VehicleSprintInputMode] then
    Options[ESettingID.VehicleSprintInputMode].Default = DefaultVehicleSprintSetting
  end
  local Changes = _SP.GameSettingSystem:GetEmptySetting()
  local LocalVersion = _SP.GameSettingSystem:GetSettingSubVersion(ESubSystemType.Input, ESettingSaveLevel.Local) or 0
  local ServerVersion = _SP.GameSettingSystem:GetSettingSubVersion(ESubSystemType.Input, ESettingSaveLevel.Server) or 0
  Changes.sub_version = math.max(LocalVersion, ServerVersion)
  if LuaObj and OptionCallback then
    OptionCallback(LuaObj, ESubSystemType.Input, Options, Changes)
  end
end

function s_CSM_CS_ControlSettings:RefreshPlayerControlSettings()
  local CharacterSetting = GetSettingValueOrDefault(ESettingID.CharacterSprintInputMode, DefaultCharacterSprintSetting)
  local VehicleSetting = GetSettingValueOrDefault(ESettingID.VehicleSprintInputMode, DefaultVehicleSprintSetting)
  self.PlayerWalkInputMode = ExplicitInputMode_Toggle
  self.HorseWalkInputMode = ExplicitInputMode_Hold
  self.PlayerSprintInputMode = ResolveExplicitInputMode(CharacterSetting)
  self.HorseSprintInputMode = ResolveExplicitInputMode(VehicleSetting)
  self.FlyingHorseSprintInputMode = self.HorseSprintInputMode
  return true
end

function s_CSM_CS_ControlSettings:OnSettingChanged(ChangedSettingIDs)
  if self.bUpdatingSettingValue then
    return
  end
  for SettingID, bChanged in pairs(ChangedSettingIDs or {}) do
    if bChanged and SprintSettingIDLookup[SettingID] then
      self:RefreshPlayerControlSettings()
      if self.bCanApplyPlayerControlSettings and not self:ApplyPlayerControlSettings("SettingChanged") then
        _SP.Logger.LogWarn("s_CSM_CS_ControlSettings:OnSettingChanged runtime submission failed")
      end
      return
    end
  end
end

function s_CSM_CS_ControlSettings:SetSprintInputModeSetting(SettingID, InputMode, Context)
  local SettingValue
  if InputMode == ExplicitInputMode_Hold then
    SettingValue = SprintSetting_Hold
  elseif InputMode == ExplicitInputMode_HoldLatch then
    SettingValue = SprintSetting_HoldLatch
  elseif InputMode == ExplicitInputMode_Toggle then
    SettingValue = SprintSetting_Toggle
  else
    _SP.Logger.LogWarn("s_CSM_CS_ControlSettings:SetSprintInputModeSetting invalid mode: %s", tostring(InputMode))
    return false
  end
  if not _SP.GameSettingSystem:HasInitialized() then
    return false
  end
  self.bUpdatingSettingValue = true
  local bSettingSet = _SP.GameSettingSystem:SetSettingValue(SettingID, SettingValue, true)
  self.bUpdatingSettingValue = false
  if not bSettingSet then
    return false
  end
  self:RefreshPlayerControlSettings()
  if self.bCanApplyPlayerControlSettings and not self:ApplyPlayerControlSettings(Context) then
    _SP.Logger.LogWarn("s_CSM_CS_ControlSettings:SetSprintInputModeSetting runtime submission failed")
  end
  return true
end

function s_CSM_CS_ControlSettings:SetCharacterSprintInputMode(InputMode)
  return self:SetSprintInputModeSetting(ESettingID.CharacterSprintInputMode, InputMode, "CharacterSettingChanged")
end

function s_CSM_CS_ControlSettings:SetGroundVehicleSprintInputMode(InputMode)
  return self:SetSprintInputModeSetting(ESettingID.VehicleSprintInputMode, InputMode, "GroundVehicleSettingChanged")
end

function s_CSM_CS_ControlSettings:SetFlyingVehicleSprintInputMode(InputMode)
  return self:SetSprintInputModeSetting(ESettingID.VehicleSprintInputMode, InputMode, "FlyingVehicleSettingChanged")
end

function s_CSM_CS_ControlSettings:ApplyPlayerControlSettings(Context)
  if self.PostureInputBehaviorSystem == nil then
    self.PostureInputBehaviorSystem = _SP.GetSPGameSystem(UE.USPPostureInputBehaviorSystem.StaticClass())
  end
  if self.PostureInputBehaviorSystem == nil then
    _SP.Logger.LogWarn("s_CSM_CS_ControlSettings:ApplyPlayerControlSettings PostureInputBehaviorSystem is nil")
    return false
  end
  if nil == self.PlayerWalkInputMode or nil == self.HorseWalkInputMode or nil == self.PlayerSprintInputMode or nil == self.HorseSprintInputMode or nil == self.FlyingHorseSprintInputMode then
    _SP.Logger.LogWarn("s_CSM_CS_ControlSettings:ApplyPlayerControlSettings settings are not initialized")
    return false
  end
  Context = Context or "Unknown"
  _SP.Logger.LogFormat("s_CSM_CS_ControlSettings:Apply Context=%s PlayerWalkMode=%s HorseWalkMode=%s PlayerSprintMode=%s HorseSprintMode=%s FlyingHorseSprintMode=%s", Context, tostring(self.PlayerWalkInputMode), tostring(self.HorseWalkInputMode), tostring(self.PlayerSprintInputMode), tostring(self.HorseSprintInputMode), tostring(self.FlyingHorseSprintInputMode))
  local bApplied = self.PostureInputBehaviorSystem:ApplyExplicitInputModeOverrides(self.PlayerWalkInputMode, self.HorseWalkInputMode, self.PlayerSprintInputMode, self.HorseSprintInputMode, self.FlyingHorseSprintInputMode)
  _SP.Logger.LogFormat("s_CSM_CS_ControlSettings:Apply Context=%s Result=%s", Context, tostring(bApplied))
  return bApplied
end

function s_CSM_CS_ControlSettings:OnUnInitialize()
  if self.SettingCalOptionHandle ~= nil then
    _SP.GameSettingSystem:UnRegisterGameSettingCalOptionDelegate(self.SettingCalOptionHandle)
    self.SettingCalOptionHandle = nil
  end
  if nil ~= self.SettingChangeHandle then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangeHandle)
    self.SettingChangeHandle = nil
  end
  self.PlayerWalkInputMode = nil
  self.HorseWalkInputMode = nil
  self.PlayerSprintInputMode = nil
  self.HorseSprintInputMode = nil
  self.FlyingHorseSprintInputMode = nil
  self.bCanApplyPlayerControlSettings = false
  self.PostureInputBehaviorSystem = nil
end

return s_CSM_CS_ControlSettings
