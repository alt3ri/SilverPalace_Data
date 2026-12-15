local s_CSM_GE_SystemManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local GE_SYSTEM_GUID = 10001

function s_CSM_GE_SystemManager:OnConstruct(WaitingList)
  self.GameEffectSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UGameEffectSystem.StaticClass())
  if self.GameEffectSystem == nil then
    _SP.Logger.LogError("s_CSM_GE_SystemManager:OnConstruct GameEffectSystem is nil")
    return
  end
  self.ConstructWaitingHandle = WaitingList:RegisterWaitingList("GameEffectSystem_Construct")
  self.ConstructLoadingEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleCommonSystemLoaded, self, self.OnSystemLoaded)
  self.GameEffectSystem:LuaCallInitSystem(GE_SYSTEM_GUID)
end

function s_CSM_GE_SystemManager:OnSystemLoaded(InSysIdx)
  if InSysIdx ~= GE_SYSTEM_GUID then
    return
  end
  if self.ConstructLoadingEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ConstructLoadingEventID)
    self.ConstructLoadingEventID = nil
  end
  if self.ConstructWaitingHandle then
    self.ConstructWaitingHandle:OnWaitingOver()
    self.ConstructWaitingHandle = nil
  end
end

function s_CSM_GE_SystemManager:OnInitialize()
end

function s_CSM_GE_SystemManager:OnUnInitialize()
  if self.ConstructLoadingEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ConstructLoadingEventID)
    self.ConstructLoadingEventID = nil
  end
  if self.GameEffectSystem then
    self.GameEffectSystem:LuaCallResetSystem()
    self.GameEffectSystem = nil
  end
end

return s_CSM_GE_SystemManager
