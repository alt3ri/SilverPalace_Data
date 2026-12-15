local s_CSM_TN_TaskNavUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SystemReason_LevelAction = "LevelAction"

function s_CSM_TN_TaskNavUI:OnConstruct(waitingList)
end

function s_CSM_TN_TaskNavUI:OnInitialize(waitingList)
  self.TaskNavSystem = self:GetSubModuleOtherSystem("TaskNavSystem")
  self.OnTaskStateChangeHandle = self.TaskNavSystem.OnTaskStateChange:Register(self, self.OnTaskStateChange)
  self.PopupQueueModule = self:GetOtherSubModule("PopupQueue")
end

function s_CSM_TN_TaskNavUI:OnUnInitialize()
  self.TaskNavSystem.OnTaskStateChange:UnRegister(self.OnTaskStateChangeHandle)
end

function s_CSM_TN_TaskNavUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_TN_TaskNavUI:OnActive()
end

function s_CSM_TN_TaskNavUI:OnClear(waitingList)
end

function s_CSM_TN_TaskNavUI:TryPlayTaskSuccessAnim(TaskID)
  if TaskID and self:IsTaskShouldPlayEndAnim(TaskID) then
    local TaskUIConfig = self.TaskNavSystem:GetTaskUIConfig(TaskID)
    local TaskAnimationType = TaskUIConfig.PlayAnimation_End
    _SP.Logger.Log("s_CSM_TN_TaskNavUI:TryPlayTaskSuccessAnim TaskID,TaskAnimationType", TaskID, TaskAnimationType)
    if self.SubModuleConfig.MiddlePopupTaskAnimType[TaskAnimationType] then
      local MiddleUpPopModule = self:GetOtherSubModule("MiddleUpPopModule")
      if MiddleUpPopModule then
        local showData = {TaskID, 1}
        MiddleUpPopModule:ShowMiddlePopUp(MiddleUpPopModule.SubModuleConfig.UMGType.TaskNormal, showData)
      end
    else
      self:EnqueueFullScreen_TaskBigPopup("End", TaskID)
    end
  end
end

function s_CSM_TN_TaskNavUI:TryPlayTaskFailedAnim(TaskID)
  if TaskID and self:IsTaskShouldPlayEndAnim(TaskID) then
    local TaskUIConfig = self.TaskNavSystem:GetTaskUIConfig(TaskID)
    local TaskAnimationType = TaskUIConfig.PlayAnimation_End
    _SP.Logger.Log("s_CSM_TN_TaskNavUI:TryPlayTaskFailedAnim TaskID,TaskAnimationType", TaskID, TaskAnimationType)
    if self.SubModuleConfig.MiddlePopupTaskAnimType[TaskAnimationType] then
      local MiddleUpPopModule = self:GetOtherSubModule("MiddleUpPopModule")
      if MiddleUpPopModule then
        local showData = {TaskID, 2}
        MiddleUpPopModule:ShowMiddlePopUp(MiddleUpPopModule.SubModuleConfig.UMGType.TaskNormal, showData)
      end
    end
  end
end

function s_CSM_TN_TaskNavUI:TryPlayTaskStartAnim(TaskID, bNoSave)
  if TaskID and self:IsTaskShouldPlayStartAnim(TaskID) then
    if not bNoSave then
      if self:IsTaskInSave(TaskID) then
        return
      end
      self:SaveTaskIDToTaskPopupData(TaskID)
    end
    local TaskUIConfig = self.TaskNavSystem:GetTaskUIConfig(TaskID)
    local TaskAnimationType = TaskUIConfig.PlayAnimation_Start
    _SP.Logger.Log("s_CSM_TN_TaskNavUI:TryPlayTaskStartAnim TaskID,TaskAnimationType", TaskID, TaskAnimationType)
    if self.SubModuleConfig.MiddlePopupTaskAnimType[TaskAnimationType] then
      local MiddleUpPopModule = self:GetOtherSubModule("MiddleUpPopModule")
      if MiddleUpPopModule then
        local showData = {TaskID, 0}
        MiddleUpPopModule:ShowMiddlePopUp(MiddleUpPopModule.SubModuleConfig.UMGType.TaskNormal, showData)
      end
    else
      self:EnqueueFullScreen_TaskBigPopup("Start", TaskID)
    end
  end
