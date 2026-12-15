local MULTIREWARD_DUNGEON_TYPE = _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Dungeon
local c_UMG_BigMap_Side_Dungeon = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_Dungeon:OnInitialize_SubClass()
  self.RewardInfoTab = {}
  self.RewardItemClickedBindID = {}
  self.RewardItemHoveredBindID = {}
  self.HoverItemIndex = nil
  self.bWorldDungeonUnlocked = false
  self.WorldDungeonGroupID = nil
  self.TeleportPointID = nil
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryInitialized then
    self.BindId_ListReward_EntryInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.RefreshRewardList)
  end
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryReleased then
    self.BindId_ListReward_EntryReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnRewardEntryReleased)
  end
  self.MultiRewardWidgetBP = self.WidgetBP:CreateActivityTips(self.WidgetBP.Overlay_MidInfo_1)
  self.MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  if self.MultiRewardActivityModule then
    self.MultiRewardActivityBindId = self.MultiRewardActivityModule:RegisterMultiRewardActivityDataUpdateDelegate(self, self.OnMultiRewardActivityDataUpdate)
  end
end

function c_UMG_BigMap_Side_Dungeon:OnUnInitialize_SubClass()
  if self.BindId_ListReward_EntryInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryInit)
    self.BindId_ListReward_EntryInit = nil
  end
  if self.BindId_ListReward_EntryReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryReleased)
    self.BindId_ListReward_EntryReleased = nil
  end
  self:CleanupRewardItemDelegates()
  if self.MultiRewardActivityModule and self.MultiRewardActivityBindId then
    self.MultiRewardActivityModule:UnRegisterMultiRewardActivityDataUpdateDelegate(self.MultiRewardActivityBindId)
    self.MultiRewardActivityBindId = nil
    self.RequestDungeonTypeID = nil
  end
  if self.MultiRewardWidgetBP then
    self.WidgetBP.Overlay_MidInfo_1:ClearChildren()
    self.MultiRewardWidgetBP = nil
  end
end

function c_UMG_BigMap_Side_Dungeon:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  self:_RequestMultiRewardActivityData(TagInfo)
end

function c_UMG_BigMap_Side_Dungeon:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  self.NPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  if self.NPCTable and self.NPCTable[self.TagInfo.TagID] then
    local MapID = self.NPCTable[self.TagInfo.TagID].MapID
    if MapID then
      self:SetPositionText(MapID)
    end
    local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
    local FuncNpcInfoSystem = FunctionalNPCModule and FunctionalNPCModule.SubSystems and FunctionalNPCModule.SubSystems.FuncNpcInfoSystem or nil
    self.NPCInfo = FuncNpcInfoSystem and FuncNpcInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(self.TagInfo.TagID) or nil
    if self.NPCInfo then
      self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", self.NPCInfo.DescID)
    end
  end
  self:RefreshDungeonUnlockState()
  if self.bWorldDungeonUnlocked then
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingLocalizedText("Btn_Right_Text_Info_Text", 1010500017)
  else
    self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Visible)
    self:SetWidgetLuaBindingLocalizedText("Btn_Left_Text_Info_Text", 1010500018)
    self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
    self:RefreshTrackBtnText()
  end
  self:InitDungeonRewards()
  self:TrackOnShowDungeonGroup(self.WorldDungeonGroupID)
end

function c_UMG_BigMap_Side_Dungeon:RefreshDungeonUnlockState()
  self.bWorldDungeonUnlocked = false
  self.WorldDungeonGroupID = nil
  self.TeleportPointID = nil
  if not self.TagInfo then
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  if not FunctionalNPCModule or not RepeatableDungeonSystem then
    return
  end
  local GroupID = FunctionalNPCModule:GetWorldDungeonGroupIDByDungeonNPCID(self.TagInfo.TagID)
  if not GroupID then
    return
  end
  self.WorldDungeonGroupID = GroupID
  if not RepeatableDungeonSystem:IsWorldDungeonUnlock(GroupID) then
    return
  end
  local TeleportPointID = FunctionalNPCModule:GetTeleportPointIDByDungeonNPCID(self.TagInfo.TagID)
  if not TeleportPointID or 0 == TeleportPointID then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Dungeon:RefreshDungeonUnlockState TeleportPointID invalid, DungeonNPCID:%q, GroupID:%q", self.TagInfo.TagID, GroupID)
    return
  end
  self.TeleportPointID = TeleportPointID
  self.bWorldDungeonUnlocked = true
end

function c_UMG_BigMap_Side_Dungeon:QuickMoveToDungeonTeleportPoint()
  if not (self.bWorldDungeonUnlocked and self.TeleportPointID) or 0 == self.TeleportPointID then
    return false
  end
  local TransmitSystemModule = self:GetOtherSubModule("TransmitSystem")
  if TransmitSystemModule then
    TransmitSystemModule:TransmitByID(self.TeleportPointID)
    self:TrackOnQuickMoveToDungeon(self.WorldDungeonGroupID)
    return true
  end
  return false
