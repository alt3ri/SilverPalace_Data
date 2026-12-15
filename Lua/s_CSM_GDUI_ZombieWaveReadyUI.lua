local s_CSM_GDUI_ZombieWaveReadyUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GDUI_ZombieWaveReadyUI:OnConstruct(waitingList)
  self.CurDungeonId = 0
end

function s_CSM_GDUI_ZombieWaveReadyUI:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ZombieWaveReadyUI
  })
end

function s_CSM_GDUI_ZombieWaveReadyUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_GDUI_ZombieWaveReadyUI:OnActive()
end

function s_CSM_GDUI_ZombieWaveReadyUI:OnClear(waitingList)
end

function s_CSM_GDUI_ZombieWaveReadyUI:OnUnInitialize()
end

function s_CSM_GDUI_ZombieWaveReadyUI:OnSystemFunctionActive(Params)
  local ParamsVars = Params.ActiveParams.active_reason
  self.CurDungeonId = ParamsVars[1]
  if self.CurDungeonId then
    self:InitData()
    self.ParentSubModule:OpenWidget("UMG_ReadyUI")
    self.HandleProxy:OnSystemFunctionActiveFinish()
  else
    _SP.Logger.LogError("s_CSM_GDUI_ZombieWaveReadyUI:OnSystemFuncActive    CurDungeonId is nil")
  end
end

function s_CSM_GDUI_ZombieWaveReadyUI:OnSystemFunctionDeActive(Params)
  self.ParentSubModule:CloseWidget("UMG_ReadyUI")
  self.HandleProxy:OnSystemFunctionDeActiveFinish()
end

function s_CSM_GDUI_ZombieWaveReadyUI:InitData()
end

function s_CSM_GDUI_ZombieWaveReadyUI:GetCurDungeonID()
  return self.CurDungeonId
end

function s_CSM_GDUI_ZombieWaveReadyUI:EnterFight()
  local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
  if RepeatableDungeonSystemModule then
    RepeatableDungeonSystemModule:CheckEnterDungeonCondition(self.CurDungeonId, true, true)
  end
end

function s_CSM_GDUI_ZombieWaveReadyUI:CloseThisWidget()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

return s_CSM_GDUI_ZombieWaveReadyUI
