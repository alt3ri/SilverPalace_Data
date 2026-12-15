local SM_Common_TaskPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_TaskPanel.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskPanel/SMC_Common_TaskPanel"):New()
SM_Common_TaskPanel.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskPanel/SL_Common_TaskPanel"):New()

function SM_Common_TaskPanel:OnInitialize(MainModuleConfig)
  self.ProxHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TaskPanel,
    WidgetName = "UMG_Task_Container"
  })
  self.TaskPanelSystem = self:GetSubModuleSystem("TaskPanelSystem")
end

function SM_Common_TaskPanel:OnUnInitialize()
end

function SM_Common_TaskPanel:OnSystemFunctionActive(Params)
  if self.TaskPanelSystem then
    if Params.ActiveParams and Params.ActiveParams.TaskID then
      local JumpTaskInfo = {
        TaskIDList = {
          tonumber(Params.ActiveParams.TaskID)
        }
      }
      self.TaskPanelSystem:SetJumpTaskInfo(JumpTaskInfo)
    elseif Params.ActiveParams and Params.ActiveParams.SystemJump and Params.ActiveParams.SystemJump.IntArgs then
      local IntArgs = Params.ActiveParams.SystemJump.IntArgs
      local StrArgs = Params.ActiveParams.SystemJump.StrArgs
      local TaskType
      local TaskIDList = {}
      for index, Value in ipairs(IntArgs) do
        if 1 == index and self:CheckIsTaskType(Value) then
          TaskType = Value
        else
          TaskIDList[#TaskIDList + 1] = Value
        end
      end
      local ToastTransID
      if StrArgs and StrArgs[1] then
        ToastTransID = tonumber(StrArgs[1])
      end
      local JumpTaskInfo = {
        TaskType = TaskType,
        TaskIDList = TaskIDList,
        ToastTransID = ToastTransID
      }
      self.TaskPanelSystem:SetJumpTaskInfo(JumpTaskInfo)
    end
  end
  self:GetViewModel():OpenWidget("UMG_Task_Container")
  self:GetViewModel():OpenWidget("UMG_TaskMain")
end

function SM_Common_TaskPanel:OnSystemFunctionDeActive(Params)
  self:GetViewModel():CloseWidget("UMG_TaskMain")
  self:GetViewModel():CloseWidget("UMG_Task_Container")
end

function SM_Common_TaskPanel:TryExitSystem()
  self.ProxHandle:TryExitSystem()
end

function SM_Common_TaskPanel:TryExitToHUD()
  self.ProxHandle:TryExitSystemToHUD()
end

function SM_Common_TaskPanel:CheckIsTaskType(TaskType)
  if not TaskType then
    return false
  end
  local GameTaskType = _SP.DataManager.DataEnumTypeConfig.GameTaskType
  for _, Value in pairs(GameTaskType) do
    if Value == TaskType then
      return true
    end
  end
  return false
end

return SM_Common_TaskPanel
