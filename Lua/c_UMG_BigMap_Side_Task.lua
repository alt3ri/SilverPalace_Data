local c_UMG_BigMap_Side_Task = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_Task:OnInitialize_SubClass()
  self.RewardItemClickedBindID = {}
  self.RewardItemHoveredBindID = {}
  self.TaskRewardIdTab = {}
  self.HoverItemIndex = nil
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryInitialized then
    self.BindId_ListReward_EntryInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.RefreshRewardList)
  end
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryReleased then
    self.BindId_ListReward_EntryReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnRewardEntryReleased)
  end
end

function c_UMG_BigMap_Side_Task:OnUnInitialize_SubClass()
  if self.BindId_ListReward_EntryInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryInit)
  end
  self.BindId_ListReward_EntryInit = nil
  if self.BindId_ListReward_EntryReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryReleased)
  end
  self.BindId_ListReward_EntryReleased = nil
  self:CleanupRewardItemDelegates()
  self.TaskRewardIdTab = {}
  self.HoverItemIndex = nil
end

function c_UMG_BigMap_Side_Task:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  self.BigMapSys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.BigMap or nil
  if self.BigMapSys then
    self.MapViewMgr = self.BigMapSys:GetMapViewMgr()
  end
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  self.TaskNavSystem = TaskNavModule and TaskNavModule.SubSystems and TaskNavModule.SubSystems.TaskNavSystem or nil
  self.TaskInfo = nil
  if self.TagInfo and self.TaskNavSystem then
    self.TaskInfo = self.TaskNavSystem:GetTaskInfoByTagID(self.TagInfo.TagID)
  end
end

function c_UMG_BigMap_Side_Task:OnShow_SubClass()
  self.BigMapSys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.BigMap or nil
  if not self.TagInfo and self.BigMapSys then
    self.TagInfo = self.BigMapSys.CurrentSelectTagInfo
  end
  if self.BigMapSys then
    self.MapViewMgr = self.BigMapSys:GetMapViewMgr()
  end
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  self.TaskNavSystem = TaskNavModule and TaskNavModule.SubSystems and TaskNavModule.SubSystems.TaskNavSystem or nil
  if self.TagInfo and self.TaskNavSystem then
    self.TaskInfo = self.TaskNavSystem:GetTaskInfoByTagID(self.TagInfo.TagID)
    if self.TaskInfo then
      self:RefreshTaskPanel()
    end
  end
end

function c_UMG_BigMap_Side_Task:OnHidden_SubClass()
  self.TaskRewardIdTab = {}
  self.HoverItemIndex = nil
  self:CleanupRewardItemDelegates()
end

function c_UMG_BigMap_Side_Task:RefreshTaskPanel()
  if not self.TagInfo or not self.TaskInfo then
    return
  end
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  self:SetPositionText(self.TagInfo.MapID)
  self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", self.TaskInfo.TaskDesc)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Visible)
  self.BigMapUtils:SetTrackButtonText(self, _SP.DataManager.DataEnumTypeConfig.NavType.Task, self.TagInfo.TagID)
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if TaskNavModule and not TaskNavModule:CanSwitchTrackTask() then
    self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Txt_Tip_Text", 1500101056)
    if self.WidgetBP.Btn_Right then
      self.WidgetBP.Btn_Right:WBPSetDisable(true)
    end
    if self.WidgetBP.Btn_Left then
      if self:IsCurTaskTracking() then
        self.WidgetBP.Btn_Left:WBPSetDisable(false)
      else
        self.WidgetBP.Btn_Left:WBPSetDisable(true)
      end
    end
  else
    self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
    if self.WidgetBP.Btn_Right then
      self.WidgetBP.Btn_Right:WBPSetDisable(false)
    end
    if self.WidgetBP.Btn_Left then
      self.WidgetBP.Btn_Left:WBPSetDisable(false)
    end
  end
  if not self.TaskInfo.TaskReward then
    self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self.TaskRewardIdTab = {}
  for index, info in ipairs(self.TaskInfo.TaskReward) do
    local RewardInfo = _SP.SPUtil.split(info, "=")
    self.TaskRewardIdTab[index] = {
      ID = tonumber(RewardInfo[1]),
      Num = tonumber(RewardInfo[2])
    }
  end
  local RewardCount = #self.TaskRewardIdTab
  self:SetRewardVisibility(RewardCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("List_Reward_Visibility", RewardCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Txt_RewardTitle_Text", 1830900006)
  if self.WidgetBP and self.WidgetBP.List_Reward then
    self.WidgetBP.List_Reward:BP_SetListItems(RewardCount)
  end
end

function c_UMG_BigMap_Side_Task:DoTrackAfterTransmit()
  if not self.TagInfo then
    return
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
  if not NavSys then
    return
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.Task, self.TagInfo.TagID)
  if NavPointInfo then
    return
  end
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if TaskNavModule and TaskNavModule:CanSwitchTrackTask() and TaskNavModule.SetCurTrackTaskByActionID then
    TaskNavModule:SetCurTrackTaskByActionID(self.TagInfo.TagID)
  end
end

function c_UMG_BigMap_Side_Task:RefreshRewardList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardInfo = self.TaskRewardIdTab and self.TaskRewardIdTab[IndexNum]
  if not RewardInfo or not itemWidget then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardInfo.ID, RewardInfo.Num and RewardInfo.Num > 0 and tostring(RewardInfo.Num) or nil, nil, true)
  local ClickKey = itemWidget
  if itemWidget.Btn_ClickArea then
    if self.RewardItemClickedBindID[ClickKey] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemClickedBindID[ClickKey])
      self.RewardItemClickedBindID[ClickKey] = nil
    end
    if self.RewardItemHoveredBindID[ClickKey] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemHoveredBindID[ClickKey])
      self.RewardItemHoveredBindID[ClickKey] = nil
    end
    self.RewardItemClickedBindID[ClickKey] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardListChild, IndexNum)
    self.RewardItemHoveredBindID[ClickKey] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnHovered, self, self.OnRewardItemHovered, IndexNum)
  end
