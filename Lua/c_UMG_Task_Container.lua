local c_UMG_Task_Container = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Task_Container:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1500100742)
  self.WidgetBP.Slot_Content:AddChild(self.ViewModel:GetWidgetBlueprintObject("UMG_TaskMain"))
  self.TaskPanelSystem = self.ParentSubModule:GetSubModuleSystem("TaskPanelSystem")
  self:InitTablist()
end

function c_UMG_Task_Container:OnUnInitialize()
end

function c_UMG_Task_Container:OnShow()
  self:AddTabList()
end

function c_UMG_Task_Container:OnHidden()
end

function c_UMG_Task_Container:InitTablist()
  local DisplayOrderConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskPanel_DisplayOrderTable, 1)
  if not DisplayOrderConfig then
    return
  end
  local DisplayOrderList = {0}
  for _, TaskType in pairs(DisplayOrderConfig.DisplayOrder or {}) do
    DisplayOrderList[#DisplayOrderList + 1] = TaskType
  end
  self.DisplayOrderList = DisplayOrderList
end

function c_UMG_Task_Container:AddTabList()
  local TabWidget
  TabWidget = self.WidgetBP.Tab_PC
  self.TabController = self.ViewModel:GetWidgetLuaObjectByUserWidget(TabWidget)
  if not self.TabController then
    return
  end
  local TabIconList = {}
  local TabRedPointInfo = {}
  for _, TaskType in pairs(self.DisplayOrderList) do
    TabIconList[#TabIconList + 1] = self:GetTabIconPathByTaskType(TaskType)
    if 0 == TaskType then
      TabRedPointInfo[#TabRedPointInfo + 1] = {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MainMenu_Task
      }
    else
      TabRedPointInfo[#TabRedPointInfo + 1] = {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.TaskPanel_Tab,
        DynamicID = TaskType
      }
    end
  end
  self.TabController:FormatView({
    IconPathList = TabIconList,
    SelectIndex = 1,
    RedPointInfoList = TabRedPointInfo,
    OnTabSelected = function(Index)
      self:OnTabSelected(Index)
    end
  })
end

function c_UMG_Task_Container:OnTabSelected(TabIndex)
  local TaskType = self.DisplayOrderList[TabIndex]
  self.TaskPanelSystem:SetMainTaskType(TaskType)
  local TaskTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTypeUITable, TaskType)
  if TaskTypeConfig then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", TaskTypeConfig.task_type_name)
  else
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1500101048)
  end
end

function c_UMG_Task_Container:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  return false
end

function c_UMG_Task_Container:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_Task_Container:GetTabIconPathByTaskType(TaskType)
  if 0 == TaskType then
    local IconPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_TaskPanel_ConfigTable, "AllTaskTabIconPath")
    IconPath = tostring(IconPath)
    return IconPath
  end
  local TaskTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskPanel_TaskTypeTable, TaskType)
  if TaskTypeConfig then
    return TaskTypeConfig.TabIconPath
  end
end

return c_UMG_Task_Container
