local s_BW_Vehicles_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_Vehicles_Manager:OnConstruct()
  _SP.Logger.Log(string.format("s_BW_Vehicles_Manager:OnConstruct: [%d]", tonumber(UE.USPGlobalTimeSystem:GetSPFrameCounter())))
end

function s_BW_Vehicles_Manager:OnInitialize()
  _SP.Logger.Log(string.format("s_BW_Vehicles_Manager:OnInitialize: [%d]", tonumber(UE.USPGlobalTimeSystem:GetSPFrameCounter())))
  local VehiclesManager = self:GetSPVehiclesManager()
  if nil ~= VehiclesManager then
    VehiclesManager:RegisterPhysicsCallback()
  end
end

function s_BW_Vehicles_Manager:OnCoreTick(DeltaTime)
end

function s_BW_Vehicles_Manager:OnUnInitialize()
  _SP.Logger.Log(string.format("s_BW_Vehicles_Manager:OnUnInitialize: [%d]", tonumber(UE.USPGlobalTimeSystem:GetSPFrameCounter())))
  local VehiclesManager = self:GetSPVehiclesManager()
  if nil ~= VehiclesManager then
    VehiclesManager:UnregisterPhysicsCallback()
  end
end

function s_BW_Vehicles_Manager:GetSPVehiclesManager()
  local VehiclesManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPVehiclesManager.StaticClass())
  if nil == VehiclesManager then
    _SP.Logger.LogError(string.format("s_BW_Vehicles_Manager:GetSPVehiclesManager:: VehiclesManager is nil."))
  end
  return VehiclesManager
end

return s_BW_Vehicles_Manager
