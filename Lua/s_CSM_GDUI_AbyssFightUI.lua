local s_CSM_GDUI_AbyssFightUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GDUI_AbyssFightUI:OnConstruct(waitingList)
end

function s_CSM_GDUI_AbyssFightUI:OnInitialize(waitingList)
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  if self.DungeonModule then
    self.OnAbyssBattleStartHandle = self.DungeonModule:RegisterAbyssBattleStart(self, self.OnAbyssBattleStart)
    self.OnAbyssBattleEndHandle = self.DungeonModule:RegisterAbyssBattleEnd(self, self.OnAbyssBattleEnd)
    self.OnAbyssProcessUpdateHandle = self.DungeonModule:RegisterAbyssProcessUpdate(self, self.OnAbyssProcessUpdate)
  end
end

function s_CSM_GDUI_AbyssFightUI:OnUnInitialize()
  if self.DungeonModule then
    self.DungeonModule:UnRegisterAbyssBattleStart(self.OnAbyssBattleStartHandle)
    self.DungeonModule:UnRegisterAbyssBattleEnd(self.OnAbyssBattleEndHandle)
    self.DungeonModule:UnRegisterAbyssProcessUpdate(self.OnAbyssProcessUpdateHandle)
  end
end

function s_CSM_GDUI_AbyssFightUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_GDUI_AbyssFightUI:OnActive()
end

function s_CSM_GDUI_AbyssFightUI:OnClear(waitingList)
end

function s_CSM_GDUI_AbyssFightUI:OnAbyssBattleStart()
  _SP.Logger.Log("s_CSM_GDUI_AbyssFightUI:OnAbyssBattleStart")
  local Controller_Main = self.ViewModel:GetWidgetLuaObject("UMG_DungeonsMainUI")
  if Controller_Main then
    Controller_Main:PlayStartInAnimation()
  end
end

function s_CSM_GDUI_AbyssFightUI:OnAbyssBattleEnd(bIsSuccess)
  _SP.Logger.Log("s_CSM_GDUI_AbyssFightUI:OnAbyssBattleEnd", bIsSuccess)
  if not bIsSuccess then
    return
  end
  if self.DungeonModule and self.DungeonModule:IsAbyssType() then
    _SP.SystemFunctionController:SwitchMutexGroup("DungeonBattleEndAnimation", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
  else
    _SP.SystemFunctionController:SwitchDependentGroup("Dependent_DungeonBattleEndAnimation", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
  end
end

function s_CSM_GDUI_AbyssFightUI:OnAbyssProcessUpdate()
  _SP.Logger.Log("s_CSM_GDUI_AbyssFightUI:OnAbyssProcessUpdate")
  local Controller_DungeonTask = self.ViewModel:GetWidgetLuaObject("UMG_Dungeon_Task")
  if Controller_DungeonTask then
    Controller_DungeonTask:InitAbyssInfo()
  end
end

return s_CSM_GDUI_AbyssFightUI
