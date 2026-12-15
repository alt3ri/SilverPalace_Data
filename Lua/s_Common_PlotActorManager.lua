local s_Common_PlotActorManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_PlotActorManager:GetPlotActorManager(...)
  local PlotActorManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == PlotActorManager then
    _SP.Logger.Log(string.format("s_Common_PlotActorManager USPPlotActorManagerSystem is nil"))
    return
  end
  return PlotActorManager
end

function s_Common_PlotActorManager:OnConstruct(waitingList)
  self.SystemConfigLoadWaitingHandle = waitingList:RegisterWaitingList("PlotActorManager_SystemConfig")
  self.SystemConfigLoadedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPlotActorSystemConfigLoaded, self, self.OnConfigLoaded)
  local configPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PlotActorManagerSystemConfig, "SystemConfigPath")
  self:GetPlotActorManager():SetSystemConfigPath(configPath)
  self:GetPlotActorManager():AsyncLoadPlotActorManagerSystemConfig()
end

function s_Common_PlotActorManager:OnConfigLoaded()
  if self.SystemConfigLoadWaitingHandle ~= nil then
    self.SystemConfigLoadWaitingHandle:OnWaitingOver()
    self.SystemConfigLoadWaitingHandle = nil
  end
end

function s_Common_PlotActorManager:IsReady()
  return self:GetPlotActorManager():IsSystemReady()
end

function s_Common_PlotActorManager:OnCoreTick(DeltaTime)
end

function s_Common_PlotActorManager:PreOrderAll(...)
  self:GetPlotActorManager():PreOrderAllPlotActors()
end

function s_Common_PlotActorManager:OnInitialize(waitingList)
end

function s_Common_PlotActorManager:OnUnInitialize()
  if self.SystemConfigLoadedEventID ~= nil and self.SystemConfigLoadedEventID > 0 then
    _SP.CppEventCenter:UnRegisterCppEvent(self.SystemConfigLoadedEventID)
  end
  self.SystemConfigLoadedEventID = nil
end

function s_Common_PlotActorManager:OnClear(waitingList)
  if self.SystemConfigLoadWaitingHandle ~= nil then
    self.SystemConfigLoadWaitingHandle:OnWaitingOver()
    self.SystemConfigLoadWaitingHandle = nil
  end
  self:GetPlotActorManager():OnSubModuleClear()
end

function s_Common_PlotActorManager:EnterTimeDilation(...)
  self:GetPlotActorManager():EnterTimeDilation()
end

function s_Common_PlotActorManager:CancelTimeDilation(...)
  self:GetPlotActorManager():CancelTimeDilation()
end

return s_Common_PlotActorManager
