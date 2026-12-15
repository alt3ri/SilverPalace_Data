local SystemReason_LevelAction = "LevelAction"
local c_UMG_MiddleUpPop_ClusterNightmare = _SP.MakeClass("Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_MiddlePopup_UIBase")

function c_UMG_MiddleUpPop_ClusterNightmare:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_ClusterNightmare_TItle_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClusterNightmare_TItle_Text_Name_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.UMG_ClusterNightmare_TItle_Text_Name_Text = ""
end

function c_UMG_MiddleUpPop_ClusterNightmare:OnUnInitialize()
end

function c_UMG_MiddleUpPop_ClusterNightmare:OnShow()
  self:PlayUserWidgetAnimation({
    WidgetBP = self.WidgetBP.UMG_ClusterNightmare_TItle,
    AnimationName = "Common_In",
    LuaObject = self,
    Callback = function()
      self.ParentSubModule:RemoveCurPopUp()
    end
  })
end

function c_UMG_MiddleUpPop_ClusterNightmare:OnHidden()
end

function c_UMG_MiddleUpPop_ClusterNightmare:InitData(showData)
  local TaskID, TaskState = tonumber(showData[1]), tonumber(showData[2])
  if not TaskID and showData[1] == SystemReason_LevelAction then
    TaskID, TaskState = self:GetLevelActionTaskIDAndState(showData[2])
  end
  if not TaskID then
    _SP.Logger.LogWarn("c_UMG_MiddleUpPop_ClusterNightmare:InitData TaskID is invalid,TaskID is %s,TaskState is %s", tostring(TaskID), tostring(TaskState))
    self.ParentSubModule:RemoveCurPopUp()
    return
  end
  if not TaskState then
    _SP.Logger.LogWarn("c_UMG_MiddleUpPop_ClusterNightmare:InitData TaskState is invalid,TaskID is %s,TaskState is %s", tostring(TaskID), tostring(TaskState))
    self.ParentSubModule:RemoveCurPopUp()
    return
  end
  if showData[2].IntParamList then
    if showData[2].IntParamList[1] then
      self:SetWidgetLuaBindingLocalizedText("UMG_ClusterNightmare_TItle_Text_Name_Text", showData[2].IntParamList[1])
    end
    if showData[2].IntParamList[2] then
      self:SetWidgetLuaBindingLocalizedText("UMG_ClusterNightmare_TItle_Text_Name_Tips_Text", showData[2].IntParamList[2])
    end
  else
    local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
    if not TaskUIConfig then
      _SP.Logger.LogCfgError("C_TaskTaskUITable", TaskID, nil, "c_UMG_MiddleUpPop_ClusterNightmare:InitData TaskUIConfig is nil,TaskID is %s,TaskState is %s", tostring(TaskID), tostring(TaskState))
      self.ParentSubModule:RemoveCurPopUp()
      return
    end
    self:SetWidgetLuaBindingLocalizedText("UMG_ClusterNightmare_TItle_Text_Name_Text", TaskUIConfig.task_name)
    self:SetWidgetLuaBindingLocalizedText("UMG_ClusterNightmare_TItle_Text_Name_Tips_Text", TaskUIConfig.task_subhead)
  end
end

function c_UMG_MiddleUpPop_ClusterNightmare:GetLevelActionTaskIDAndState(LevelActionData)
  if type(LevelActionData) ~= "table" then
    return nil, nil
  end
  local TaskID = LevelActionData.TaskID
  local TaskPopupConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskPopupTable, LevelActionData.TaskPopupID)
  if not TaskPopupConfig then
    _SP.Logger.LogWarn("c_UMG_MiddleUpPop_ClusterNightmare:GetLevelActionTaskIDAndState TaskPopupConfig is nil, TaskPopupID is %s", tostring(LevelActionData.TaskPopupID))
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

return c_UMG_MiddleUpPop_ClusterNightmare