end

function s_CSM_TN_TaskNavUI:ClearTaskIDFromTaskStartAnimSave(TaskID)
  if not TaskID then
    return
  end
  local TaskIDListString = self:LoadTaskIDListStringFromTaskPopupData()
  if TaskIDListString and type(TaskIDListString) == "string" then
    local start_pos, end_pos = string.find(TaskIDListString, "|" .. tostring(TaskID) .. "%f[^%d]")
    if not start_pos or not end_pos then
      return
    end
    local newSaveTaskIDListSting = string.sub(TaskIDListString, 1, start_pos - 1) .. string.sub(TaskIDListString, end_pos + 1)
    local SettingItem = {version = 1, value = newSaveTaskIDListSting}
    _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, self.SubModuleConfig.TaskPopupSaveSettingID, SettingItem)
    _SP.GameSettingSystem:SaveCustomCommonSetting()
  end
end

function s_CSM_TN_TaskNavUI:IsTaskShouldPlayStartAnim(TaskID)
  local TaskUIConfig = self.TaskNavSystem:GetTaskUIConfig(TaskID)
  if TaskUIConfig and TaskUIConfig.PlayAnimation_Start and TaskUIConfig.PlayAnimation_Start > 0 then
    return true
  end
  return false
end

function s_CSM_TN_TaskNavUI:IsTaskShouldPlayEndAnim(TaskID)
  local TaskUIConfig = self.TaskNavSystem:GetTaskUIConfig(TaskID)
  if TaskUIConfig and TaskUIConfig.PlayAnimation_End and TaskUIConfig.PlayAnimation_End > 0 then
    return true
  end
  return false
end

function s_CSM_TN_TaskNavUI:IsTaskInSave(TaskID)
  local TaskIDListString = self:LoadTaskIDListStringFromTaskPopupData()
  if TaskIDListString and type(TaskIDListString) == "string" then
    local TaskIDList = _SP.SPUtil.split(TaskIDListString, "|")
    local TaskIDString = tostring(TaskID)
    for _, TempTaskID in pairs(TaskIDList) do
      if "" ~= TempTaskID and TempTaskID == TaskIDString then
        return true
      end
    end
  end
  return false
end

function s_CSM_TN_TaskNavUI:SaveTaskIDToTaskPopupData(TaskID)
  local TaskIDListString = self:LoadTaskIDListStringFromTaskPopupData() or ""
  TaskIDListString = TaskIDListString .. "|" .. tostring(TaskID)
  local SettingItem = {version = 1, value = TaskIDListString}
  _SP.GameSettingSystem:SetCustomSetting(_SP.DataManager.DataEnumTypeConfig.ECustomSettingType.User, self.SubModuleConfig.TaskPopupSaveSettingID, SettingItem)
  _SP.GameSettingSystem:SaveCustomCommonSetting()
end

function s_CSM_TN_TaskNavUI:LoadTaskIDListStringFromTaskPopupData()
  local SettingInfo = _SP.GameSettingSystem:GetCustomSetting(self.SubModuleConfig.TaskPopupSaveSettingID)
  return SettingInfo or ""
end

function s_CSM_TN_TaskNavUI:OnTaskStateChange(TaskID, TaskState)
  if not TaskID then
    return
  end
  if TaskState == self.SubModuleConfig.TaskState.Success then
    self:TryPlayTaskSuccessAnim(TaskID)
  elseif TaskState == self.SubModuleConfig.TaskState.Failed then
  end
end

