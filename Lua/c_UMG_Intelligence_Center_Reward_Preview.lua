local c_UMG_Intelligence_Center_Reward_Preview = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Reward_Preview:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.Bind_List = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.RefreshListItem)
  self.Bind_ListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.ReleasedListItem)
  self.Bind_SubList = {}
  self.Bind_SubListReleased = {}
  self.Bind_SubClick = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  self.Data_Module = self:GetOtherSubModule("IntelCenter")
  self:InitInfo()
  self:InitTrans()
end

function c_UMG_Intelligence_Center_Reward_Preview:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.Bind_List then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_List)
  end
  if self.Bind_ListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ListReleased)
  end
  for _, v in pairs(self.Bind_SubList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.Bind_SubListReleased) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.Bind_SubClick) do
    for i, j in pairs(v) do
      _SP.DelegateEntry:UnRegisterCppDelegate(j)
    end
  end
end

function c_UMG_Intelligence_Center_Reward_Preview:InitInfo()
  self.RewardInfoTab = {}
  self.LevelIdSortTab = {}
  local LevelIdSortTabLen = 0
  local LevelTab = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_IntelLevel)
  for _, info in pairs(LevelTab) do
    if info.Reward then
      LevelIdSortTabLen = LevelIdSortTabLen + 1
      self.LevelIdSortTab[LevelIdSortTabLen] = info.IntelLevel
      self.RewardInfoTab[info.IntelLevel] = {}
      local RewardTabLen = #info.Reward
      for i = 1, RewardTabLen do
        local RewardIdStr, RewardNumStr = self:SplitRewardStrKeyValue(info.Reward[i])
        local RewardId = tonumber(RewardIdStr)
        self.RewardInfoTab[info.IntelLevel][i] = {Id = RewardId, NumStr = RewardNumStr}
      end
    end
  end
  table.sort(self.LevelIdSortTab)
  self.C_ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
end

function c_UMG_Intelligence_Center_Reward_Preview:OnShow()
  self.CurLevel = self.Data_Module:GetIntelLevel()
  self.WidgetBP.List_Reward:BP_SetListItems(#self.LevelIdSortTab)
  self.WidgetBP.List_Reward:ScrollToTop()
end

function c_UMG_Intelligence_Center_Reward_Preview:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1890000071)
  self.LevelTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1890000072)
end

function c_UMG_Intelligence_Center_Reward_Preview:OnHidden()
end

function c_UMG_Intelligence_Center_Reward_Preview:RefreshListItem(delegateID, itemIndex, itemWidget)
  local itemIndexN = itemIndex + 1
  local LevelN = self.LevelIdSortTab[itemIndexN]
  local LvStr = tostring(LevelN)
  itemWidget.Txt_Num:SetText(LvStr)
  itemWidget.Txt_Level:SetText(self.LevelTextStr)
  self.Bind_SubList[itemIndexN] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(itemWidget.List_Reward.BP_OnEntryInitialized, self, self.RefreshListItemSubChild, itemIndexN)
  self.Bind_SubListReleased[itemIndexN] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(itemWidget.List_Reward.BP_OnEntryReleased, self, self.ReleasedListItemSubChild, itemIndexN)
  local RewardTab = self.RewardInfoTab[LevelN] or {}
  itemWidget.List_Reward:BP_SetListItems(#RewardTab)
end

function c_UMG_Intelligence_Center_Reward_Preview:ReleasedListItem(delegateID, itemIndex, itemWidget)
  local itemIndexN = itemIndex + 1
  if self.Bind_SubList[itemIndexN] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_SubList[itemIndexN])
    self.Bind_SubList[itemIndexN] = nil
  end
  if self.Bind_SubListReleased[itemIndexN] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_SubListReleased[itemIndexN])
    self.Bind_SubListReleased[itemIndexN] = nil
  end
  if self.Bind_SubClick[itemIndexN] then
    for _, v in pairs(self.Bind_SubClick[itemIndexN]) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    self.Bind_SubClick[itemIndexN] = nil
  end
