local SM_Common_ActivityCharacterTrialUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ActivityCharacterTrialUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityCharacterTrialUI/SMC_Common_ActivityCharacterTrialUI"):New()
SM_Common_ActivityCharacterTrialUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityCharacterTrialUI/SL_Common_ActivityCharacterTrialUI"):New()

function SM_Common_ActivityCharacterTrialUI:OnConstruct(MainModuleConfig)
end

function SM_Common_ActivityCharacterTrialUI:OnInitialize(MainModuleConfig)
end

function SM_Common_ActivityCharacterTrialUI:OnUnInitialize()
end

function SM_Common_ActivityCharacterTrialUI:GetActivityCharacterTrialUISystem()
  return self:GetSubModuleSystem("ActivityCharacterTrialUISystem")
end

function SM_Common_ActivityCharacterTrialUI:SetActivityID(ActivityID, TaskID, PreparedActivityData)
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:SetActivityID(ActivityID, TaskID, PreparedActivityData) or false
end

function SM_Common_ActivityCharacterTrialUI:GetActivityID()
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:GetActivityID() or 0
end

function SM_Common_ActivityCharacterTrialUI:GetActivityInfo()
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:GetActivityInfo() or nil
end

function SM_Common_ActivityCharacterTrialUI:GetActivityStartTime()
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:GetActivityStartTime() or 0
end

function SM_Common_ActivityCharacterTrialUI:GetActivityEndTime()
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:GetActivityEndTime() or 0
end

function SM_Common_ActivityCharacterTrialUI:GetCharacterTrialList()
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:GetCharacterTrialList() or {}
end

function SM_Common_ActivityCharacterTrialUI:GetSelectedTaskID()
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:GetSelectedTaskID() or nil
end

function SM_Common_ActivityCharacterTrialUI:GetSelectedCharacterTrialData()
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:GetSelectedCharacterTrialData() or nil
end

function SM_Common_ActivityCharacterTrialUI:GetCharacterTrialDataByTaskID(TaskID)
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:GetCharacterTrialDataByTaskID(TaskID) or nil
end

function SM_Common_ActivityCharacterTrialUI:SelectCharacterTrialByTaskID(TaskID)
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:SelectCharacterTrialByTaskID(TaskID) or false
end

function SM_Common_ActivityCharacterTrialUI:RegisterDataRefreshDelegate(LuaObject, Callback, ...)
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:RegisterDataRefreshDelegate(LuaObject, Callback, ...) or nil
end

function SM_Common_ActivityCharacterTrialUI:UnRegisterDataRefreshDelegate(BindID)
  local UISystem = self:GetActivityCharacterTrialUISystem()
  if UISystem then
    UISystem:UnRegisterDataRefreshDelegate(BindID)
  end
end

function SM_Common_ActivityCharacterTrialUI:RegisterSelectionChangedDelegate(LuaObject, Callback, ...)
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:RegisterSelectionChangedDelegate(LuaObject, Callback, ...) or nil
end

function SM_Common_ActivityCharacterTrialUI:UnRegisterSelectionChangedDelegate(BindID)
  local UISystem = self:GetActivityCharacterTrialUISystem()
  if UISystem then
    UISystem:UnRegisterSelectionChangedDelegate(BindID)
  end
end

function SM_Common_ActivityCharacterTrialUI:RegisterTaskRewardRedDotWidget(RedDotWidget, TaskID)
  TaskID = tonumber(TaskID) or 0
  local UISystem = self:GetActivityCharacterTrialUISystem()
  if not (RedDotWidget and not (TaskID <= 0) and UISystem) or not UISystem:GetCharacterTrialDataByTaskID(TaskID) then
    return nil
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return nil
  end
  return RedDotUIModule:RegisterRedDotWidget(self.SubModuleConfig.RedDotConfigType.TaskRewardClaimable, RedDotWidget, TaskID)
end

function SM_Common_ActivityCharacterTrialUI:UnRegisterTaskRewardRedDotWidget(RegisterID)
  if not RegisterID then
    return
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if RedDotUIModule then
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
  end
end

function SM_Common_ActivityCharacterTrialUI:RequestActivityTaskReward(TaskID)
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:RequestActivityTaskReward(TaskID) or false
end

function SM_Common_ActivityCharacterTrialUI:StartCharacterTrial(TaskID)
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:StartCharacterTrial(TaskID) or false
end

function SM_Common_ActivityCharacterTrialUI:GoToGacha(TaskID)
  local UISystem = self:GetActivityCharacterTrialUISystem()
  return UISystem and UISystem:GoToGacha(TaskID) or false
end

return SM_Common_ActivityCharacterTrialUI