function s_CSM_TN_TaskNavUI:Debug_TaskPopupAnimation(TaskID, TaskState)
  if not TaskID or not TaskState then
    return
  end
  if 0 == TaskState then
    self:TryPlayTaskStartAnim(TaskID, true)
  elseif 1 == TaskState then
    self:TryPlayTaskSuccessAnim(TaskID)
  elseif 2 == TaskState then
    self:TryPlayTaskFailedAnim(TaskID)
  end
end

function s_CSM_TN_TaskNavUI:EnqueueFullScreen_TaskBigPopup(SystemReason, Data)
  if not self.PopupQueueModule then
    _SP.Logger.LogError("s_CSM_TN_TaskNavUI:EnqueueFullScreen PopupQueue module is nil")
    return
  end
  self.PopupQueueModule:EnqueueFullScreen(self.SubModuleConfig.PopupTypeName_TaskBigPopup, {SystemReason = SystemReason, Data = Data}, self)
end

function s_CSM_TN_TaskNavUI:OnPopupConsume(Request)
  if not Request or Request.PopupType ~= self.SubModuleConfig.PopupTypeName_TaskBigPopup or not Request.ShowData then
    if self.PopupQueueModule then
      self.PopupQueueModule:NotifyFullScreenFinished(self)
    end
    return
  end
  local ShowData = Request.ShowData
  local Data = ShowData.Data
  local SystemReason = Request.ShowData.SystemReason
  _SP.SystemFunctionController:SwitchMutexGroup("TaskPopup", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, SystemReason, Data)
end

function s_CSM_TN_TaskNavUI:OnPopupFinish()
  if self.PopupQueueModule then
    self.PopupQueueModule:NotifyFullScreenFinished(self)
  end
end

function s_CSM_TN_TaskNavUI:PlayTaskPopupByLevelAction(TaskType, TaskID, TaskPopupID)
  local TaskPopupConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskPopupTable, TaskPopupID)
  if not (TaskPopupConfig and TaskPopupConfig.TaskPopupType) or not TaskPopupConfig.TaskPopupState then
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavUI:PlayTaskPopupByLevelAction TaskPopupConfig is nil,TaskPopupID is %s", tostring(TaskPopupID))
    return
  end
  local TaskPopupType = TaskPopupConfig.TaskPopupType
  local Data = {
    TaskType = TaskType,
    TaskID = TaskID,
    TaskPopupID = TaskPopupID,
    IntParamList = TaskPopupConfig.IntParamList
  }
  if TaskPopupType == _SP.DataManager.DataEnumTypeConfig.ETaskPopupType.FullScreen then
    self:EnqueueFullScreen_TaskBigPopup(SystemReason_LevelAction, Data)
  elseif TaskPopupType == _SP.DataManager.DataEnumTypeConfig.ETaskPopupType.TopA then
    local MiddleUpPopModule = self:GetOtherSubModule("MiddleUpPopModule")
    if MiddleUpPopModule then
      local showData = {SystemReason_LevelAction, Data}
      MiddleUpPopModule:ShowMiddlePopUp(MiddleUpPopModule.SubModuleConfig.UMGType.TaskNormal, showData)
    end
  elseif TaskPopupType == _SP.DataManager.DataEnumTypeConfig.ETaskPopupType.TopA_ClusterNightmare then
    local MiddleUpPopModule = self:GetOtherSubModule("MiddleUpPopModule")
    if MiddleUpPopModule then
      local showData = {SystemReason_LevelAction, Data}
      MiddleUpPopModule:ShowMiddlePopUp(MiddleUpPopModule.SubModuleConfig.UMGType.ClusterNightmare, showData)
    end
  end
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavUI:PlayTaskPopupByLevelAction TaskType is %q, TaskID is %q, TaskPopupID is %q", TaskType, TaskID, TaskPopupID)
end

return s_CSM_TN_TaskNavUI