end

function c_UMG_Intelligence_Center_Reward_Preview:RefreshListItemSubChild(delegateID, itemIndex, itemWidget, ParentIndexN)
  local itemIndexN = itemIndex + 1
  local LevelN = self.LevelIdSortTab[ParentIndexN]
  local RewardTab = self.RewardInfoTab[LevelN] or {}
  local RewardInfo = RewardTab[itemIndexN]
  if RewardInfo then
    local ItemInfo = self.C_ItemUITable[RewardInfo.Id]
    if not ItemInfo then
      return
    end
    local RarePath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemInfo.Rare)
    if RarePath then
      self.IconLoader:LoadIcon(RarePath, self, self.OnLoadListIcon, "Img_Bg_Quality", ParentIndexN - 1, itemIndex)
    end
    if ItemInfo.Icon then
      self.IconLoader:LoadIcon(ItemInfo.Icon, self, self.OnLoadListIcon, "Img_Item", ParentIndexN - 1, itemIndex)
    end
    itemWidget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
    itemWidget.ItemContent.Txt_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    itemWidget.ItemContent.Txt_Num:SetText(RewardInfo.NumStr)
    itemWidget:WBPSetSelect(false)
    if not self.Bind_SubClick[ParentIndexN] then
      self.Bind_SubClick[ParentIndexN] = {}
    end
    self.Bind_SubClick[ParentIndexN][itemIndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self.OnClicked_SubItem, ParentIndexN, itemIndexN)
  end
  local State = LevelN <= self.CurLevel and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(itemWidget, State)
end

function c_UMG_Intelligence_Center_Reward_Preview:ReleasedListItemSubChild(delegateID, itemIndex, itemWidget, ParentIndexN)
  if self.Bind_SubClick[ParentIndexN] and self.Bind_SubClick[ParentIndexN][itemIndex + 1] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_SubClick[ParentIndexN][itemIndex + 1])
    self.Bind_SubClick[ParentIndexN][itemIndex + 1] = nil
  end
end

function c_UMG_Intelligence_Center_Reward_Preview:OnClicked_SubItem(delegateID, ParentIndexN, itemIndexN)
  _SP.Logger.Log("c_UMG_Intelligence_Center_Reward_Preview:OnClicked_SubItem", ParentIndexN, itemIndexN)
  if not self.PopupSystem then
    return
  end
  local LevelN = self.LevelIdSortTab[ParentIndexN]
  local RewardTab = self.RewardInfoTab[LevelN] or {}
  local ItemIdIntTab = {}
  for k, v in pairs(RewardTab) do
    ItemIdIntTab[k] = v.Id
  end
  local args = {
    ItemListIds = ItemIdIntTab,
    CurClickIndex = itemIndexN or 1
  }
  self.PopupSystem:OnShowPropsTips(args, "IntelligenceCenterReward")
end

function c_UMG_Intelligence_Center_Reward_Preview:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.Log("c_UMG_Intelligence_Center_Reward_Preview:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent")
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Intelligence_Center_Reward_Preview:OnLoadListIcon(IconAsset, IconName, ListIndex1, ListIndex2)
  if not IconAsset then
    return
  end
  local ItemWidget = self.WidgetBP.List_Reward:GetEntryWidgetFromItem(ListIndex1)
  if not ItemWidget then
    return
  end
  local SubWidget = ItemWidget.List_Reward:GetEntryWidgetFromItem(ListIndex2)
  if not SubWidget then
    return
  end
  SubWidget.ItemContent[IconName]:SetBrushFromTexture(IconAsset)
end

function c_UMG_Intelligence_Center_Reward_Preview:SplitRewardStrKeyValue(rewardTabStr)
  local pos = string.find(rewardTabStr, "=")
  if pos then
    return string.sub(rewardTabStr, 1, pos - 1), string.sub(rewardTabStr, pos + 1)
  else
    return rewardTabStr, ""
  end
end

return c_UMG_Intelligence_Center_Reward_Preview
