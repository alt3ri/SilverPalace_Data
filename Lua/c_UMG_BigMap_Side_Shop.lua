local c_UMG_BigMap_Side_Shop = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Base")

function c_UMG_BigMap_Side_Shop:OnInitialize_SubClass()
  self.RewardInfoTab = {}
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

function c_UMG_BigMap_Side_Shop:OnUnInitialize_SubClass()
  if self.BindId_ListReward_EntryInit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryInit)
    self.BindId_ListReward_EntryInit = nil
  end
  if self.BindId_ListReward_EntryReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindId_ListReward_EntryReleased)
    self.BindId_ListReward_EntryReleased = nil
  end
  self:CleanupRewardItemDelegates()
  self.RewardInfoTab = {}
  self.HoverItemIndex = nil
end

function c_UMG_BigMap_Side_Shop:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_Shop:OnShow_SubClass()
  if not self.TagInfo then
    return
  end
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("Overlay_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetTitleText(self.TagInfo)
  self:SetTitleIcon(self.TagInfo)
  self.NPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local MapID = self.NPCTable and self.NPCTable[self.TagInfo.TagID] and self.NPCTable[self.TagInfo.TagID].MapID or nil
  if MapID then
    self:SetPositionText(MapID)
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  local FuncNpcInfoSystem = FunctionalNPCModule and FunctionalNPCModule.SubSystems and FunctionalNPCModule.SubSystems.FuncNpcInfoSystem or nil
  if FuncNpcInfoSystem and self.TagInfo then
    self.NPCInfo = FuncNpcInfoSystem:GetFunctionalNPCIconInfoByNPCInstanceID(self.TagInfo.TagID)
    if self.NPCInfo then
      self:SetWidgetLuaBindingLocalizedText("RichTxt_describe_Text", self.NPCInfo.DescID)
    end
  end
  self:InitShopData()
  self:RefreshTrackBtnText()
end

function c_UMG_BigMap_Side_Shop:DoTrackAfterTransmit()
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

function c_UMG_BigMap_Side_Shop:OnHidden_SubClass()
  self.NPCInfo = nil
  self:CleanupRewardItemDelegates()
  self.RewardInfoTab = {}
  self.HoverItemIndex = nil
end

function c_UMG_BigMap_Side_Shop:RefreshTrackBtnText()
  self.BigMapUtils:SetTrackButtonText(self, _SP.DataManager.DataEnumTypeConfig.NavType.NPC, self.TagInfo.TagID)
end

function c_UMG_BigMap_Side_Shop:InitShopData()
  self.RewardInfoTab = {}
  self:SetWidgetLuaBindingLocalizedText("Txt_RewardTitle_Text", 1040030002)
  self:SetRewardVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.Collapsed)
  if not self.TagInfo then
    return
  end
  local P_FunctionalNPCTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, self.TagInfo.TagID)
  if not P_FunctionalNPCTabInfo or not P_FunctionalNPCTabInfo.TemplateID then
    _SP.Logger.LogCfgError("P_FunctionalNPCTable", self.TagInfo.TagID, nil, "c_UMG_BigMap_Side_Shop:InitShopData : P_FunctionalNPCTable TemplateID is nil, TagID:%q", self.TagInfo.TagID)
    return
  end
  local P_NormalConversationNPCTabInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NormalConversationNPCTable, P_FunctionalNPCTabInfo.TemplateID)
  if not (P_NormalConversationNPCTabInfo and P_NormalConversationNPCTabInfo.Param11) or not P_NormalConversationNPCTabInfo.Param11[1] then
    _SP.Logger.LogCfgError("C_NormalConversationNPCTable", P_FunctionalNPCTabInfo.TemplateID, nil, "c_UMG_BigMap_Side_Shop:InitShopData : C_NormalConversationNPCTable Param11 is nil, TemplateID:%q", P_FunctionalNPCTabInfo.TemplateID)
    return
  end
  local ShopID = P_NormalConversationNPCTabInfo.Param11[1]
  local ShopInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopUITable, ShopID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffShopUITable, ShopID)
  if not ShopInfo then
    _SP.Logger.LogCfgError("C_ShopUITable", ShopID, nil, "c_UMG_BigMap_Side_Shop:InitShopData : C_ShopUITable/C_BuffShopUITable is nil, ShopID:%q", ShopID)
    return
  end
  local LenRewardInfoTab = ShopInfo.GoodsPreview and #ShopInfo.GoodsPreview or 0
  if LenRewardInfoTab <= 0 then
    return
  end
  local RewardRareInfoTab = {}
  for i = 1, LenRewardInfoTab do
    local Id = ShopInfo.GoodsPreview[i]
    self.RewardInfoTab[i] = Id
    RewardRareInfoTab[Id] = 1
    local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
    if PlayerDetailDataModule then
      local ItemTableReader = _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader
      if ItemTableReader then
        local itemData = ItemTableReader:GetItemInfoById(Id) or {}
        RewardRareInfoTab[Id] = itemData.Rare
      end
    end
  end
  table.sort(self.RewardInfoTab, function(a, b)
    if RewardRareInfoTab[a] == RewardRareInfoTab[b] then
      return a < b
    else
      return RewardRareInfoTab[a] > RewardRareInfoTab[b]
    end
  end)
  self:SetRewardVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("List_Reward_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if self.WidgetBP and self.WidgetBP.List_Reward then
    self.WidgetBP.List_Reward:BP_SetListItems(#self.RewardInfoTab)
  end
end

function c_UMG_BigMap_Side_Shop:RefreshRewardList(delegateID, itemIndex, itemWidget)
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

function c_UMG_BigMap_Side_Shop:OnRewardEntryReleased(delegateID, itemIndex, itemWidget)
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

function c_UMG_BigMap_Side_Shop:OnRewardItemClicked(DelegateID, RewardItemID, Index)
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

function c_UMG_BigMap_Side_Shop:OnRewardItemHovered(delegateID, index, bHovered)
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  self.HoverItemIndex = index
end

function c_UMG_BigMap_Side_Shop:BindEvent_Btn_Right_Button_OnClicked()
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
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_Shop:Btn_Track_OnButtonClicked()
  self:BindEvent_Btn_Right_Button_OnClicked()
end

function c_UMG_BigMap_Side_Shop:OnInput_Gamepad_Y()
  self:Btn_Track_OnButtonClicked()
end

function c_UMG_BigMap_Side_Shop:OnInput_Gamepad_LS()
  if self.HoverItemIndex then
    self:OnRewardItemClicked(-1, -1, self.HoverItemIndex)
    return
  end
end

function c_UMG_BigMap_Side_Shop:OnInputDeviceChanged_SubClass(DeviceType)
  self.HoverItemIndex = nil
end

function c_UMG_BigMap_Side_Shop:CleanupRewardItemDelegates()
  for _, v in pairs(self.RewardItemClickedBindID or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RewardItemClickedBindID = {}
  for _, v in pairs(self.RewardItemHoveredBindID or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.RewardItemHoveredBindID = {}
end

return c_UMG_BigMap_Side_Shop