end

function c_UMG_BigMap_Side_Task:OnRewardEntryReleased(delegateID, itemIndex, itemWidget)
  local ClickKey = itemWidget
  if self.RewardItemClickedBindID[ClickKey] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemClickedBindID[ClickKey])
    self.RewardItemClickedBindID[ClickKey] = nil
  end
  if self.RewardItemHoveredBindID[ClickKey] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemHoveredBindID[ClickKey])
    self.RewardItemHoveredBindID[ClickKey] = nil
  end
end

function c_UMG_BigMap_Side_Task:OnClicked_RewardListChild(delegateID, SelectIndex)
  self:OnClickedRewardItem(self.TaskRewardIdTab, SelectIndex)
end

function c_UMG_BigMap_Side_Task:OnRewardItemClicked(DelegateID, RewardItemID, Index)
  self:OnClickedRewardItem(self.TaskRewardIdTab, Index)
end

function c_UMG_BigMap_Side_Task:OnRewardItemHovered(delegateID, index, bHovered)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  self.HoverItemIndex = index
end

function c_UMG_BigMap_Side_Task:BindEvent_Btn_Right_Button_OnClicked()
  self:Btn_Track_OnButtonClicked()
end

function c_UMG_BigMap_Side_Task:BindEvent_Btn_Left_Button_OnClicked()
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if TaskNavModule and not TaskNavModule:CanSwitchTrackTask() and not self:IsCurTaskTracking() then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(1500101056)
    end
  elseif self.RelateTransmitID then
    self:TeleportToTransmitID()
  else
    self:OpenTransmitConfirmDialog()
  end
end

function c_UMG_BigMap_Side_Task:Btn_Track_OnButtonClicked()
  if not self.TagInfo then
    return
  end
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if TaskNavModule and not TaskNavModule:CanSwitchTrackTask() then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(1500101056)
    end
    return
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
  if not NavSys then
    return
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.Task, self.TagInfo.TagID)
  local TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  if NavPointInfo then
    if TaskNavModule and TaskNavModule.SetCurTrackTask then
      TaskNavModule:SetCurTrackTask()
    end
    self:CloseSidePanel()
    return
  elseif TaskNavModule and TaskNavModule.SetCurTrackTaskByActionID then
    TaskNavModule:SetCurTrackTaskByActionID(self.TagInfo.TagID)
  end
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_Task:IsCurTaskTracking()
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
  if not NavSys then
    return false
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.Task, self.TagInfo.TagID)
  return nil ~= NavPointInfo
end

function c_UMG_BigMap_Side_Task:Btn_Close_OnButtonClicked()
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_Task:OnInput_Gamepad_Y()
  self:Btn_Track_OnButtonClicked()
end

function c_UMG_BigMap_Side_Task:OnInput_Gamepad_LS()
  self:OnClickedRewardItem(self.TaskRewardIdTab, self.HoverItemIndex)
end

function c_UMG_BigMap_Side_Task:OnInputDeviceChanged_SubClass(DeviceType)
  self.HoverItemIndex = nil
end

function c_UMG_BigMap_Side_Task:ClosePanel()
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_Task:CleanupRewardItemDelegates()
  for _, value in pairs(self.RewardItemClickedBindID or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(value)
  end
  self.RewardItemClickedBindID = {}
  for _, value in pairs(self.RewardItemHoveredBindID or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.RewardItemHoveredBindID = {}
end

function c_UMG_BigMap_Side_Task:OnClickedRewardItem(RewardIdTab, SelectIndex)
  if not RewardIdTab or not SelectIndex then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Task : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local Len = #RewardIdTab
  if Len <= 0 then
    return
  end
  local ItemListIdsV = {}
  local ItemNumListTmp = {}
  local bNeedNumList = true
  for i = 1, Len do
    ItemListIdsV[i] = RewardIdTab[i].ID
    if bNeedNumList then
      if RewardIdTab[i].Num and RewardIdTab[i].Num > 0 then
        ItemNumListTmp[i] = RewardIdTab[i].Num
      else
        bNeedNumList = false
      end
    end
  end
  local ItemNumListV = bNeedNumList and ItemNumListTmp or nil
  local args = {ItemListIds = ItemListIdsV, CurClickIndex = SelectIndex}
  if ItemNumListV then
    args.ItemNumList = ItemNumListV
  end
  self.PopupSystem:OnShowPropsTips(args, "BigMapPanel")
end

return c_UMG_BigMap_Side_Task
