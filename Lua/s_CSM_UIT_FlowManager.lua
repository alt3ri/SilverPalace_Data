local s_CSM_UIT_FlowManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIT_FlowManager:OnConstruct()
  self.bIsExecuting = false
  self.FlowData = nil
  self.CurrentActionIndex = 0
  self.bWaiting = false
end

function s_CSM_UIT_FlowManager:OnInitialize()
  self.ActionManager = self:GetSubModuleOtherSystem("ActionManager")
end

function s_CSM_UIT_FlowManager:ExecuteFlow(FlowData)
  self.FlowData = FlowData
  self.bIsExecuting = true
  self.CurrentActionIndex = 0
  self.bWaiting = false
  _SP.Logger.Log("[UITests][FlowManager] ========== \229\188\128\229\167\139\230\137\167\232\161\140 Flow ==========")
  _SP.Logger.Log("[UITests][FlowManager] Flow Name: " .. tostring(self.FlowData.Name))
  _SP.Logger.Log("[UITests][FlowManager] Flow Desc: " .. tostring(self.FlowData.Desc))
  _SP.Logger.Log("[UITests][FlowManager] Action \230\128\187\230\149\176: " .. tostring(#self.FlowData.Actions))
  if self.FlowData and self.FlowData.Actions and #self.FlowData.Actions > 0 then
    self:ExecuteNextAction()
  else
    self:FinishFlow()
  end
end

function s_CSM_UIT_FlowManager:ExecuteNextAction()
  self.CurrentActionIndex = self.CurrentActionIndex + 1
  if self.CurrentActionIndex > #self.FlowData.Actions then
    _SP.Logger.Log("[UITests][FlowManager] ========== \230\137\128\230\156\137 Action \230\137\167\232\161\140\229\174\140\230\136\144 ==========")
    self:FinishFlow()
    return
  end
  local actionData = self.FlowData.Actions[self.CurrentActionIndex]
  self.CurrentActionData = actionData
  _SP.Logger.Log("[UITests][FlowManager] ========== \230\137\167\232\161\140 Action [" .. tostring(self.CurrentActionIndex) .. "/" .. tostring(#self.FlowData.Actions) .. "] ==========")
  _SP.Logger.Log("[UITests][FlowManager] UserWidget: " .. tostring(actionData.UserWidget))
  _SP.Logger.Log("[UITests][FlowManager] SubModuleName: " .. tostring(actionData.SubModuleName))
  _SP.Logger.Log("[UITests][FlowManager] Call: " .. tostring(actionData.Call))
  _SP.Logger.Log("[UITests][FlowManager] Args: " .. tostring(actionData.Args))
  if actionData.UserWidget and actionData.UserWidget ~= "" then
    if self:IsUserWidgetOpened(actionData.UserWidget, actionData.SubModuleName) then
      _SP.Logger.Log("[UITests][FlowManager] Widget \229\183\178\230\137\147\229\188\128,\231\171\139\229\141\179\230\137\167\232\161\140 Action")
      self:DoExecuteAction()
    else
      _SP.Logger.Log("[UITests][FlowManager] Widget \230\156\170\230\137\147\229\188\128,\231\173\137\229\190\133\230\137\147\229\188\128...")
      self.bWaiting = true
    end
  else
    _SP.Logger.Log("[UITests][FlowManager] \230\151\160\233\156\128\231\173\137\229\190\133 Widget,\231\171\139\229\141\179\230\137\167\232\161\140 Action")
    self:DoExecuteAction()
  end
end

function s_CSM_UIT_FlowManager:IsUserWidgetOpened(UserWidgetName, SubModuleName)
  if not UserWidgetName or not SubModuleName then
    return false
  end
  if _SP.UIManager.CommonLoadingWidget and _SP.UIManager.CommonLoadingWidget:GetVisibility() ~= UE.ESlateVisibility.Collapsed then
    return false
  end
  local TargetSM = self:GetOtherSubModule(SubModuleName)
  if not TargetSM then
    _SP.Logger.Log("s_CSM_UIT_FlowManager:IsUserWidgetOpened: Failed to find SubModule: " .. tostring(SubModuleName))
    return false
  end
  local TargetVM = TargetSM:GetViewModel()
  if not TargetVM then
    _SP.Logger.Log("s_CSM_UIT_FlowManager:IsUserWidgetOpened: Failed to find ViewModel in SubModule: " .. tostring(SubModuleName))
    return false
  end
  local TargetController = TargetVM:GetWidgetLuaObject(UserWidgetName)
  if not TargetController then
    _SP.Logger.Log("s_CSM_UIT_FlowManager:IsUserWidgetOpened: Failed to find Controller in SubModule: " .. tostring(SubModuleName))
    return false
  end
  if TargetController.bIsShow and TargetController.CurrentInAnimationPlayState ~= "Common_In" and TargetController.CurrentInAnimationPlayState ~= "Common_Out_Reverse" then
    return true
  end
  return false
end

function s_CSM_UIT_FlowManager:DoExecuteAction()
  self.bWaiting = false
  self.ActionManager:ExecuteAction(self.CurrentActionData, self.FlowData)
end

function s_CSM_UIT_FlowManager:OnActionFinished()
  self:ExecuteNextAction()
end

function s_CSM_UIT_FlowManager:FinishFlow()
  self.bIsExecuting = false
  self.FlowData = nil
  self.CurrentActionData = nil
  if _SP.UIManager then
    _SP.UIManager.UITestsResumeState = nil
  end
  _SP.Logger.Log("[UITests][FlowManager] ========== Flow \230\137\167\232\161\140\229\174\140\230\136\144 ==========")
end

function s_CSM_UIT_FlowManager:GetResumeState()
  if not self.bIsExecuting then
    return nil
  end
  return {
    FlowData = self.FlowData,
    NextActionIndex = self.CurrentActionIndex or 0
  }
end

function s_CSM_UIT_FlowManager:ResumeFlow(FlowData, StartActionIndex)
  if not FlowData or type(FlowData) ~= "table" then
    return
  end
  self.FlowData = FlowData
  self.bIsExecuting = true
  self.bWaiting = false
  self.CurrentActionIndex = (StartActionIndex or 1) - 1
  if self.FlowData and self.FlowData.Actions and #self.FlowData.Actions >= (StartActionIndex or 1) then
    self:ExecuteNextAction()
  else
    self:FinishFlow()
  end
end

function s_CSM_UIT_FlowManager:OnCoreTick(DeltaTime)
  if self.bIsExecuting and self.bWaiting and self.CurrentActionData and self:IsUserWidgetOpened(self.CurrentActionData.UserWidget, self.CurrentActionData.SubModuleName) then
    _SP.Logger.Log("[UITests][FlowManager] Widget \229\183\178\230\137\147\229\188\128,\229\188\128\229\167\139\230\137\167\232\161\140\231\173\137\229\190\133\228\184\173\231\154\132 Action")
    self:DoExecuteAction()
  end
end

function s_CSM_UIT_FlowManager:OnUnInitialize()
  if self.bIsExecuting then
    if _SP.UIManager then
      _SP.UIManager.UITestsResumeState = self:GetResumeState()
    end
    self.bIsExecuting = false
    self.FlowData = nil
    self.CurrentActionData = nil
    self.bWaiting = false
  end
end

return s_CSM_UIT_FlowManager
