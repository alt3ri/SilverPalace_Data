local c_UMG_SkinMysteryBox_Pool = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SkinMysteryBox_Pool:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    GrandPrize_Text_Addition_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GrandPrize_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GrandPrize_RichText_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GrandPrize_Text_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GrandPrize_Panel_Owned_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.MysteryBoxUISystem = self.ParentSubModule:GetActivitySkinMysteryBoxUISystem()
  if not self.MysteryBoxUISystem then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Pool:OnInitialize() MysteryBoxUISystem is nil")
    return
  end
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.ItemTableReader or not self.PopupModule then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Pool:OnInitialize() module is nil")
  end
  self:SetWidgetLuaBindingLocalizedText("GrandPrize_Text_Addition_Text", 1040500073)
  self:SetWidgetLuaBindingLocalizedText("GrandPrize_RichText_Name_Text", 1040500100)
  self.AdditionRewards = {}
  self.OtherRewards = {}
  self.GrandPrizeRewardList = {}
  self.RewardListClickHandles = {}
  self.UniFallViewClickHandles = {}
  self.RewardListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.GrandPrize.List_Reward.BP_OnEntryInitialized, self, self.OnRewardListEntryInitialized)
  self.RewardListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.GrandPrize.List_Reward.BP_OnEntryReleased, self, self.OnRewardListEntryReleased)
  self.UniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnUniFallViewEntryInitialized)
  self.UniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.OnUniFallViewEntryReleased)
end

function c_UMG_SkinMysteryBox_Pool:OnUnInitialize()
  if self.RewardListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListInitHandle)
    self.RewardListInitHandle = nil
  end
  if self.RewardListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListReleaseHandle)
    self.RewardListReleaseHandle = nil
  end
  if self.UniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewInitHandle)
    self.UniFallViewInitHandle = nil
  end
  if self.UniFallViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewReleaseHandle)
    self.UniFallViewReleaseHandle = nil
  end
  self:ClearAllEntryClicks(self.RewardListClickHandles)
  self:ClearAllEntryClicks(self.UniFallViewClickHandles)
end

function c_UMG_SkinMysteryBox_Pool:OnShow()
end

function c_UMG_SkinMysteryBox_Pool:OnHidden()
end