end

function c_UMG_BigMap_Side_Dungeon:DoTrackAfterTransmit()
  if not self.TagInfo then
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
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  if FunctionalNPCModule and FunctionalNPCModule.SetNPCNavigation then
    FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
  end
end

function c_UMG_BigMap_Side_Dungeon:OnHidden_SubClass()
  self:CleanupRewardItemDelegates()
  self.RewardInfoTab = {}
  self.HoverItemIndex = nil
  self:SetWidgetLuaBindingValue("Overlay_MidInfo_1_Visibility", UE.ESlateVisibility.Collapsed)
  self.RequestDungeonTypeID = nil
  if self.MultiRewardWidgetBP and self.MultiRewardWidgetBP.Text_Limited then
    self.MultiRewardWidgetBP.Text_Limited:SetText("")
  end
end

function c_UMG_BigMap_Side_Dungeon:RefreshTrackBtnText()
  self.BigMapUtils:SetTrackButtonText(self, _SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
end

function c_UMG_BigMap_Side_Dungeon:InitDungeonRewards()
  self.RewardInfoTab = {}
  self:SetWidgetLuaBindingLocalizedText("Txt_RewardTitle_Text", 1880000192)
  if not self.TagInfo then
    return
  end
  local C_WorldDungeonNPCTabInfo
  local P_FunctionalNPCTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, self.TagInfo.TagID)
  if P_FunctionalNPCTableInfo and P_FunctionalNPCTableInfo.TemplateID then
    C_WorldDungeonNPCTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCTable, P_FunctionalNPCTableInfo.TemplateID)
  end
  if not (C_WorldDungeonNPCTabInfo and C_WorldDungeonNPCTabInfo.DungeonGroupID) or 0 == C_WorldDungeonNPCTabInfo.DungeonGroupID then
    self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  local CurDungeonGroupID = C_WorldDungeonNPCTabInfo.DungeonGroupID
  local RewardTabTemp = {}
  local C_RepeatableDungeonsGroupTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable, CurDungeonGroupID)
  if C_RepeatableDungeonsGroupTableRow and C_RepeatableDungeonsGroupTableRow.RewardShow then
    local RewardShow = C_RepeatableDungeonsGroupTableRow.RewardShow
    for _, rewardID in pairs(RewardShow) do
      RewardTabTemp[rewardID] = 1
    end
  end
  local RewardInfoTabIndex = 0
  for rewardID, _ in pairs(RewardTabTemp) do
    RewardInfoTabIndex = RewardInfoTabIndex + 1
    self.RewardInfoTab[RewardInfoTabIndex] = rewardID
  end
  table.sort(self.RewardInfoTab)
  if RewardInfoTabIndex > 0 then
    self:SetRewardVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP and self.WidgetBP.List_Reward then
      self.WidgetBP.List_Reward:BP_SetListItems(RewardInfoTabIndex)
    end
  else
    self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMap_Side_Dungeon:RefreshRewardList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local RewardIdInt = self.RewardInfoTab[IndexNum]
  if not RewardIdInt or not itemWidget then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, itemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardIdInt, nil, nil, true)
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
    self.RewardItemClickedBindID[ClickWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickWidget.Btn_ClickArea.OnClicked, self, self.OnRewardItemClicked, tonumber(RewardIdInt), IndexNum)
    self.RewardItemHoveredBindID[ClickWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickWidget.Btn_ClickArea.OnHovered, self, self.OnRewardItemHovered, IndexNum)
  end
end

function c_UMG_BigMap_Side_Dungeon:OnRewardEntryReleased(delegateID, itemIndex, itemWidget)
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

function c_UMG_BigMap_Side_Dungeon:OnRewardItemClicked(DelegateID, RewardItemID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = self.RewardInfoTab,
    CurClickIndex = Index
  }
  self.PopupSystem:OnShowPropsTips(args, "BigMapPanel")
end

function c_UMG_BigMap_Side_Dungeon:OnRewardItemHovered(delegateID, index, bHovered)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  self.HoverItemIndex = index
end

function c_UMG_BigMap_Side_Dungeon:BindEvent_Btn_Right_Button_OnClicked()
  if not self.TagInfo then
    return
  end
  if self.bWorldDungeonUnlocked and self:QuickMoveToDungeonTeleportPoint() then
    self:CloseSidePanel()
    return
  end
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  local NavSys = NavModule and NavModule.SubSystems and NavModule.SubSystems.Navigation or nil
  if not NavSys then
    return
  end
  local NavPointInfo = NavSys:GetNavPointInfo(_SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
  if NavPointInfo then
    NavSys:EndNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.NPC)
    self:CloseSidePanel()
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  if FunctionalNPCModule and FunctionalNPCModule.SetNPCNavigation then
    FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
  end
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_Dungeon:Btn_Track_OnButtonClicked()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_Dungeon:OnInput_Gamepad_Y()
  self:Btn_Track_OnButtonClicked()
end

