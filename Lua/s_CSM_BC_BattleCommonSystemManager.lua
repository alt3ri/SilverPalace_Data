local s_CSM_BC_BattleCommonSystemManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BC_BattleCommonSystemManager:OnConstruct(WaitingList)
  self.ConstructSystemList = {}
  self.ConstructLoadedSysCount = 0
  self.ConstructLoadingEventID = 0
  self.ConstructSystemList[#self.ConstructSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPNiagaraManagerSystem.StaticClass())
  self.ConstructSystemList[#self.ConstructSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAttackSystem.StaticClass())
  self.ConstructSystemList[#self.ConstructSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBuffSystem.StaticClass())
  self.ConstructSystemList[#self.ConstructSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBlockDefenseManageSystem.StaticClass())
  self.ConstructSystemList[#self.ConstructSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSkillManageSystem.StaticClass())
  self.ConstructSystemList[#self.ConstructSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameActionSystem.StaticClass())
  self.ConstructSystemList[#self.ConstructSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSummonedManager.StaticClass())
  self.ConstructSystemList[#self.ConstructSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleFlowCollector.StaticClass())
  self.ConstructSystemList[#self.ConstructSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleRecorder.StaticClass())
  self.ConstructSystemList[#self.ConstructSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleVerifyReporter.StaticClass())
  self.ConstructLoadingEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleCommonSystemLoaded, self, self.OnConstructSystemLoaded)
  local EnterExitBattleSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPEnterExitBattleSystem.StaticClass())
  if EnterExitBattleSystem then
    local CurrentModuleType = _SP.SceneManager:GetCurrentModuleType()
    local bPrewarmOnSkillAssemble = CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster or CurrentModuleType == _SP.CommonDefine.ModuleType.Dungeon
    EnterExitBattleSystem:SetPrewarmOnSkillAssemble(bPrewarmOnSkillAssemble)
  else
    _SP.Logger.LogError("s_CSM_BC_BattleCommonSystemManager:OnConstruct() EnterExitBattleSystem == nil")
  end
  self.ConstructWaitingHandle = WaitingList:RegisterWaitingList("BattleCommonConstructLoad")
  for idx, Sys in pairs(self.ConstructSystemList) do
    if nil == Sys then
      _SP.Logger.LogError("s_CSM_BC_BattleCommonSystemManager:OnConstruct() System == nil")
      self.ConstructLoadedSysCount = self.ConstructLoadedSysCount + 1
    else
      Sys:LuaCallInitSystem(idx)
    end
  end
  self:HandleAllConstructSystemLoaded()
end

function s_CSM_BC_BattleCommonSystemManager:OnConstructSystemLoaded(InSysIdx)
  self.ConstructLoadedSysCount = self.ConstructLoadedSysCount + 1
  self:HandleAllConstructSystemLoaded()
end

function s_CSM_BC_BattleCommonSystemManager:HandleAllConstructSystemLoaded()
  if self.ConstructWaitingHandle and self.ConstructLoadedSysCount >= #self.ConstructSystemList then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ConstructLoadingEventID)
    self.ConstructLoadingEventID = 0
    self.ConstructWaitingHandle:OnWaitingOver()
    self.ConstructWaitingHandle = nil
  end
end

function s_CSM_BC_BattleCommonSystemManager:OnInitialize(WaitingList)
  self.BattleCommonSystemList = {}
  self.LoadedSysCount = 0
  self.LoadingStateChangeEventID = 0
  self.BattleCommonSystemList[#self.BattleCommonSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  self.BattleCommonSystemList[#self.BattleCommonSystemList + 1] = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPShieldManageSystem.StaticClass())
  self.LoadingStateChangeEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleCommonSystemLoaded, self, self.OnBattleCommonSystemLoaded)
  self.InitWaitingConfigHandle = WaitingList:RegisterWaitingList("BattleCommonSysListLoad")
  for idx, BattleCommonSys in pairs(self.BattleCommonSystemList) do
    if nil == BattleCommonSys then
      _SP.Logger.LogError("s_CSM_BC_BattleCommonSystemManager:OnInitialize() BattleCommonSys == nil")
      self.LoadedSysCount = self.LoadedSysCount + 1
    else
      BattleCommonSys:LuaCallInitSystem(idx)
    end
  end
  self:HandleAllBattleCommonSystemLoaded()
end

function s_CSM_BC_BattleCommonSystemManager:OnUnInitialize()
  for i = #self.BattleCommonSystemList, 1, -1 do
    if self.BattleCommonSystemList[i] == nil then
      _SP.Logger.LogError("s_CSM_BC_BattleCommonSystemManager:OnUnInitialize() BattleCommonSys == nil")
    else
      self.BattleCommonSystemList[i]:LuaCallResetSystem()
    end
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.LoadingStateChangeEventID)
  for i = #self.ConstructSystemList, 1, -1 do
    if nil == self.ConstructSystemList[i] then
      _SP.Logger.LogError("s_CSM_BC_BattleCommonSystemManager:OnUnInitialize() ConstructSystem == nil")
    else
      self.ConstructSystemList[i]:LuaCallResetSystem()
    end
  end
  if 0 ~= self.ConstructLoadingEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ConstructLoadingEventID)
    self.ConstructLoadingEventID = 0
  end
  self.LoadedSysCount = 0
  self.ConstructLoadedSysCount = 0
  self:UnRegisterDelegates()
end

function s_CSM_BC_BattleCommonSystemManager:RegisterDelegates()
  local AdaptiveDifficultySystem = self.ParentSubModule:GetAdaptiveDifficultySystem()
  if AdaptiveDifficultySystem then
    AdaptiveDifficultySystem:RegisterAdaptiveDifficultySystem()
  else
    _SP.Logger.LogError("s_CSM_BC_BattleCommonSystemManager:RegisterDelegates() AdaptiveDifficultySystem is nil")
  end
  local BattleVerifyReport = self.ParentSubModule:GetBattleVerifyReportSystem()
  if BattleVerifyReport then
    BattleVerifyReport:RegisterBattleVerifyReport()
  else
    _SP.Logger.LogError("s_CSM_BC_BattleCommonSystemManager:RegisterDelegates() BattleVerifyReport is nil")
  end
end

function s_CSM_BC_BattleCommonSystemManager:UnRegisterDelegates()
  local AdaptiveDifficultySystem = self.ParentSubModule:GetAdaptiveDifficultySystem()
  if AdaptiveDifficultySystem then
    AdaptiveDifficultySystem:UnRegisterAdaptiveDifficultySystem()
  else
    _SP.Logger.LogError("s_CSM_BC_BattleCommonSystemManager:UnRegisterDelegates() AdaptiveDifficultySystem is nil")
  end
  local BattleVerifyReport = self.ParentSubModule:GetBattleVerifyReportSystem()
  if BattleVerifyReport then
    BattleVerifyReport:UnRegisterBattleVerifyReport()
  else
    _SP.Logger.LogError("s_CSM_BC_BattleCommonSystemManager:UnRegisterDelegates() BattleVerifyReport is nil")
  end
end

function s_CSM_BC_BattleCommonSystemManager:OnBattleCommonSystemLoaded(InSysIdx)
  self.LoadedSysCount = self.LoadedSysCount + 1
  self:HandleAllBattleCommonSystemLoaded()
end

function s_CSM_BC_BattleCommonSystemManager:HandleAllBattleCommonSystemLoaded()
  if self.InitWaitingConfigHandle and self.LoadedSysCount >= #self.BattleCommonSystemList then
    self.InitWaitingConfigHandle:OnWaitingOver()
    _SP.Logger.Log("s_CSM_BC_cManager:HandleAllBattleCommonSystemLoaded()")
    self.InitWaitingConfigHandle = nil
    self:PostAllBattleCommonSystemLoaded()
  end
end

function s_CSM_BC_BattleCommonSystemManager:PostAllBattleCommonSystemLoaded()
  self:RegisterDelegates()
  local AdaptiveDifficultySystem = self.ParentSubModule:GetAdaptiveDifficultySystem()
  if AdaptiveDifficultySystem then
    AdaptiveDifficultySystem:HandleInitAdaptiveDifficultySystem()
  else
    _SP.Logger.LogError("s_CSM_BC_BattleCommonSystemManager:PostAllBattleCommonSystemLoaded() AdaptiveDifficultySystem is nil")
  end
end

return s_CSM_BC_BattleCommonSystemManager