function c_UMG_SkinMysteryBox_Pool:UpdateGrandPrizeInfo()
  self.OtherRewards = self.MysteryBoxUISystem:GetRewardPool()
  self.WidgetBP.UniFallView:BP_SetListItems(#self.OtherRewards)
  local GrandPrize = self.MysteryBoxUISystem:GetGrandPrizeInfo()
  if not GrandPrize then
    return
  end
  self:SetWidgetLuaBindingValue("GrandPrize_Panel_Owned_Visibility", GrandPrize.bObtained and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.AdditionRewards = self.MysteryBoxUISystem:GetAdditionRewards()
  self.WidgetBP.GrandPrize.List_Reward:BP_SetListItems(#self.AdditionRewards)
  local FirstReward = self.MysteryBoxUISystem:GetFirstReward()
  self.GrandPrizeRewardList = {}
  if FirstReward then
    self.GrandPrizeRewardList[#self.GrandPrizeRewardList + 1] = FirstReward
  end
  for _, RewardData in ipairs(self.AdditionRewards) do
    self.GrandPrizeRewardList[#self.GrandPrizeRewardList + 1] = RewardData
  end
  if not FirstReward then
    return
  end
  if self.ItemTableReader then
    local ItemInfo = self.ItemTableReader:GetItemInfoById(FirstReward.ItemID)
    if ItemInfo then
      local NameID = tonumber(ItemInfo.Name) or 0
      if NameID > 0 then
        self:SetWidgetLuaBindingLocalizedText("GrandPrize_Text_Title_Text", NameID)
      end
    end
  end
  self:SetWidgetLuaBindingLocalizedText("GrandPrize_Text_Title_1_Text", 1040500099, nil, FirstReward.RemainCount or 0)
  local TextColorList = self.WidgetBP.GrandPrize.TextColor:ToTable()
  self.WidgetBP.GrandPrize.Text_Title_1:SetDefaultColorAndOpacity(TextColorList[GrandPrize.bObtained and 2 or 1])
end

function c_UMG_SkinMysteryBox_Pool:OnRewardListEntryInitialized(delegateID, Index, Widget)
  local RewardData = self.AdditionRewards[Index + 1]
  if not RewardData then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardData.ItemID, RewardData.ItemCount, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  self:SetRewardItemState(Widget, RewardData)
  self:BindEntryClick(self.RewardListClickHandles, Widget, self.OnRewardListEntryClicked, Index)
end

function c_UMG_SkinMysteryBox_Pool:OnRewardListEntryReleased(delegateID, Index, Widget)
  self:ClearEntryClick(self.RewardListClickHandles, Index + 1)
end

function c_UMG_SkinMysteryBox_Pool:OnRewardListEntryClicked(DelegateID, Index)
  self:ShowRewardTips(self.GrandPrizeRewardList, Index + 2)
end

function c_UMG_SkinMysteryBox_Pool:OnUniFallViewEntryInitialized(delegateID, Index, Widget)
  local RewardData = self.OtherRewards[Index + 1]
  if not RewardData then
    return
  end
  local ItemWidget = Widget.UMG_Common_Item_Medium
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, ItemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, RewardData.ItemID, RewardData.ItemCount, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  local RemainCount = RewardData.RemainCount or 0
  local TextState = Widget.Text_State
  TextState:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1040500099), tostring(RemainCount)))
  local TextColorList = Widget.Text_Color:ToTable()
  TextState:SetColorAndOpacity(TextColorList[RemainCount > 0 and 1 or 2])
  self:SetRewardItemState(ItemWidget, RewardData)
  self:BindEntryClick(self.UniFallViewClickHandles, ItemWidget, self.OnUniFallViewEntryClicked, Index)
end

function c_UMG_SkinMysteryBox_Pool:OnUniFallViewEntryReleased(delegateID, Index, Widget)
  self:ClearEntryClick(self.UniFallViewClickHandles, Index + 1)
end

function c_UMG_SkinMysteryBox_Pool:OnUniFallViewEntryClicked(DelegateID, Index)
  self:ShowRewardTips(self.OtherRewards, Index + 1)
end

function c_UMG_SkinMysteryBox_Pool:BindEvent_GrandPrize_Btn_Click_OnClicked()
  self:ShowRewardTips(self.GrandPrizeRewardList, 1)
end

function c_UMG_SkinMysteryBox_Pool:BindEvent_Btn_ShowAll_OnClicked()
  local RewardList = {}
  local FirstReward = self.MysteryBoxUISystem:GetFirstReward()
  if FirstReward then
    RewardList[#RewardList + 1] = FirstReward
  end
  for _, RewardData in ipairs(self.MysteryBoxUISystem:GetAdditionRewards()) do
    RewardList[#RewardList + 1] = RewardData
  end
  for _, RewardData in ipairs(self.MysteryBoxUISystem:GetRewardPool()) do
    RewardList[#RewardList + 1] = RewardData
  end
  self:ShowRewardTips(RewardList, 1)
end

function c_UMG_SkinMysteryBox_Pool:SetRewardItemState(Widget, RewardData)
  local ItemUIState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  if RewardData.bObtained or (RewardData.RemainCount or 0) <= 0 then
    ItemUIState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
  end
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, ItemUIState)
end

function c_UMG_SkinMysteryBox_Pool:BindEntryClick(HandleTable, Widget, Callback, Index)
  self:ClearEntryClick(HandleTable, Index + 1)
  HandleTable[Index + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, Callback, Index)
end

function c_UMG_SkinMysteryBox_Pool:ClearEntryClick(HandleTable, TableIndex)
  local Handle = HandleTable[TableIndex]
  if Handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    HandleTable[TableIndex] = nil
  end
end

function c_UMG_SkinMysteryBox_Pool:ClearAllEntryClicks(HandleTable)
  for TableIndex, Handle in pairs(HandleTable) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    HandleTable[TableIndex] = nil
  end
end

function c_UMG_SkinMysteryBox_Pool:ShowRewardTips(RewardList, TableIndex)
  local ItemIDList = {}
  for _, RewardData in ipairs(RewardList) do
    ItemIDList[#ItemIDList + 1] = RewardData.ItemID
  end
  if self.PopupModule then
    self.PopupModule:OnShowPropsTips({ItemListIds = ItemIDList, CurClickIndex = TableIndex})
  end
end

return c_UMG_SkinMysteryBox_Pool
