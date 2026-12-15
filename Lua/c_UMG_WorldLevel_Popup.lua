local c_UMG_WorldLevel_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WorldLevel_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_TaskSetName_WLU = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TaskName_WLU = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TaskState = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.TimeOfShow = self.WidgetBP.TimeOfShow or 1
  self.TimeOfShow = self.WidgetBP.TimeOfShow + self.WidgetBP.Common_In:GetEndTime()
  self.Timer_Show = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_Show:Bind(self, self.Close)
end

function c_UMG_WorldLevel_Popup:OnUnInitialize()
end

function c_UMG_WorldLevel_Popup:OnShow()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_WorldLevel_Popup:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_WorldLevel_Popup:OnCoreTick(DeltaTime)
  self.Timer_Show:TickEvent(DeltaTime)
end

function c_UMG_WorldLevel_Popup:Open(TaskID, bStart)
  local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  if TaskUIConfig and TaskUIConfig.task_setid then
    local TaskSetID = TaskUIConfig.task_setid
    local TaskSetConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskSetUITable, TaskSetID)
    if TaskSetConfig then
      self:SetWidgetLuaBindingLocalizedText("Text_TaskName_WLU", TaskUIConfig.task_name)
      self:SetWidgetLuaBindingLocalizedText("Text_TaskSetName_WLU", TaskSetConfig.task_set_name)
    end
  end
  if bStart then
    self:SetWidgetLuaBindingLocalizedText("Text_TaskState", 1500100972)
  else
    self:SetWidgetLuaBindingLocalizedText("Text_TaskState", 1500100973)
  end
  self.ViewModel:OpenWidget(self.WidgetName)
  self.Timer_Show:Reset()
  self.Timer_Show:Start(false, self.TimeOfShow)
end

function c_UMG_WorldLevel_Popup:Close()
  self.ParentSubModule:Exit()
end

return c_UMG_WorldLevel_Popup
