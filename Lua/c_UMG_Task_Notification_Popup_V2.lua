local c_UMG_Task_Notification_Popup_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Task_Notification_Popup_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_TaskState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.BgMat1 = self.WidgetBP.MI_UIFX_TaskPopup_UI_7:GetDynamicMaterial()
  self.BgMat2 = self.WidgetBP.MI_UIFX_TaskPopup_UI_6:GetDynamicMaterial()
end

function c_UMG_Task_Notification_Popup_V2:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
  end
end

function c_UMG_Task_Notification_Popup_V2:OnShow()
end

function c_UMG_Task_Notification_Popup_V2:OnHidden()
end

function c_UMG_Task_Notification_Popup_V2:Open(TaskID, bStart, BgPath, OverrideTextList, bFailed, bReadTaskName)
  local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  if not TaskUIConfig then
    _SP.Logger.LogCfgError("C_TaskTaskUITable", TaskID, nil, "c_UMG_Task_Notification_Popup_V2:Open TaskUIConfig is nil,TaskID is %s", tostring(TaskID))
    return
  end
  local TaskTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTypeUITable, TaskUIConfig.task_type)
  if not TaskTypeConfig then
    _SP.Logger.LogCfgError("C_TaskTypeUITable", TaskUIConfig.task_type, nil, "c_UMG_Task_Notification_Popup_V2:Open C_TaskTypeUITable is nil,TaskType is %s", tostring(TaskUIConfig.task_type))
    return
  end
  self:SetWidgetLuaBindingValue("Text_Title_Text", "")
  self:SetWidgetLuaBindingValue("Text_Name_Text", "")
  if bReadTaskName then
    self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", TaskTypeConfig.task_type_name)
    self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", TaskUIConfig.task_name)
  elseif TaskUIConfig.task_setid then
    local TaskSetID = TaskUIConfig.task_setid
    local TaskSetConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskSetUITable, TaskSetID)
    if TaskSetConfig then
      self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", TaskSetConfig.task_set_title)
      self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", TaskSetConfig.task_set_name)
    end
  end
  local TaskSetTitleText, TaskSetNameText, TaskStateText
  local TextOverrideList = OverrideTextList
  if type(TextOverrideList) ~= "table" or 0 == #TextOverrideList then
    TextOverrideList = TaskUIConfig.AnimationOverrideTextList
  end
  if type(TextOverrideList) == "table" and #TextOverrideList > 0 then
    TaskSetTitleText = TextOverrideList[1]
    TaskSetNameText = TextOverrideList[2]
    TaskStateText = TextOverrideList[3]
  end
  if TaskSetTitleText then
    self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", TaskSetTitleText)
  end
  if TaskSetNameText then
    self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", TaskSetNameText)
  end
  if not TaskStateText then
    if bFailed then
      self:SetWidgetLuaBindingLocalizedText("TextBlock_TaskState_Text", 1000012193)
    elseif bStart then
      self:SetWidgetLuaBindingLocalizedText("TextBlock_TaskState_Text", 1500100972)
    else
      self:SetWidgetLuaBindingLocalizedText("TextBlock_TaskState_Text", 1500100973)
    end
  else
    self:SetWidgetLuaBindingLocalizedText("TextBlock_TaskState_Text", TaskStateText)
  end
  self.WidgetBP.MI_UIFX_TaskPopup_UI_7:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.MI_UIFX_TaskPopup_UI_6:SetVisibility(UE.ESlateVisibility.Collapsed)
  if BgPath and self.IconLoader then
    self.IconLoader:SyncLoadIcon(BgPath, self, self.OnLoadedIcon, self.BgMat1, self.WidgetBP.MI_UIFX_TaskPopup_UI_7)
    self.IconLoader:SyncLoadIcon(BgPath, self, self.OnLoadedIcon, self.BgMat2, self.WidgetBP.MI_UIFX_TaskPopup_UI_6)
  end
  self.ViewModel:OpenWidget(self.WidgetName)
  if bStart then
    self:PlayAnimation("Common_Start")
  else
    self:PlayAnimation("Common_End")
  end
  self.WidgetBP:SetColorIndex(TaskUIConfig.task_type - 1)
end

function c_UMG_Task_Notification_Popup_V2:Close()
  self.ParentSubModule:Exit()
end

function c_UMG_Task_Notification_Popup_V2:Common_Start_OnAnimationEnd()
  self:Close()
end

function c_UMG_Task_Notification_Popup_V2:Common_End_OnAnimationEnd()
  self:Close()
end

function c_UMG_Task_Notification_Popup_V2:OnLoadedIcon(Texture, ImageMat, ImageWidget)
  if ImageMat and Texture then
    ImageMat:SetTextureParameterValue("BaseColorTexture", Texture)
  end
  if ImageWidget then
    ImageWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return c_UMG_Task_Notification_Popup_V2
