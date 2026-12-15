local c_UMG_BigMap_Side_POI = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_POI:OnInitialize_SubClass()
  self.WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryInitialized then
    self.BindId_ListReward_EntryInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  end
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryReleased then
    self.BindId_ListReward_EntryReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnEntryReleased)
  end
  self.ItemClickID = {}
  self.ItemHoverID = {}
end

function c_UMG_BigMap_Side_POI:OnUnInitialize_SubClass()
  if self.BindId_ListReward_EntryInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryInit)
    self.BindId_ListReward_EntryInit = nil
  end
  if self.BindId_ListReward_EntryReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryReleased)
    self.BindId_ListReward_EntryReleased = nil
  end
end

function c_UMG_BigMap_Side_POI:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  if self.TagInfo then
    local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
    if TaskNavModule then
      TaskNavModule:RequestCreateTaskTarget(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, self.TagInfo.TagID, WaitingList)
    end
  end
end

function c_UMG_BigMap_Side_POI:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  self.POITaskModule = self:GetOtherSubModule("POITaskModule")
  if self.POITaskModule == nil then
    _SP.Logger.LogError("c_UMG_BigMap_Side_POI:OnShow_SubClass() POITaskModule is nil Pls Check")
    return
  end
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_MidInfo_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.TaskInfo = self:GetTaskInfoByTaskID(self.TagInfo.TagID)
  if nil == self.TaskInfo then
    _SP.Logger.LogError("c_UMG_BigMap_Side_POI:OnShow_SubClass() self.TaskInfo is nil Pls Check")
    return
  end
  if self.POITaskModule:IsTaskInQuestionMarkState(self.TagInfo.TagID) then
    self:SetWidgetLuaBindingLocalizedText("TextBlock_Name_Text", 1820100028)
    self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", 1820100029)
  else
    self:SetTitleText(self.TagInfo)
    if self.TaskInfo.TaskDesc then
      self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", self.TaskInfo.TaskDesc)
    end
  end
  self:SetTitleIcon(self.TagInfo)
  local MapID = self.TaskInfo.SubregionID
  if MapID then
    self:SetPositionText(MapID)
  end
  if not self.TaskInfo.TaskReward or #self.TaskInfo.TaskReward <= 0 then
    self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.List_Reward:BP_SetListItems(0)
  else
    self:SetRewardVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.List_Reward:BP_SetListItems(#self.TaskInfo.TaskReward)
  end
  self.BigMapUtils:SetTrackButtonText(self, _SP.DataManager.DataEnumTypeConfig.NavType.POIPoint, self.TagInfo.TagID)
  local ActivePOITaskID = self.POITaskModule:GetCurActivePOITaskID()
  if ActivePOITaskID == self.TagInfo.TagID then
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  end
end

function c_UMG_BigMap_Side_POI:DoTrackAfterTransmit()
  if not (self.TagInfo and self.POITaskModule) or not self.POITaskModule.AddPOITaskNavigationPoint then
    return
  end
  local NavSys = self:GetOtherSubModule("NavigationSubModule").SubSystems.Navigation
  if not NavSys then
    return
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.POIPoint, self.TagInfo.TagID)
  if NavPointInfo then
    return
  end
  self.POITaskModule:AddPOITaskNavigationPoint(self.TagInfo.TagID)
end

function c_UMG_BigMap_Side_POI:OnHidden_SubClass()
  self.WidgetBP.List_Reward:ClearItems()
  for _, v in pairs(self.ItemClickID) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.ItemClickID = {}
  for _, v in pairs(self.ItemHoverID) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.ItemHoverID = {}
  self.HoverItemIndex = nil
end

function c_UMG_BigMap_Side_POI:OnEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local ItemID = self.TaskInfo.TaskReward[TableIndex]
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, nil, nil, true)
  self.ItemClickID[TableIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnRewardItemClicked, ItemID, TableIndex)
  self.ItemHoverID[TableIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnRewardItemHovered, TableIndex)
end

function c_UMG_BigMap_Side_POI:OnRewardItemClicked(DelegateID, RewardItemID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BagConsumeItemPop : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = self.TaskInfo.TaskReward,
    CurClickIndex = Index
  }
  self.PopupSystem:OnShowPropsTips(args, "BigMapPanel")
end

function c_UMG_BigMap_Side_POI:OnRewardItemHovered(DelegateID, Index)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  self.HoverItemIndex = Index
end

function c_UMG_BigMap_Side_POI:OnEntryReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  if self.ItemClickID[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickID[TableIndex])
    self.ItemClickID[TableIndex] = nil
  end
  if self.ItemHoverID[TableIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemHoverID[TableIndex])
    self.ItemHoverID[TableIndex] = nil
  end
end

function c_UMG_BigMap_Side_POI:GetTaskInfoByTaskID(TaskID)
  if not TaskID then
    return nil
  end
  local TaskInfo = {}
  TaskInfo.TaskName = -1
  TaskInfo.TaskDesc = -1
  TaskInfo.TaskType = 1
  TaskInfo.TaskReward = nil
  local TaskUIConfig = self:GetTargetTaskUIConfig(TaskID)
  if TaskUIConfig then
    TaskInfo.TaskName = TaskUIConfig.task_name or 1010700073
    TaskInfo.TaskTargetDesc = TaskUIConfig.tasktarget_desc or 1010700073
    TaskInfo.TaskDesc = TaskUIConfig.task_desc or 1010700073
    TaskInfo.SubregionID = TaskUIConfig.SubregionID or 100001001001
    TaskInfo.TaskReward = {}
    local RewardItems = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(TaskUIConfig.ui_reward_id)
    if RewardItems then
      for _, RewardItem in ipairs(RewardItems) do
        local RewardInfo = _SP.SPUtil.split(RewardItem, "=")
        local ItemID = tonumber(RewardInfo[1])
        table.insert(TaskInfo.TaskReward, ItemID)
      end
    end
  end
  return TaskInfo
end

function c_UMG_BigMap_Side_POI:GetTargetTaskUIConfig(TaskID)
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskModule then
    _SP.Logger.LogWarn("c_UMG_BigMap_RegionalEvents: GetTargetTaskUIConfig:TaskModule is nil")
    return
  end
  self.TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if not self.TaskInfoSystem then
    return
  end
  return self.TaskInfoSystem:GetTargetTaskUIConfig(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TaskID)
end

function c_UMG_BigMap_Side_POI:BindEvent_Btn_Right_Button_OnClicked()
  if self.POITaskModule == nil then
    _SP.Logger.LogWarn("c_UMG_BigMap_RegionalEvents: BindEvent_Btn_Right_Button_OnClicked() MapExplorationManger is nil")
    return
  end
  local NavSys = self:GetOtherSubModule("NavigationSubModule").SubSystems.Navigation
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.POIPoint, self.TagInfo.TagID)
  if NavPointInfo then
    self.POITaskModule:RemovePOITaskNavigationPoint(self.TagInfo.TagID)
  else
    self.POITaskModule:AddPOITaskNavigationPoint(self.TagInfo.TagID)
  end
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_POI:OnInputDeviceChanged_SubClass(DeviceType)
  if 2 ~= DeviceType then
    self.HoverItemIndex = nil
    _SP.UIManager:ResetCurrentNavigationView()
  end
end

return c_UMG_BigMap_Side_POI
