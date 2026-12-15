local ScenarioComponentExecutor = _SP.LuaClass()
ScenarioComponentExecutor.ComponentEnum = {
  Character = 11,
  CameraBlendOut = 12,
  CameraDolly = 13,
  CameraPivot = 14,
  PlayerBinding = 15,
  CameraDefault = 16,
  SimpleCameraPivot = 17
}
ScenarioComponentExecutor.ComponentModNameList = {
  [ScenarioComponentExecutor.ComponentEnum.CameraBlendOut] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioCameraBlendOutComponent"
  },
  [ScenarioComponentExecutor.ComponentEnum.CameraDolly] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioCameraDollyComponent"
  },
  [ScenarioComponentExecutor.ComponentEnum.CameraPivot] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioCameraPivotComponent"
  },
  [ScenarioComponentExecutor.ComponentEnum.Character] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioCharacterComponent"
  },
  [ScenarioComponentExecutor.ComponentEnum.PlayerBinding] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioPlayerBindingComponent"
  },
  [ScenarioComponentExecutor.ComponentEnum.CameraDefault] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioCameraDefaultComponent"
  },
  [ScenarioComponentExecutor.ComponentEnum.SimpleCameraPivot] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/Component/ScenarioSimpleCameraPivotComponent"
  }
}
ScenarioComponentExecutor.ProcessStateEnum = {
  None = 1,
  Processing = 2,
  Finished = 3
}

function ScenarioComponentExecutor:OnConstruct(Player)
  self.Player = Player
  self.ScenarioModule = _SP.ModuleManager.CurrentModule.SubModules.ScenarioModule
  self.ScenarioSystem = self.ScenarioModule.SubSystems.ScenarioSys
  self.StatusEnum = self.ScenarioSystem.PlayerTemplate.StatusEnum
  self.Components = {}
  self.PlayerStatusFinishCallBack = {}
  self.PlayerStatus = self.ScenarioSystem.PlayerTemplate.StatusEnum.None
end

function ScenarioComponentExecutor:Tick(DeltaTime)
  for _, Component in pairs(self.Components) do
    if Component:IsNeedTick() then
      Component:Tick(DeltaTime)
    end
  end
  self:ProcessPlayerStatusFinishCallBack()
end

function ScenarioComponentExecutor:OnClear()
  self.ScenarioModule = nil
  self.ScenarioSystem = nil
  self.PlayerStatusFinishCallBack = nil
  if nil ~= self.Components then
    for _, Component in pairs(self.Components) do
      Component:OnClear()
    end
    self.Components = nil
  end
end

function ScenarioComponentExecutor:AddComponents(ComTypes)
  if nil == ComTypes then
    return
  end
  for _, ComponentType in pairs(ComTypes) do
    self:AddComponent(ComponentType)
  end
end

function ScenarioComponentExecutor:AddComponent(ComponentType)
  if self.Components[ComponentType] ~= nil then
    _SP.Logger.Log(string.format("ScenarioComponentExecutor:RegComponents fail ComponentType %s", ComponentType))
    return
  end
  local ComponentConfigData = self.ComponentModNameList[ComponentType]
  if nil ~= ComponentConfigData then
    local Component = require(ComponentConfigData.LuaFile).New(self.ScenarioModule, self)
    self.Components[ComponentType] = Component
  else
    _SP.Logger.Log(string.format("ScenarioComponentExecutor:RegComponents not found ComponentType %s", ComponentType))
  end
end

function ScenarioComponentExecutor:GetComponent(ComponentType)
  return self.Components[ComponentType]
end

function ScenarioComponentExecutor:OnPreCurrentNodeStart()
  for _, Component in pairs(self.Components) do
    Component:OnPreCurrentNodeStart()
  end
end

function ScenarioComponentExecutor:OnPostCurrentNodeEnd()
  for _, Component in pairs(self.Components) do
    Component:OnPostCurrentNodeEnd()
  end
end

function ScenarioComponentExecutor:OnPlayerStatusChange(NewPlayerStatus, StatusParams)
  self.PlayerStatus = NewPlayerStatus
  self:RegPlayerStatusFinishCallBack(NewPlayerStatus, StatusParams)
  for _, Component in pairs(self.Components) do
    Component:OnPlayerStatusChange()
  end
  self:ProcessPlayerStatusFinishCallBack()
end

function ScenarioComponentExecutor:RegPlayerStatusFinishCallBack(PlayerStatus, StatusParams)
  if self:IsSupportPlayerStatusFinishCallBack() == false or nil == StatusParams then
    return
  end
  self.PlayerStatusFinishCallBack[PlayerStatus] = {
    ExecuteObject = StatusParams.ExecuteObject,
    FinishCallBack = StatusParams.FinishCallBack,
    CallBackParam = StatusParams.CallBackParam,
    State = self.ProcessStateEnum.Processing
  }
end

function ScenarioComponentExecutor:ProcessPlayerStatusFinishCallBack()
  if self:IsSupportPlayerStatusFinishCallBack() == false then
    return
  end
  local CallBackData = self.PlayerStatusFinishCallBack[self.PlayerStatus]
  if nil ~= CallBackData and CallBackData.State == self.ProcessStateEnum.Processing and self:IsPlayerStatusProcessComplete() and nil ~= CallBackData.ExecuteObject and nil ~= CallBackData.FinishCallBack then
    CallBackData.State = self.ProcessStateEnum.Finished
    CallBackData.FinishCallBack(CallBackData.ExecuteObject, CallBackData.CallBackParam)
  end
end

function ScenarioComponentExecutor:IsSupportPlayerStatusFinishCallBack()
  if self.PlayerStatus == self.StatusEnum.TransitionIn or self.PlayerStatus == self.StatusEnum.TransitionOut then
    return true
  end
  return false
end

function ScenarioComponentExecutor:IsPlayerStatusProcessComplete()
  local AllDone = true
  for _, Component in pairs(self.Components) do
    if Component:IsPlayerStatusProcessComplete() == false then
      AllDone = false
      break
    end
  end
  return AllDone
end

return ScenarioComponentExecutor
