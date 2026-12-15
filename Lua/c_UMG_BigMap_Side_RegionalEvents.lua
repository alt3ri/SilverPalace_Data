local c_UMG_BigMap_Side_RegionalEvents = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_RegionalEvents:OnInitialize_SubClass()
  self.RewardIdTab = {}
  self.RewardItemClickedBindID = {}
  self.RewardItemHoveredBindID = {}
  self.HoverItemIndex = nil
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryInitialized then
    self.BindId_ListReward_EntryInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.RefreshRewardList)
  end
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryReleased then
    self.BindId_ListReward_EntryReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnRewardEntryReleased)
  end
end

function c_UMG_BigMap_Side_RegionalEvents:OnUnInitialize_SubClass()
  if self.BindId_ListReward_EntryInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryInit)
    self.BindId_ListReward_EntryInit = nil
  end
  if self.BindId_ListReward_EntryReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryReleased)
    self.BindId_ListReward_EntryReleased = nil
  end
  self:CleanupRewardItemDelegates()
end

function c_UMG_BigMap_Side_RegionalEvents:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_RegionalEvents:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  self:RefreshPOIInfo()
end

function c_UMG_BigMap_Side_RegionalEvents:DoTrackAfterTransmit()
  if not (self.TagInfo and self.POITaskModule) or not self.POITaskModule.AddPOITaskNavigationPoint then
    return
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
  if not NavSys then
    return
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
  if NavPointInfo then
    return
  end
  self.POITaskModule:AddPOITaskNavigationPoint(self.TagInfo.TagID)
end

function c_UMG_BigMap_Side_RegionalEvents:OnHidden_SubClass()
  self:CleanupRewardItemDelegates()
  self.RewardIdTab = {}
  self.HoverItemIndex = nil
end

function c_UMG_BigMap_Side_RegionalEvents:RefreshPOIInfo()
  local TaskInfo = self:GetTaskInfoByTaskID(self.TagInfo.TagID)
  if not TaskInfo then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", TaskInfo.TaskDesc)
  if TaskInfo.SubregionID then
    self:SetPositionText(TaskInfo.SubregionID)
  end
  self.POITaskModule = self:GetOtherSubModule("POITaskModule")
  local ActivePOITaskID = self.POITaskModule and self.POITaskModule.GetCurActivePOITaskID and self.POITaskModule:GetCurActivePOITaskID() or nil
  if ActivePOITaskID and ActivePOITaskID == self.TagInfo.TagID then
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
    self.BigMapUtils:SetTrackButtonText(self, _SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
  end
  self.RewardIdTab = {}
  if TaskInfo.TaskReward and #TaskInfo.TaskReward > 0 then
    for i, info in ipairs(TaskInfo.TaskReward) do
      local RewardInfo = _SP.SPUtil.split(info, "=")
      self.RewardIdTab[i] = {
        ID = tonumber(RewardInfo[1]),
        Num = tonumber(RewardInfo[2])
      }
    end
  end
  local RewardCount = #self.RewardIdTab
  if RewardCount > 0 then
    self:SetRewardVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Txt_RewardTitle_Text", 1880000192)
    if self.WidgetBP and self.WidgetBP.List_Reward then
      self.WidgetBP.List_Reward:BP_SetListItems(RewardCount)
    end
  else
    self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMap_Side_RegionalEvents:RefreshRewardList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardInfo = self.RewardIdTab and self.RewardIdTab[IndexNum]
  if not RewardInfo or not itemWidget then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardInfo.ID, RewardInfo.Num and RewardInfo.Num > 0 and tostring(RewardInfo.Num) or nil, nil, true)
  local ClickWidget = itemWidget
  if ClickWidget and ClickWidget.Btn_ClickArea then
    if self.RewardItemClickedBindID[ClickWidget] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemClickedBindID[ClickWidget])
      self.RewardItemClickedBindID[ClickWidget] = nil
    end
    if self.RewardItemHoveredBindID[ClickWidget] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemHoveredBindID[ClickWidget])
      self.RewardItemHoveredBindID[ClickWidget] = nil
    end
    self.RewardItemClickedBindID[ClickWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickWidget.Btn_ClickArea.OnClicked, self, self.OnRewardItemClicked, RewardInfo.ID, IndexNum)
    self.RewardItemHoveredBindID[ClickWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickWidget.Btn_ClickArea.OnHovered, self, self.OnRewardItemHovered, IndexNum)
  end
