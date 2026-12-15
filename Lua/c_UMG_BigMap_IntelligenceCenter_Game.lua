local c_UMG_BigMap_IntelligenceCenter_Game = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_IntelligenceCenter_Game:OnInitialize_SubClass()
  self.NPCTable = nil
  self.NPCInfo = nil
  self.RewardInfoTab = {}
  self.RewardItemClickedBindID = {}
  self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryInitialized then
    self.BindId_ListReward_EntryInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.RefreshRewardList)
  end
  if self.WidgetBP and self.WidgetBP.List_Reward and self.WidgetBP.List_Reward.BP_OnEntryReleased then
    self.BindId_ListReward_EntryReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnRewardEntryReleased)
  end
end

function c_UMG_BigMap_IntelligenceCenter_Game:OnUnInitialize_SubClass()
  if self.BindId_ListReward_EntryInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryInit)
    self.BindId_ListReward_EntryInit = nil
  end
  if self.BindId_ListReward_EntryReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryReleased)
    self.BindId_ListReward_EntryReleased = nil
  end
  for _, BindID in pairs(self.RewardItemClickedBindID) do
    if BindID then
      _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
    end
  end
  self.RewardItemClickedBindID = nil
end

function c_UMG_BigMap_IntelligenceCenter_Game:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_IntelligenceCenter_Game:OnShow_SubClass()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
  self.NPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  local FuncNpcInfoSystem = FunctionalNPCModule and FunctionalNPCModule.SubSystems and FunctionalNPCModule.SubSystems.FuncNpcInfoSystem or nil
  if self.TagInfo and FuncNpcInfoSystem then
    self.NPCInfo = FuncNpcInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(self.TagInfo.TagID)
    self:RefreshNpcPanel()
  end
  self.ParentSubModule:CloseRegionalExplorationBigMapTitle()
end

function c_UMG_BigMap_IntelligenceCenter_Game:OnHidden_SubClass()
  self.ParentSubModule:OpenRegionalExplorationBigMapTitle()
end

function c_UMG_BigMap_IntelligenceCenter_Game:RefreshNpcPanel()
  if not (self.TagInfo and self.NPCInfo and self.NPCTable) or not self.NPCTable[self.TagInfo.TagID] then
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Txt_RewardTitle_Text", 1890000071)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", self.NPCInfo.DescID)
  local MapID = self.NPCTable[self.TagInfo.TagID].MapID
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  self:SetPositionText(MapID)
  self.BigMapUtils:SetTrackButtonText(self, _SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
  self:InitRewards()
  local TransmitID = self:GetNPCTransmitID(self.TagInfo.TagID)
  if TransmitID then
    self:SetupTransmitButton_Default(TransmitID)
  end
end

function c_UMG_BigMap_IntelligenceCenter_Game:InitRewards()
  if not self.IntelCenterModule then
    return
  end
  local GameplayNPCTabInfo = self.IntelCenterModule:GetGameplayNPCConfig(self.TagInfo.TagID)
  if not GameplayNPCTabInfo or not GameplayNPCTabInfo.PreviewAwardItemID then
    return
  end
  self.RewardInfoTab = GameplayNPCTabInfo.PreviewAwardItemID
  self.WidgetBP.List_Reward:BP_SetListItems(#self.RewardInfoTab)
  self:SetRewardVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_BigMap_IntelligenceCenter_Game:RefreshRewardList(delegateID, itemIndex, itemWidget)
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
    self.RewardItemClickedBindID[ClickWidget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickWidget.Btn_ClickArea.OnClicked, self, self.OnRewardItemClicked, tonumber(RewardIdInt), IndexNum)
  end
end

function c_UMG_BigMap_IntelligenceCenter_Game:OnRewardEntryReleased(delegateID, itemIndex, itemWidget)
  local ClickWidget = itemWidget
  if self.RewardItemClickedBindID[ClickWidget] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardItemClickedBindID[ClickWidget])
    self.RewardItemClickedBindID[ClickWidget] = nil
  end
end

function c_UMG_BigMap_IntelligenceCenter_Game:OnRewardItemClicked(DelegateID, RewardItemID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Shop : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = self.RewardInfoTab,
    CurClickIndex = Index
  }
  self.PopupSystem:OnShowPropsTips(args, "BigMapPanel")
end

function c_UMG_BigMap_IntelligenceCenter_Game:DoTrackAfterTransmit()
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

function c_UMG_BigMap_IntelligenceCenter_Game:BindEvent_Btn_Left_Button_OnClicked()
  if self.IntelCenterModule ~= nil then
    local npc_cfg = self.IntelCenterModule:GetGameplayNPCConfig(self.TagInfo.TagID)
    if nil ~= npc_cfg then
      local event_data = _SP.TrackSystem:GetEventDataFromPool()
      event_data.action_id = _SP.TrackSystem:UpdateActionID("Intel_Center_Game_Goto_Map_Point")
      event_data.game_id = npc_cfg.EntryID
      event_data.map_point_id = npc_cfg.NPCID
      local track_cfg = _SP.TrackSystem.Config
      _SP.TrackSystem:ActiveFunctionalTrack(track_cfg.Event_ID.Click, track_cfg.CategoryType.Intel_Center_Game, track_cfg.SubCategoryType.Goto_Map_Point, event_data)
    end
  end
  c_UMG_BigMap_IntelligenceCenter_Game.Super.BindEvent_Btn_Left_Button_OnClicked(self)
end

function c_UMG_BigMap_IntelligenceCenter_Game:BindEvent_Btn_Right_Button_OnClicked()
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
    NavSys:EndNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.NPC)
    self:CloseSidePanel()
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  if FunctionalNPCModule and FunctionalNPCModule.SetNPCNavigation then
    FunctionalNPCModule:SetNPCNavigation(self.TagInfo.TagID)
  end
  if self.IntelCenterModule ~= nil then
    local npc_cfg = self.IntelCenterModule:GetGameplayNPCConfig(self.TagInfo.TagID)
    if nil ~= npc_cfg then
      local event_data = _SP.TrackSystem:GetEventDataFromPool()
      event_data.action_id = _SP.TrackSystem:UpdateActionID("Intel_Center_Game_Goto_Map_Point")
      event_data.game_id = npc_cfg.EntryID
      event_data.map_point_id = npc_cfg.NPCID
      local track_cfg = _SP.TrackSystem.Config
      _SP.TrackSystem:ActiveFunctionalTrack(track_cfg.Event_ID.Click, track_cfg.CategoryType.Intel_Center_Game, track_cfg.SubCategoryType.Target_Map_Point, event_data)
    end
  end
  self:CloseSidePanel()
end

function c_UMG_BigMap_IntelligenceCenter_Game:Btn_Track_OnButtonClicked()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_IntelligenceCenter_Game:OnInput_Gamepad_Y()
  self:Btn_Track_OnButtonClicked()
end

function c_UMG_BigMap_IntelligenceCenter_Game:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_IntelligenceCenter_Game:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_IntelligenceCenter_Game
