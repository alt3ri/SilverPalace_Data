local s_CSM_TP_TaskPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TP_TaskPopup:OnConstruct(waitingList)
end

function s_CSM_TP_TaskPopup:OnInitialize(waitingList)
  self.CurActiveWidgetName = nil
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TaskPopup
  })
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if TaskNavModule then
    self.TaskNavUISystem = TaskNavModule:GetSubModuleSystem("TaskNavUI")
  end
  local TaskPopupConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TaskPopupFullSceenConfig)
  self.TaskPopupConfigMap = {}
  for _, v in pairs(TaskPopupConfig or {}) do
    self.TaskPopupConfigMap[v.GameTaskType] = v
  end
end

function s_CSM_TP_TaskPopup:OnUnInitialize()
end

function s_CSM_TP_TaskPopup:OnInitializeNetworkData(waitingList)
end

function s_CSM_TP_TaskPopup:OnActive()
end

function s_CSM_TP_TaskPopup:OnClear(waitingList)
end

function s_CSM_TP_TaskPopup:GetBgPath(TaskID)
  local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  if not TaskUIConfig then
    return nil
  end
  if not self.TaskPopupConfigMap then
    return nil
  end
  local Config = self.TaskPopupConfigMap[TaskUIConfig.task_type]
  if not Config then
    return nil
  end
  return Config.BgPath
end

function s_CSM_TP_TaskPopup:GetTaskPopupControllerByTaskID(TaskID, bIsStart)
  local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  if not TaskUIConfig then
    return nil
  end
  local TaskAnimationID = -1
  if bIsStart then
    TaskAnimationID = TaskUIConfig.PlayAnimation_Start
  else
    TaskAnimationID = TaskUIConfig.PlayAnimation_End
  end
  local TaskAnimationConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskAnimationTable, TaskAnimationID)
  if not TaskAnimationConfig then
    return nil
  end
  local Controller = self.ViewModel:GetWidgetLuaObject(TaskAnimationConfig.WidgetName)
  self.CurActiveWidgetName = TaskAnimationConfig.WidgetName
  return Controller
end

function s_CSM_TP_TaskPopup:GetTaskPopupControllerByTaskID_Debug(TaskID, TaskAnimationID)
  local TaskAnimationConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskAnimationTable, TaskAnimationID)
  if not TaskAnimationConfig then
    return nil
  end
  local Controller = self.ViewModel:GetWidgetLuaObject(TaskAnimationConfig.WidgetName)
  self.CurActiveWidgetName = TaskAnimationConfig.WidgetName
  return Controller
end

function s_CSM_TP_TaskPopup:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
end

function s_CSM_TP_TaskPopup:OnSystemFunctionActive(Params, SystemFunctionType)
  if Params.ActiveParams.Start then
    local TaskID = Params.ActiveParams.Start
    local Controller = self:GetTaskPopupControllerByTaskID(TaskID, true)
    if Controller then
      local BgPath = self:GetBgPath(TaskID)
      Controller:Open(TaskID, true, BgPath)
    else
      _SP.Logger.LogWarn("Could not find TaskAnimation_Start for TaskID %d", TaskID)
      self:Exit()
    end
  elseif Params.ActiveParams.End then
    local TaskID = Params.ActiveParams.End
    local Controller = self:GetTaskPopupControllerByTaskID(TaskID, false)
    if Controller then
      local BgPath = self:GetBgPath(TaskID)
      Controller:Open(TaskID, false, BgPath)
    else
      _SP.Logger.LogWarn("Could not find TaskAnimation_End for TaskID %d", TaskID)
      self:Exit()
    end
  elseif Params.ActiveParams.LevelAction then
    self:PlayTaskPopupByLevelActionParams(Params.ActiveParams.LevelAction)
  elseif Params.ActiveParams.Debug then
    local TaskID = Params.ActiveParams.Debug[1]
    local TaskAnimationID = Params.ActiveParams.Debug[2] or 1
    local IsStart = Params.ActiveParams.Debug[3]
    if IsStart then
      IsStart = true
    else
      IsStart = false
    end
    local Controller = self:GetTaskPopupControllerByTaskID_Debug(TaskID, TaskAnimationID)
    if Controller then
      Controller:Open(TaskID, IsStart)
    end
  else
    self:Exit()
  end
end

function s_CSM_TP_TaskPopup:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.CurActiveWidgetName then
    self.ViewModel:CloseWidget(self.CurActiveWidgetName)
    self.CurActiveWidgetName = nil
    if self.TaskNavUISystem then
      self.TaskNavUISystem:OnPopupFinish()
    end
  end
end

function s_CSM_TP_TaskPopup:PlayTaskPopupByLevelActionParams(LevelActionParams)
  local Data = LevelActionParams
  if type(Data) == "table" and "table" == type(Data.TaskID) then
    Data = Data.TaskID
  end
  local TaskID = type(Data) == "table" and Data.TaskID or nil
  local TaskPopupID = type(Data) == "table" and Data.TaskPopupID or nil
  if not TaskID then
    _SP.Logger.LogWarn("s_CSM_TP_TaskPopup:PlayTaskPopupByLevelActionParams TaskID is nil, TaskPopupID is %s", tostring(TaskPopupID))
    self:Exit()
    return
  end
  local TaskPopupConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskPopupTable, TaskPopupID)
  local bIsStart = nil ~= TaskPopupConfig and TaskPopupConfig.TaskPopupState == _SP.DataManager.DataEnumTypeConfig.ETaskPopupState.Start
  local bFailed = nil ~= TaskPopupConfig and TaskPopupConfig.TaskPopupState == _SP.DataManager.DataEnumTypeConfig.ETaskPopupState.Failed
  local bReadTaskName = nil ~= TaskPopupConfig and 1 == TaskPopupConfig.ReadTaskName
  local WidgetName = self.SubModuleConfig and self.SubModuleConfig.LevelActionPopupWidgetName
  local Controller = WidgetName and self.ViewModel:GetWidgetLuaObject(WidgetName) or nil
  if not Controller then
    _SP.Logger.LogWarn("s_CSM_TP_TaskPopup:PlayTaskPopupByLevelActionParams could not find widget %s, TaskID %s, bIsStart %s", tostring(WidgetName), tostring(TaskID), tostring(bIsStart))
    self:Exit()
    return
  end
  self.CurActiveWidgetName = WidgetName
  local BgPath = TaskPopupConfig and TaskPopupConfig.OverrideBgPath
  if nil == BgPath or "" == BgPath then
    BgPath = self:GetBgPath(TaskID)
  end
  local OverrideTextList = TaskPopupConfig and TaskPopupConfig.IntParamList
  Controller:Open(TaskID, bIsStart, BgPath, OverrideTextList, bFailed, bReadTaskName)
end

function s_CSM_TP_TaskPopup:Exit()
  if self.ProxyHandle then
    self.ProxyHandle:TryExitSystem()
  end
end

return s_CSM_TP_TaskPopup
