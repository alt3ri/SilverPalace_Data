local TaskInfoUtil = {}

function TaskInfoUtil.GetTaskConfig(TaskType, TaskID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTaskConfig ConfigType is nil TaskType : %s TaskID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  local TaskConfigType = _SP.DataManager.DBConfig.TableType[ConfigType.TaskSheet]
  local TaskConfig = _SP.DataManager:GetTableRowByID(TaskConfigType, TaskID)
  return TaskConfig
end

function TaskInfoUtil.GetTaskStepConfig(TaskType, StepID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTaskStepConfig ConfigType is nil TaskType : %s StepID : %s", tostring(TaskType), tostring(StepID))
    return nil
  end
  local StepConfigType = _SP.DataManager.DBConfig.TableType[ConfigType.StepSheet]
  local StepConfig = _SP.DataManager:GetTableRowByID(StepConfigType, StepID)
  return StepConfig
end

function TaskInfoUtil.GetTaskActionConfig(TaskType, ActionID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTaskActionConfig ConfigType is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(ActionID))
    return nil
  end
  local ActionConfigType = _SP.DataManager.DBConfig.TableType[ConfigType.ActionSheet]
  local ActionConfig = _SP.DataManager:GetTableRowByID(ActionConfigType, ActionID)
  return ActionConfig
end

function TaskInfoUtil.GetTaskUIConfig(TaskType, TaskID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTaskUIConfig ConfigType is nil TaskType : %s TaskID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  local TaskUIConfigType = _SP.DataManager.DBConfig.TableType[ConfigType.TaskUISheet]
  if nil == TaskUIConfigType or "" == TaskUIConfigType then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTaskUIConfig TaskConfigType is nil TaskType : %s TaskID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  local TaskUIConfig = _SP.DataManager:GetTableRowByID(TaskUIConfigType, TaskID)
  return TaskUIConfig
end

function TaskInfoUtil.GetTaskStepUIConfig(TaskType, StepID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTaskStepUIConfig ConfigType is nil TaskType : %s StepID : %s", tostring(TaskType), tostring(StepID))
    return nil
  end
  local StepUIConfigType = _SP.DataManager.DBConfig.TableType[ConfigType.StepUISheet]
  if nil == StepUIConfigType or "" == StepUIConfigType then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTaskStepUIConfig TaskConfigType is nil TaskType : %s StepID : %s", tostring(TaskType), tostring(StepID))
    return nil
  end
  local StepUIConfig = _SP.DataManager:GetTableRowByID(StepUIConfigType, StepID)
  return StepUIConfig
end

function TaskInfoUtil.GetTaskActionUIConfig(TaskType, ActionID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTaskActionUIConfig ConfigType is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(ActionID))
    return nil
  end
  local ActionUIConfigType = _SP.DataManager.DBConfig.TableType[ConfigType.ActionUISheet]
  if nil == ActionUIConfigType then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTaskActionUIConfig TaskConfigType is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(ActionID))
    return nil
  end
  local ActionUIConfig = _SP.DataManager:GetTableRowByID(ActionUIConfigType, ActionID)
  return ActionUIConfig
end

function TaskInfoUtil.GetTaskPersistentInfo(TaskType, TaskID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTaskPersistentInfo ConfigType is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  local TaskPersistentSheetID = _SP.DataManager.DBConfig.TableType[ConfigType.PersistentSheet]
  if nil == TaskPersistentSheetID then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTaskPersistentInfo TaskPersistentSheetID is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  local TaskPersistentConfig = _SP.DataManager:GetTable(TaskPersistentSheetID)
  return TaskPersistentConfig
end

function TaskInfoUtil.GetTaskPersistentRowByID(TaskType, PersistentID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTaskPersistentInfo ConfigType is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  local TaskPersistentSheetID = _SP.DataManager.DBConfig.TableType[ConfigType.PersistentSheet]
  if nil == TaskPersistentSheetID then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTaskPersistentInfo TaskPersistentSheetID is nil TaskType : %s ActionID : %s", tostring(TaskType), tostring(TaskID))
    return nil
  end
  local TaskPersistentRow = _SP.DataManager:GetTableRowByID(TaskPersistentSheetID, PersistentID)
  return TaskPersistentRow
end

function TaskInfoUtil.GetTaskLocalVarConfig(TaskType, VarID)
  local ConfigType = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskConfigReadTarget, TaskType)
  if nil == ConfigType then
    _SP.Logger.LogCfgError("C_TaskConfigReadTarget", TaskType, nil, "s_Common_TS_TaskInfoSystem:GetTaskLocalVarConfig ConfigType is nil TaskType : %s VarID : %s", tostring(TaskType), tostring(VarID))
    return nil
  end
  local locVar = _SP.DataManager.DBConfig.TableType[ConfigType.TaskLocalVarSheet]
  if nil == locVar then
    _SP.Logger.LogWarn("s_Common_TS_TaskInfoSystem:GetTaskLocalVarConfig TaskConfigType is nil TaskType : %s VarID : %s", tostring(TaskType), tostring(VarID))
    return nil
  end
  local varConfig = _SP.DataManager:GetTableRowByID(locVar, VarID)
  return varConfig
end

function TaskInfoUtil.GetTaskGameTaskType(TaskType, TaskID)
  if TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
    if nil == TaskID then
      return 0
    end
    local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
    return TaskUIConfig and TaskUIConfig.task_type or 0
  elseif TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    return _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask
  end
  return 0
end

return TaskInfoUtil
