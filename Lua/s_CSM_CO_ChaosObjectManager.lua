local s_CSM_CO_ChaosObjectManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CO_ChaosObjectManager:OnConstruct()
  _SP.Logger.Log(string.format("s_CSM_CO_ChaosObjectManager:OnConstruct"))
end

function s_CSM_CO_ChaosObjectManager:OnInitialize(WaitingList)
  _SP.Logger.Log(string.format("s_CSM_CO_ChaosObjectManager:OnInitialize"))
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
  self.SystemConfigLoadID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPChaosObjectSystemConfigLoaded, self, self.CPPCallBack_OnSystemConfigLoaded)
  local COSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPChaosObjectManager.StaticClass())
  if nil == COSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_CO_ChaosObjectManager:OnConstruct COManager not found"))
    return
  end
  COSystem:InitSystemConfig(self.ParentSubModule.SubModuleConfig.ChaosObjectSystemConfig)
  self.WaitingListHandle = WaitingList:RegisterWaitingList("ChaosObjectManager")
end

function s_CSM_CO_ChaosObjectManager:OnUnInitialize()
  _SP.Logger.Log(string.format("s_CSM_AT_AsyncTraceManager:OnUnInitialize"))
  _SP.CppEventCenter:UnRegisterCppEvent(self.SystemConfigLoadID)
  _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
  self.DynamicScaleChangeEventID = nil
end

function s_CSM_CO_ChaosObjectManager:CPPCallBack_OnSystemConfigLoaded()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_CO_ChaosObjectManager:PrepareChaosObjectActor(InTemplateID)
  _SP.Logger.Log(string.format("s_CSM_AT_AsyncTraceManager:PrepareChaosObjectActor"))
  local COSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPChaosObjectManager.StaticClass())
  if nil == COSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_CO_ChaosObjectManager:OnConstruct COManager not found"))
    return
  end
  COSystem:PrepareChaosObjectActor(InTemplateID)
end

function s_CSM_CO_ChaosObjectManager:CreateChaosObjectActor(InTransform, InTemplateID)
  _SP.Logger.Log(string.format("s_CSM_AT_AsyncTraceManager:CreateChaosObjectActor"))
  local COSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPChaosObjectManager.StaticClass())
  if nil == COSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_CO_ChaosObjectManager:OnConstruct COManager not found"))
    return
  end
  COSystem:CreateChaosObjectActor(InTransform, InTemplateID)
end

function s_CSM_CO_ChaosObjectManager:SetChaosEnable(bEnable)
  local COSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPChaosObjectManager.StaticClass())
  if nil == COSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_CO_ChaosObjectManager:SetChaosEnable COManager not found"))
    return
  end
  COSystem:SetChaosEnable(bEnable)
end

function s_CSM_CO_ChaosObjectManager:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local LevelConfig
  local PlatformConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil ~= PlatformConfig then
    LevelConfig = PlatformConfig[ScaleLevel]
    if nil == LevelConfig then
      _SP.Logger.LogWarn(string.format("[ChaosObject] Not found %d scale platform config, Use default config", ScaleLevel))
    end
  else
    _SP.Logger.LogWarn(string.format("[ChaosObject] Not found %d scale platform config, Use default config ", ScalePlatform))
  end
  if nil == LevelConfig then
    LevelConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[-1]
  end
  self.bChaosEnable = LevelConfig.ChaosEnable
  self:SetChaosEnable(self.bChaosEnable)
end

return s_CSM_CO_ChaosObjectManager