function c_UMG_BigMap_Side_Dungeon:OnInput_Gamepad_LS()
  if self.HoverItemIndex then
    self:OnRewardItemClicked(-1, -1, self.HoverItemIndex)
  end
end

function c_UMG_BigMap_Side_Dungeon:OnInputDeviceChanged_SubClass(DeviceType)
  self.HoverItemIndex = nil
end

function c_UMG_BigMap_Side_Dungeon:CleanupRewardItemDelegates()
  for _, v in pairs(self.RewardItemClickedBindID or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RewardItemClickedBindID = {}
  for _, v in pairs(self.RewardItemHoveredBindID or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.RewardItemHoveredBindID = {}
end

function c_UMG_BigMap_Side_Dungeon:_RequestMultiRewardActivityData(TagInfo)
  local DungeonTypeID = 0
  local C_WorldDungeonNPCTabInfo
  local P_FunctionalNPCTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, TagInfo.TagID)
  if P_FunctionalNPCTableInfo and P_FunctionalNPCTableInfo.TemplateID then
    C_WorldDungeonNPCTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WorldDungeonNPCTable, P_FunctionalNPCTableInfo.TemplateID)
  end
  if C_WorldDungeonNPCTabInfo then
    local P_RepeatableDungeonsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
    local DungeonID = C_WorldDungeonNPCTabInfo.DungeonID or 0
    if 0 == DungeonID and C_WorldDungeonNPCTabInfo.DungeonGroupID and C_WorldDungeonNPCTabInfo.DungeonGroupID > 0 then
      for _, info in pairs(P_RepeatableDungeonsTable) do
        if C_WorldDungeonNPCTabInfo.DungeonGroupID == info.DungeonGroupID then
          DungeonTypeID = info.DungeonTypeID or 0
          break
        end
      end
    else
      local P_RepeatableDungeonsTableInfo = P_RepeatableDungeonsTable[DungeonID]
      if P_RepeatableDungeonsTableInfo then
        DungeonTypeID = P_RepeatableDungeonsTableInfo.DungeonTypeID or 0
      end
    end
    if self.MultiRewardActivityModule then
      self.RequestDungeonTypeID = DungeonTypeID
      self.MultiRewardActivityModule:RequestMultiRewardActivityData(MULTIREWARD_DUNGEON_TYPE, DungeonTypeID)
    end
  end
end

function c_UMG_BigMap_Side_Dungeon:OnMultiRewardActivityDataUpdate(MultiRewardActivityPlayType, TargetID, Data, ErrorCode)
  if 0 ~= ErrorCode or not Data then
    _SP.Logger.Log("c_UMG_BigMap_Side_Dungeon:OnMultiRewardActivityDataUpdate Callback returned empty data  MultiRewardActivityPlayType: ", tostring(MultiRewardActivityPlayType), "   TargetID: ", tostring(TargetID))
    return
  end
  if nil ~= TargetID and TargetID == self.RequestDungeonTypeID and MULTIREWARD_DUNGEON_TYPE == MultiRewardActivityPlayType then
    if self.MultiRewardWidgetBP and self.MultiRewardWidgetBP.Text_Limited then
      local Tips = _SP.FormatMultiRewardActivityTips(Data) or ""
      self.MultiRewardWidgetBP.Text_Limited:SetText(Tips)
    end
    self:SetWidgetLuaBindingValue("Overlay_MidInfo_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BigMap_Side_Dungeon:TrackOnShowDungeonGroup(DungeonGroupID)
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  local GroupTabID = RepeatableDungeonSystem and RepeatableDungeonSystem:GetDungeonTabIDByGroupID(DungeonGroupID)
  if not GroupTabID then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Dungeon:TrackOnShowDungeonGroup GroupTabID not found DungeonGroupID:%s", tostring(DungeonGroupID))
  end
  local PrevSystemGroup = self.ParentSubModule.PrevSwitchingGroup
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideDungeon")
  event_data.stage_category = tostring(GroupTabID)
  event_data.stage_list_id = tostring(DungeonGroupID)
  event_data.enter_type = PrevSystemGroup
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Dungeons, _SP.TrackSystem.Config.SubCategoryType.Battle_Secondary_Interface_Enter, event_data)
end

function c_UMG_BigMap_Side_Dungeon:TrackOnQuickMoveToDungeon(DungeonGroupID)
  local RepeatableDungeonSystem = self:GetOtherSubModule("RepeatableDungeonSystem")
  local GroupTabID = RepeatableDungeonSystem and RepeatableDungeonSystem:GetDungeonTabIDByGroupID(DungeonGroupID)
  if not GroupTabID then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Dungeon:TrackOnQuickMoveToDungeon GroupTabID not found DungeonGroupID:%s", tostring(DungeonGroupID))
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideDungeon")
  event_data.stage_list_id = DungeonGroupID
  event_data.stage_category = tostring(GroupTabID)
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Dungeons, _SP.TrackSystem.Config.SubCategoryType.Quick_Move_Click, event_data)
end

return c_UMG_BigMap_Side_Dungeon
