local c_UMG_UrbanMemoryUI_Submit_OverView_Item = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_UrbanMemoryUI_Submit_OverView_Item:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Level_Light_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Level_Light_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BindItemBtnIDList = {}
  self.BindRewardListInitID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_RewardList.BP_OnEntryInitialized, self, self.UniFallView_RewardList_BP_OnEntryInitialized)
  self.BindRewardListReleaseID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_RewardList.BP_OnEntryReleased, self, self.UniFallView_RewardList_BP_OnEntryReleased)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Txt_Key_Text", 1000001025)
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item:OnUnInitialize()
  if self.BindRewardListInitID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindRewardListInitID)
    self.BindRewardListInitID = nil
  end
  if self.BindRewardListReleaseID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindRewardListReleaseID)
    self.BindRewardListReleaseID = nil
  end
  self:UnRegisterAllBtnBindEvent()
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item:OnShow()
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item:OnHidden()
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item:InitRewardData(RewardLevel, RewardData, RewardState)
  if not RewardData or not RewardData.RewardList then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_OverView_Item:SetRewardData RewardData is nil")
    return
  end
  self:UnRegisterAllBtnBindEvent()
  self.RewardList = RewardData.RewardList
  self.WidgetBP.UniFallView_RewardList:BP_SetListItems(#self.RewardList)
  self.RewardState = RewardState or self.ParentSubModule.SubModuleConfig.RewardStateEnum.Claimed
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_ActiveWidgetIndex", self.RewardState)
  self:SetWidgetLuaBindingValue("SPTextBlock_Level_Light_Text", RewardLevel)
  self:SetWidgetLuaBindingValue("SPTextBlock_Level_Light_1_Text", RewardLevel)
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item:UniFallView_RewardList_BP_OnEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local RewardData = self.RewardList[LuaIndex]
  if not RewardData then
    _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_OverView_Item:UniFallView_RewardList_BP_OnEntryInitialized RewardData is nil")
    return
  end
  self:UnRegisterBtnBindEvent(LuaIndex)
  if not self.BindItemBtnIDList[LuaIndex] then
    self.BindItemBtnIDList[LuaIndex] = {}
  end
  local RewardNum = RewardData.RewardNum or 0
  local RewardID = RewardData.RewardID or 0
  self.BindItemBtnIDList[LuaIndex].ShowItem = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardID, RewardNum, nil, true, nil)
  local IsClaimed = self.RewardState == self.ParentSubModule.SubModuleConfig.RewardStateEnum.Claimed
  Widget.Slot_State:SetVisibility(IsClaimed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if IsClaimed then
    Widget.Slot_State:SetActiveByTag("Received")
    local SlotWidget = Widget.Slot_State:GetActiveChildWidget()
    if SlotWidget then
      SlotWidget:WBPSetState(0)
    end
  end
  self.BindItemBtnIDList[LuaIndex].Click = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedRewardItem, LuaIndex)
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item:UniFallView_RewardList_BP_OnEntryReleased(DelegateID, Index, Widget)
  self:UnRegisterBtnBindEvent(Index + 1)
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item:UnRegisterBtnBindEvent(LuaIndex)
  if self.BindItemBtnIDList[LuaIndex] then
    if self.BindItemBtnIDList[LuaIndex].Click then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindItemBtnIDList[LuaIndex].Click)
    end
    if self.BindItemBtnIDList[LuaIndex].ShowItem then
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.BindItemBtnIDList[LuaIndex].ShowItem)
    end
  end
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item:UnRegisterAllBtnBindEvent()
  for _, v in pairs(self.BindItemBtnIDList) do
    if v.Click then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.Click)
    end
    if v.ShowItem then
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v.ShowItem)
    end
  end
  self.BindItemBtnIDList = {}
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item:OnClickedRewardItem(DelegateID, LuaIndex)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    local ItemListIdsV = {}
    for _, RewardData in pairs(self.RewardList) do
      table.insert(ItemListIdsV, RewardData.RewardID)
    end
    local args = {ItemListIds = ItemListIdsV, CurClickIndex = LuaIndex}
    PopupModule:OnShowPropsTips(args, "UrbanMemorySubmitSystem")
  end
end

return c_UMG_UrbanMemoryUI_Submit_OverView_Item
