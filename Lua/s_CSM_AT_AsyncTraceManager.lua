local s_CSM_AT_AsyncTraceManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AT_AsyncTraceManager:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_CSM_AT_AsyncTraceManager:OnConstruct"))
end

function s_CSM_AT_AsyncTraceManager:OnInitialize(WaitingList)
  _SP.Logger.Log(string.format("s_CSM_AT_AsyncTraceManager:OnInitialize"))
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
  self.SystemConfigLoadID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPAsyncTraceSystemConfigLoaded, self, self.CPPCallBack_OnSystemConfigLoaded)
  local AYSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAsyncTraceManager.StaticClass())
  if nil == AYSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AT_AsyncTraceManager:OnConstruct ATManager not found"))
    return
  end
  AYSystem:InitSystemConfig(self.ParentSubModule.SubModuleConfig.AsyncTraceSystemConfig)
  self.WaitingListHandle = WaitingList:RegisterWaitingList("AsyncTraceSystem")
end

function s_CSM_AT_AsyncTraceManager:OnUnInitialize()
  _SP.Logger.Log(string.format("s_CSM_AT_AsyncTraceManager:OnUnInitialize"))
  _SP.CppEventCenter:UnRegisterCppEvent(self.SystemConfigLoadID)
  _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
  self.DynamicScaleChangeEventID = nil
end

function s_CSM_AT_AsyncTraceManager:CPPCallBack_OnSystemConfigLoaded()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_AT_AsyncTraceManager:AsyncLineTraceByChannel(HitTypes, SPAsyncTraceType, Start, End, Velocity)
  local AYSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAsyncTraceManager.StaticClass())
  if nil == AYSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AT_AsyncTraceManager:AsyncLineTraceByChannel ATManager not found"))
    return
  end
  AYSystem:AsyncLineTraceByChannel(HitTypes, SPAsyncTraceType, Start, End, Velocity)
end

function s_CSM_AT_AsyncTraceManager:AsyncSweepByChannel(HitTypes, SPAsyncTraceType, Start, End, Velocity, Rot, SweepShape, Extent)
  local AYSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAsyncTraceManager.StaticClass())
  if nil == AYSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AT_AsyncTraceManager:AsyncSweepByChannel ATManager not found"))
    return
  end
  AYSystem:AsyncSweepByChannel(HitTypes, SPAsyncTraceType, Start, End, Velocity, Rot, SweepShape, Extent)
end

function s_CSM_AT_AsyncTraceManager:SetChaosEnable(bEnable)
  local AYSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAsyncTraceManager.StaticClass())
  if nil == AYSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AT_AsyncTraceManager:AsyncSweepByChannel ATManager not found"))
    return
  end
  AYSystem:SetChaosEnable(bEnable)
end

function s_CSM_AT_AsyncTraceManager:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local LevelConfig
  local PlatformConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil ~= PlatformConfig then
    LevelConfig = PlatformConfig[ScaleLevel]
    if nil == LevelConfig then
      _SP.Logger.LogWarn(string.format("[AsyncTrace] Not found %d scale platform config, Use default config", ScaleLevel))
    end
  else
    _SP.Logger.LogWarn(string.format("[AsyncTrace] Not found %d scale platform config, Use default config ", ScalePlatform))
  end
  if nil == LevelConfig then
    LevelConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[-1]
  end
  self.bChaosEnable = LevelConfig.ChaosEnable
  self:SetChaosEnable(self.bChaosEnable)
end

return s_CSM_AT_AsyncTraceManager
