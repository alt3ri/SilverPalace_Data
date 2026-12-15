local s_CSM_TGL_ControlSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TGL_ControlSystem:OnConstruct()
end

function s_CSM_TGL_ControlSystem:OnInitialize()
  self.LoadEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTaskGuideLineSystemLoadFinish, self, self.OnTaskGuideLineSystemLoadFinish)
  self.UETaskGuideLineSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPTaskGuideLineSystem.StaticClass())
  self.UETaskGuideLineSystem:InitGameplayData(self.ParentSubModule.SubModuleConfig.ConfigDA)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.bLoadFinish = false
  self.WaitingCreateLineID = nil
  local TaskNavSubModule = self:GetOtherSubModule("TaskNavModule")
  if nil ~= TaskNavSubModule then
    self.NavSubModuleBindID = TaskNavSubModule:Register_Delegate_TaskNav_StateChange(self, self.OnStateChange)
  end
end

function s_CSM_TGL_ControlSystem:OnUnInitialize()
  self.UETaskGuideLineSystem:HideTaskGuideLineActor()
  _SP.CppEventCenter:UnRegisterCppEvent(self.LoadEventID)
  self.LoadEventID = nil
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  local TaskNavSubModule = self:GetOtherSubModule("TaskNavModule")
  if nil ~= TaskNavSubModule then
    TaskNavSubModule:UnRegister_Delegate_TaskNav_StateChange(self.NavSubModuleBindID)
  end
end

function s_CSM_TGL_ControlSystem:OnCoreTick(DeltaTime)
  if self.bLoadFinish == true and self.CoreTickHandle ~= nil then
    if nil ~= self.WaitingCreateLineID then
      self:TryShowTaskGuideLine(self.WaitingCreateLineID)
    end
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_CSM_TGL_ControlSystem:OnTaskGuideLineSystemLoadFinish()
  self.bLoadFinish = true
end

function s_CSM_TGL_ControlSystem:TryShowTaskGuideLine(LineID)
  if self.bLoadFinish == false then
    self.WaitingCreateLineID = LineID
  else
    self.UETaskGuideLineSystem:ShowTaskGuideLineActor(LineID)
  end
end

function s_CSM_TGL_ControlSystem:TryHideTaskGuideLine()
  self.UETaskGuideLineSystem:HideTaskGuideLineActor()
end

function s_CSM_TGL_ControlSystem:OnStateChange(bshow, LineID)
  if false == bshow then
    self:TryHideTaskGuideLine()
  else
    self:TryShowTaskGuideLine(LineID)
  end
end

return s_CSM_TGL_ControlSystem
