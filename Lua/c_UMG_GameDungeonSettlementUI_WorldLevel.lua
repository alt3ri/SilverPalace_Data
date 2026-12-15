local c_UMG_GameDungeonSettlementUI_WorldLevel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GameDungeonSettlementUI_WorldLevel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ButtonExit_ButtonText_Enable_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonExit_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRich_Obtain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTxt_Lv_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonExit_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DungeonsSettlementUISystem = self:GetSubModuleSystem("GameDungeonSettlementUI")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:InitListHandle()
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:OnUnInitialize()
  self:ClearRewardItemListEvents()
  self:UnInitListHandle()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:OnShow()
  self:RefreshUI()
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:OnHidden()
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:OnUpgradeItemListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  if self.DungeonsSettlementUISystem then
    local UpgradeItemDataList = self.DungeonsSettlementUISystem:GetUpgradeItemDataList()
    local UpgradeItemData = UpgradeItemDataList[ItemIndex]
    if _SP.SPUtil.CountTableNum(UpgradeItemData) > 0 then
      local AttrIconPath = UpgradeItemData.IconPath
      Widget.SPRichTextBlock_AttrTitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(UpgradeItemData.TitleTextID))
      Widget.SPRichTextBlock_AttrNum:SetText(tostring(UpgradeItemData.PrevAttr))
      Widget.SPRichTextBlock_PreviewValue:SetText(tostring(UpgradeItemData.CurrAttr))
      self.IconLoader:LoadIcon(AttrIconPath, self, self.OnLoadUpgradeItemAttrIcon, Widget)
    end
  end
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:OnUpgradeItemListReleased(DelegateID, Index, Widget)
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:OnRewardItemListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  if self.DungeonsSettlementUISystem then
    local RewardData = self.DungeonsSettlementUISystem:GetRewardItemDataByIndex(ItemIndex)
    if not RewardData then
      return
    end
    local args = {
      bShowMarkers = false,
      bShowItemNum = true,
      bShowSatiety = false
    }
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget, RewardData.item_id, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mid_2K, args)
    Widget.TextBlock_ItemNum:SetText(tostring(RewardData.item_num))
    self:BindRewardItemListEvent(ItemIndex, Widget)
  end
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:OnRewardItemListReleased(DelegateID, Index, Widget)
  self:ClearRewardItemListEvent(Index + 1)
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:OnLoadUpgradeItemAttrIcon(Image, Widget)
  if Image and Widget then
    Widget.Img_Icon:SetBrushFromTexture(Image)
  end
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:OnRewardItemClicked(DelegateID, ItemIndex)
  if not self.PopupModule then
    _SP.Logger.LogWarn("c_UMG_GameDungeonSettlementUI_WorldLevel : PopupModule is nil")
    return
  end
  if self.DungeonsSettlementUISystem then
    local RewardIDList = self.DungeonsSettlementUISystem:GetRewardItemIDList()
    if _SP.SPUtil.CountTableNum(RewardIDList) > 0 then
      local Args = {
        ItemListIds = RewardIDList,
        CurClickIndex = ItemIndex,
        isShowJumpLocked = true
      }
      self.PopupModule:OnShowPropsTips(Args, "GameDungeonSettlementUI")
    end
  end
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:BindEvent_ButtonExit_Button_OnClicked()
  if self.DungeonsSettlementUISystem then
    local WorldLevelBossSettlementData = self.DungeonsSettlementUISystem:GetWorldLevelBossSettlementData()
    local Callback, LuaObject = WorldLevelBossSettlementData.Callback, WorldLevelBossSettlementData.Luaobject
    self.DungeonsSettlementUISystem:CloseThisWidget()
    if LuaObject and Callback then
      Callback(LuaObject)
    end
  end
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:ClearRewardItemListEvents()
  for index, _ in pairs(self.RewardItemListBindEvents) do
    self:ClearRewardItemListEvent(index)
  end
  self.RewardItemListBindEvents = {}
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:ClearRewardItemListEvent(Index)
  local RewardItemEvent = self.RewardItemListBindEvents[Index]
  if _SP.SPUtil.CountTableNum(RewardItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(RewardItemEvent.OnBtnClicked)
  end
  self.RewardItemListBindEvents[Index] = nil
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:BindRewardItemListEvent(Index, Widget)
  self:ClearRewardItemListEvent(Index)
  if not self.RewardItemListBindEvents[Index] then
    self.RewardItemListBindEvents[Index] = {}
  end
  self.RewardItemListBindEvents[Index] = {
    OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_OnSele.OnClicked, self, self.OnRewardItemClicked, Index)
  }
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:InitListHandle()
  self.UpgradeItemList = self.WidgetBP.List_Item
  self.UpgradeItemListBindEvents = {}
  self.UpgradeItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.UpgradeItemList.BP_OnEntryInitialized, self, self.OnUpgradeItemListInitialized)
  self.UpgradeItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.UpgradeItemList.BP_OnEntryReleased, self, self.OnUpgradeItemListReleased)
  self.RewardItemList = self.WidgetBP.List_reward
  self.RewardItemListBindEvents = {}
  self.RewardItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardItemList.BP_OnEntryInitialized, self, self.OnRewardItemListInitialized)
  self.RewardItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardItemList.BP_OnEntryReleased, self, self.OnRewardItemListReleased)
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:UnInitListHandle()
  if self.UpgradeItemListInitHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UpgradeItemListInitHandle)
    self.UpgradeItemListInitHandle = nil
  end
  if nil ~= self.UpgradeItemListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UpgradeItemListReleaseHandle)
    self.UpgradeItemListReleaseHandle = nil
  end
  if nil ~= self.RewardItemListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemListInitHandle)
    self.RewardItemListInitHandle = nil
  end
  if nil ~= self.RewardItemListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemListReleaseHandle)
    self.RewardItemListReleaseHandle = nil
  end
end

function c_UMG_GameDungeonSettlementUI_WorldLevel:RefreshUI()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.ButtonExit, 1)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1019900041)
  if self.DungeonsSettlementUISystem ~= nil then
    local WorldLevelBossSettlementData = self.DungeonsSettlementUISystem:GetWorldLevelBossSettlementData()
    local RewardItemData = self.DungeonsSettlementUISystem:GetRewardItemIDList()
    local UpgradeItemDataList = WorldLevelBossSettlementData.UpgradeItemDataList
    self.UpgradeItemList:BP_ResetItems(_SP.SPUtil.CountTableNum(UpgradeItemDataList))
    self.RewardItemList:BP_ResetItems(_SP.SPUtil.CountTableNum(RewardItemData))
    self:SetWidgetLuaBindingValue("SPTxt_Lv_Text", WorldLevelBossSettlementData.CurrentWorldLevel)
    self:SetWidgetLuaBindingLocalizedText("SPRich_Obtain_Text", 1930600004)
    self:SetWidgetLuaBindingLocalizedText("ButtonExit_ButtonText_Text", 1010600095)
    self:SetWidgetLuaBindingLocalizedText("ButtonExit_ButtonText_Enable_Text", 1010600095)
    self:SetWidgetLuaBindingValue("ButtonExit_UMG_InputPrompt_Txt_Key_Text", "<img id=\"Gamepad_FaceButton_Right\"/>")
  end
end

return c_UMG_GameDungeonSettlementUI_WorldLevel
