local s_CSM_H_HorseInstanceManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local DefaultSkinID = 999

local function GetDefaultHorseSkinID(self, PawnID)
  if self.RoleManager == nil or type(self.RoleManager.GetHeroDefaultSkinID) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:GetDefaultHorseSkinID unavailable, fallback to %d", DefaultSkinID)
    return DefaultSkinID
  end
  return self.RoleManager:GetHeroDefaultSkinID(PawnID)
end

function s_CSM_H_HorseInstanceManager:OnConstruct(waitingList)
  self.InitialHorsePawnID = nil
  self.InitialHorseSkinID = nil
  self.bCreateRequested = false
  self.bHorseInstanceCreated = false
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == self.RoleManager then
    _SP.Logger.LogError("s_CSM_H_HorseInstanceManager:OnInitialize RoleManager is nil")
    return
  end
  self.VehiclePawnCreatedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnVehiclePawnCreated, self, self.OnHorseInstanceCreated)
  if not self.VehiclePawnCreatedHandle then
    _SP.Logger.LogError("s_CSM_H_HorseInstanceManager:OnInitialize RegisterCppEvent failed")
  else
    _SP.Logger.Log("[Horse][Instance] Vehicle event registered")
  end
end

function s_CSM_H_HorseInstanceManager:OnInitialize(waitingList)
  _SP.Logger.LogFormat("[Horse][Instance] Initialize | Created=%s CreateRequested=%s", tostring(self.bHorseInstanceCreated), tostring(self.bCreateRequested))
  if not self.bHorseInstanceCreated and not self.bCreateRequested then
    _SP.Logger.Log("[Horse][Instance] Initialize requests default horse")
    self:ChangeHorseSkin(nil)
  else
    _SP.Logger.Log("[Horse][Instance] Initialize skips default horse request")
  end
end

function s_CSM_H_HorseInstanceManager:OnUnInitialize()
  if self.VehiclePawnCreatedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.VehiclePawnCreatedHandle)
    self.VehiclePawnCreatedHandle = nil
  end
end

function s_CSM_H_HorseInstanceManager:ChangeHorseSkin(PawnID, SkinID)
  local InputPawnID = PawnID
  local InputSkinID = SkinID
  if self.RoleManager == nil then
    _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:ChangeHorseSkin RoleManager is nil")
    return false
  end
  PawnID = PawnID or self.SubModuleConfig.DefaultHorsePawnID
  if type(PawnID) ~= "number" or PawnID <= 0 or 0 ~= PawnID % 1 then
    _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:ChangeHorseSkin invalid PawnID: %s", tostring(PawnID))
    return false
  end
  SkinID = SkinID or GetDefaultHorseSkinID(self, PawnID)
  if type(SkinID) ~= "number" or SkinID <= 0 or 0 ~= SkinID % 1 then
    _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:ChangeHorseSkin invalid SkinID: %s", tostring(SkinID))
    return false
  end
  if self.bCreateRequested then
    _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:ChangeHorseSkin rejected while creation is in progress PawnID=%d SkinID=%d", PawnID, SkinID)
    return false
  end
  _SP.Logger.LogFormat("[Horse][Instance] Change request | InputPawnID=%s InputSkinID=%s PawnID=%d SkinID=%d Created=%s", tostring(InputPawnID), tostring(InputSkinID), PawnID, SkinID, tostring(self.bHorseInstanceCreated))
  if not self.bHorseInstanceCreated then
    self.InitialHorsePawnID = PawnID
    self.InitialHorseSkinID = SkinID
    self.bCreateRequested = true
    _SP.Logger.LogFormat("[Horse][Instance] Create vehicle | PawnID=%d SkinID=%d", PawnID, SkinID)
    local bAccepted = self.RoleManager:RequestCreateVehicle(PawnID, SkinID)
    if bAccepted then
      _SP.Logger.Log("s_CSM_H_HorseInstanceManager:ChangeHorseSkin create request accepted PawnID=%d SkinID=%d", PawnID, SkinID)
    else
      self.bCreateRequested = false
      _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:ChangeHorseSkin create request rejected PawnID=%d SkinID=%d", PawnID, SkinID)
    end
    return bAccepted
  end
  _SP.Logger.LogFormat("[Horse][Instance] Change existing vehicle skin | PawnID=%d SkinID=%d", PawnID, SkinID)
  if self.InitialHorsePawnID ~= PawnID then
    _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:ChangeHorseSkin rejected PawnID changed from %d to %d", self.InitialHorsePawnID, PawnID)
    return false
  end
  if type(self.RoleManager.RequestChangeVehicleSkin) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:ChangeHorseSkin RequestChangeVehicleSkin unavailable")
    return false
  end
  local bAccepted = self.RoleManager:RequestChangeVehicleSkin(SkinID)
  if bAccepted then
    _SP.Logger.Log("s_CSM_H_HorseInstanceManager:ChangeHorseSkin skin change request accepted PawnID=%d SkinID=%d", PawnID, SkinID)
  else
    _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:ChangeHorseSkin skin change request rejected PawnID=%d SkinID=%d", PawnID, SkinID)
  end
  return bAccepted
end

function s_CSM_H_HorseInstanceManager:OnHorseInstanceCreated(InstanceEvent)
  _SP.Logger.LogFormat("[Horse][Instance] Vehicle event | Event=%s Created=%s CreateRequested=%s", tostring(InstanceEvent), tostring(self.bHorseInstanceCreated), tostring(self.bCreateRequested))
  if InstanceEvent == UE.EVehicleInstanceEvent.InitializeSucceeded then
    self.bCreateRequested = false
    self.bHorseInstanceCreated = true
    _SP.Logger.Log("s_CSM_H_HorseInstanceManager:OnHorseInstanceCreated initialize success")
  elseif InstanceEvent == UE.EVehicleInstanceEvent.InitializeFailed then
    self.bCreateRequested = false
    self.bHorseInstanceCreated = false
    _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:OnHorseInstanceCreated initialize failed")
  elseif InstanceEvent == UE.EVehicleInstanceEvent.SkinChangeSucceeded then
    _SP.Logger.Log("s_CSM_H_HorseInstanceManager:OnHorseInstanceCreated skin change success")
  elseif InstanceEvent == UE.EVehicleInstanceEvent.SkinChangeFailed then
    _SP.Logger.LogWarn("s_CSM_H_HorseInstanceManager:OnHorseInstanceCreated skin change failed")
  else
    _SP.Logger.LogWarn(string.format("[Horse][Instance] Vehicle event ignored | Event=%s", tostring(InstanceEvent)))
  end
end

return s_CSM_H_HorseInstanceManager
