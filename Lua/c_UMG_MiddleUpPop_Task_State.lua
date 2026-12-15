local c_UMG_MiddleUpPop_Task_State = _SP.MakeClass("Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_MiddlePopup_UIBase")
local SystemReason_LevelAction = "LevelAction"

function c_UMG_MiddleUpPop_Task_State:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Txt_Name_Text = ""
  self.WidgetBinding.Txt_Title_Text = ""
  self.TimeOfShow = self.WidgetBP.TimeOfShow or 1
  self.Timer_Show = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_Show:Bind(self, self.OnShowEnd)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TaskState = 0
end

function c_UMG_MiddleUpPop_Task_State:OnUnInitialize()
  self:UnRegisterLuaCoreTick()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_MiddleUpPop_Task_State:OnShow()
  self.CurrentAnimationName = "Start_In"
  if 0 == self.TaskState then
    self.CurrentAnimationName = "Start_In"
  elseif 1 == self.TaskState then
    self.CurrentAnimationName = "Success_In"
  elseif 2 == self.TaskState then
    self.CurrentAnimationName = "Failed_In"
  end
  self:StopAllUserWidgetAnimationEvent()
  self:PlayAnimation_ReceiveEndByTimer(self.CurrentAnimationName)
  self.AnimationPlaying = true
end

function c_UMG_MiddleUpPop_Task_State:OnHidden()
end

function c_UMG_MiddleUpPop_Task_State:InitData(showData)
  local TaskID, TaskState = tonumber(showData[1]), tonumber(showData[2])
  if not TaskID and showData[1] == SystemReason_LevelAction then
    TaskID, TaskState = self:GetLevelActionTaskIDAndState(showData[2])
  end
  if not TaskID then
    _SP.Logger.LogWarn("c_UMG_MiddleUpPop_Task_State:InitData TaskID is invalid,TaskID is %s,TaskState is %s", tostring(TaskID), tostring(TaskState))
    self.ParentSubModule:RemoveCurPopUp()
    return
  end
  if not TaskState then
    _SP.Logger.LogWarn("c_UMG_MiddleUpPop_Task_State:InitData TaskState is invalid,TaskID is %s,TaskState is %s", tostring(TaskID), tostring(TaskState))
    self.ParentSubModule:RemoveCurPopUp()
    return
  end
  local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  if not TaskUIConfig then
    _SP.Logger.LogCfgError("C_TaskTaskUITable", TaskID, nil, "c_UMG_MiddleUpPop_Task_State:InitData TaskUIConfig is nil,TaskID is %s,TaskState is %s", tostring(TaskID), tostring(TaskState))
    self.ParentSubModule:RemoveCurPopUp()
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Txt_Name_Text", TaskUIConfig.task_name)
  _SP.Logger.Log("c_UMG_MiddleUpPop_Task_State:InitData TaskID is,TaskState is", tostring(TaskID), tostring(TaskState))
  self.TaskState = TaskState
  self.WidgetBP:SetTaskPopState(TaskState)
  if 0 == TaskState then
    self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1000012192)
    local TaskTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTypeUITable, TaskUIConfig.task_type)
    if TaskTypeConfig then
      if TaskTypeConfig.Color then
        local LinearColor = _SP.UIUtil.HexToFLinearColor(TaskTypeConfig.Color)
        self.WidgetBP:SetNameColor(LinearColor)
      end
      if TaskTypeConfig.task_type_icon and self.IconLoader then
        self.IconLoader:LoadIcon(TaskTypeConfig.task_type_icon, self, self.OnIconLoaded)
      end
    end
  elseif 1 == TaskState then
    self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1000012194)
  elseif 2 == TaskState then
    self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", 1000012193)
  end
end

function c_UMG_MiddleUpPop_Task_State:GetLevelActionTaskIDAndState(LevelActionData)
  if type(LevelActionData) ~= "table" then
    return nil, nil
  end
  local TaskID = LevelActionData.TaskID
  local TaskPopupConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskPopupTable, LevelActionData.TaskPopupID)
  if not TaskPopupConfig then
    _SP.Logger.LogWarn("c_UMG_MiddleUpPop_Task_State:GetLevelActionTaskIDAndState TaskPopupConfig is nil, TaskPopupID is %s", tostring(LevelActionData.TaskPopupID))
    return TaskID, nil
  end
  local DataEnumTypeConfig = _SP.DataManager.DataEnumTypeConfig
  local PopupState = TaskPopupConfig.TaskPopupState
  if PopupState == DataEnumTypeConfig.ETaskPopupState.Start then
    return TaskID, 0
  elseif PopupState == DataEnumTypeConfig.ETaskPopupState.Finished then
    return TaskID, 1
  elseif PopupState == DataEnumTypeConfig.ETaskPopupState.Failed then
    return TaskID, 2
  end
  return TaskID, nil
end

function c_UMG_MiddleUpPop_Task_State:Start_In_OnAnimationEnd()
  self:OnInAnimationEnd()
end

function c_UMG_MiddleUpPop_Task_State:Failed_In_OnAnimationEnd()
  self:OnInAnimationEnd()
end

function c_UMG_MiddleUpPop_Task_State:Success_In_OnAnimationEnd()
  self:OnInAnimationEnd()
end

function c_UMG_MiddleUpPop_Task_State:OnInAnimationEnd()
  self.Timer_Show:Start(false, self.TimeOfShow)
  self:RegisterLuaCoreTick()
end

function c_UMG_MiddleUpPop_Task_State:OnIconLoaded(Texture)
  if Texture then
    self.WidgetBP:SetTaskIcon(Texture)
  end
end

function c_UMG_MiddleUpPop_Task_State:RegisterLuaCoreTick()
  self:UnRegisterLuaCoreTick()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_MiddleUpPop_Task_State:UnRegisterLuaCoreTick()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function c_UMG_MiddleUpPop_Task_State:OnCoreTick(DeltaTime)
  self.Timer_Show:TickEvent(DeltaTime)
end

function c_UMG_MiddleUpPop_Task_State:OnShowEnd()
  self.CurrentAnimationName = "Start_Out"
  self:PlayAnimation_ReceiveEndByTimer(self.CurrentAnimationName)
  self.AnimationPlaying = true
  self:UnRegisterLuaCoreTick()
end

function c_UMG_MiddleUpPop_Task_State:EndPopup()
  self.ParentSubModule:RemoveCurPopUp()
  self.AnimationPlaying = false
  self.CurrentAnimationName = false
end

function c_UMG_MiddleUpPop_Task_State:Start_Out_OnAnimationEnd()
  self:EndPopup()
end

return c_UMG_MiddleUpPop_Task_State