end

function c_UMG_BigMap_Side_RegionalEvents:OnRewardEntryReleased(delegateID, itemIndex, itemWidget)
  local ClickWidget = itemWidget
  if self.RewardItemClickedBindID[ClickWidget] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemClickedBindID[ClickWidget])
    self.RewardItemClickedBindID[ClickWidget] = nil
  end
  if self.RewardItemHoveredBindID[ClickWidget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemHoveredBindID[ClickWidget])
    self.RewardItemHoveredBindID[ClickWidget] = nil
  end
end

function c_UMG_BigMap_Side_RegionalEvents:OnRewardItemClicked(DelegateID, RewardItemID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = {RewardItemID},
    CurClickIndex = Index
  }
  self.PopupSystem:OnShowPropsTips(args, "BigMapPanel")
end

function c_UMG_BigMap_Side_RegionalEvents:OnRewardItemHovered(delegateID, index, bHovered)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  self.HoverItemIndex = index
end

function c_UMG_BigMap_Side_RegionalEvents:BindEvent_Btn_Right_Button_OnClicked()
  if not self.TagInfo then
    return
  end
  if not self.POITaskModule or not self.POITaskModule.AddPOITaskNavigationPoint then
    return
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
  if not NavSys then
    return
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
  if NavPointInfo then
    self.POITaskModule:RemovePOITaskNavigationPoint(self.TagInfo.TagID)
  else
    self.POITaskModule:AddPOITaskNavigationPoint(self.TagInfo.TagID)
  end
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_RegionalEvents:OnInput_Gamepad_Y()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_RegionalEvents:OnInput_Gamepad_LS()
  if self.HoverItemIndex then
    self:OnRewardItemClicked(-1, -1, self.HoverItemIndex)
  end
end

function c_UMG_BigMap_Side_RegionalEvents:OnInputDeviceChanged_SubClass(DeviceType)
  self.HoverItemIndex = nil
end

function c_UMG_BigMap_Side_RegionalEvents:CleanupRewardItemDelegates()
  for _, v in pairs(self.RewardItemClickedBindID or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RewardItemClickedBindID = {}
  for _, v in pairs(self.RewardItemHoveredBindID or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.RewardItemHoveredBindID = {}
end

function c_UMG_BigMap_Side_RegionalEvents:GetTaskInfoByTaskID(TaskID)
  if not TaskID then
    return nil
  end
  local TaskInfo = {
    TaskName = -1,
    TaskDesc = -1,
    TaskTargetDesc = -1,
    TaskReward = {},
    SubregionID = nil
  }
  local TaskUIConfig = self:GetTargetTaskUIConfig(TaskID)
  if TaskUIConfig then
    TaskInfo.TaskName = TaskUIConfig.task_name or 1010700073
    TaskInfo.TaskTargetDesc = TaskUIConfig.tasktarget_desc or 1010700073
    TaskInfo.TaskDesc = TaskUIConfig.task_desc or 1010700073
    TaskInfo.TaskReward = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(TaskUIConfig.ui_reward_id) or {}
    TaskInfo.SubregionID = TaskUIConfig.SubregionID or 100001001001
  end
  return TaskInfo
end

function c_UMG_BigMap_Side_RegionalEvents:GetTargetTaskUIConfig(TaskID)
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if not TaskModule then
    return nil
  end
  local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if not TaskInfoSystem then
    return nil
  end
  return TaskInfoSystem:GetTargetTaskUIConfig(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TaskID)
end

return c_UMG_BigMap_Side_RegionalEvents
