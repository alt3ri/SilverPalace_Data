local s_CSM_AS_AudioStateEventSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_AS_AudioStateEventSystem:OnConstruct(waitingList)
end

function s_CSM_AS_AudioStateEventSystem:OnInitialize(waitingList)
  self.EnableLog = false
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    self.OnScenarioWorldStateChangedID = ScenarioSys.MultiCastDelegate_OnScenarioWorldStateChanged:Register(self, self.OnScenarioWorldStateChanged)
  end
end

function s_CSM_AS_AudioStateEventSystem:OnActive()
  local MainModule = self.ParentSubModule.MainModule
  if nil == MainModule then
    return
  end
  local AudioModule = MainModule:GetSubModule("AudioSystem")
  if nil ~= AudioModule then
    local AudioSystem = AudioModule:GetSubModuleSystem("3DAudioSystem")
    if nil ~= AudioSystem then
      AudioSystem:InitEnterWorldState()
    end
  end
end

function s_CSM_AS_AudioStateEventSystem:OnClear(waitingList)
end

function s_CSM_AS_AudioStateEventSystem:OnUnInitialize()
  if self.OnScenarioWorldStateChangedID then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    if nil ~= ScenarioModule then
      local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
      ScenarioSys.MultiCastDelegate_OnScenarioWorldStateChanged:UnRegister(self.OnScenarioWorldStateChangedID)
      self.OnScenarioWorldStateChangedID = nil
    end
  end
end

function s_CSM_AS_AudioStateEventSystem:OnScenarioWorldStateChanged(isEnter, ScenarioType)
  _SP.AudioUtil.SetAudioListenerScenarioState(isEnter, ScenarioType)
end

return s_CSM_AS_AudioStateEventSystem
