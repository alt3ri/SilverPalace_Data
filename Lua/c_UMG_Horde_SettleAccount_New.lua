local c_UMG_Horde_SettleAccount_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Horde_SettleAccount_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_BattleResults_ClaimPrompt_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_BattleResults_ClaimPrompt_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonExit_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_RecordTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_RecordNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RedDot_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_BattleResults_Title_Victory_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RedDot_New_Txt_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ZombieWaveSettlementUISys = self.ParentSubModule:GetSubModuleSystem("ZombieWaveSettlementUI")
  self.ZombieWaveSettlementUISys.Delegate_InitSettleData:Bind(self, self.InitSettleData)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Horde_SettleAccounts : Popup is nil")
  else
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_Text_Title_Text", 1930600001)
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text", 1930600001)
  self:SetWidgetLuaBindingLocalizedText("Txt_RecordTitle_Text", 1930600002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_BattleResults_ClaimPrompt_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_BattleResults_ClaimPrompt_SPTxt_TitleItem_Text", 1830900027)
  self:SetWidgetLuaBindingLocalizedText("ButtonExit_Key_Console_WBPText", 1000001001)
  self.WidgetBP.ButtonExit:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1930600007))
  self.WidgetBP.ButtonReChallenge:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.ButtonReChallenge:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000112))
  self.IsNewTxt = _SP.MultiLanguageManager:GetLanguageTransData(1930600005)
  self:SetWidgetLuaBindingLocalizedText("UMG_RedDot_New_Txt_New_Text", 1930600003)
  self.BindItemsUniFallView = {}
  self.BindItemsUniFallView[#self.BindItemsUniFallView + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.ItemsUniFallView.BP_OnEntryInitialized, self, self.RefreshRewards)
  self.BindItemsUniFallView[#self.BindItemsUniFallView + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.ItemsUniFallView.BP_OnEntryReleased, self, self.ReleasedRewards)
  self.BindTab_RewardItem = {}
end

function c_UMG_Horde_SettleAccount_New:OnUnInitialize()
  self.ZombieWaveSettlementUISys.Delegate_InitSettleData:UnBind()
  self.ZombieWaveSettlementUISys = nil
  for _, v in pairs(self.BindItemsUniFallView) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindItemsUniFallView = nil
  self.RewardList = nil
  self.BindTab_RewardItem = nil
  self.IsNewTxt = nil
end

function c_UMG_Horde_SettleAccount_New:InitSettleData(IsSuccessful, Rewards, IsLimitReached, CountDownTime, Luaobject, KillCount, Callback)
  self.LuaObject = Luaobject
  self.CloseCallBack = Callback
  self.RewardList = Rewards
  self:SetWidgetLuaBindingValue("Txt_RecordNum_Text", KillCount)
  local ZombieWaveFightUISys = self.ParentSubModule:GetSubModuleSystem("ZombieWaveFightUI")
  local _, FightKillCountIsNew, _ = ZombieWaveFightUISys:GetFightKillCountAndIsNew(KillCount)
  self:SetWidgetLuaBindingValue("UMG_RedDot_New_Visibility", FightKillCountIsNew and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Hidden)
  self:ProcessItemSort()
  self.WidgetBP.ItemsUniFallView:BP_SetListItems(#self.RewardList)
  self.ParentSubModule:OpenWidget("UMG_SettlementUI")
end

function c_UMG_Horde_SettleAccount_New:OnShow()
end

function c_UMG_Horde_SettleAccount_New:OnHidden()
end

function c_UMG_Horde_SettleAccount_New:RefreshRewards(DelegateID, Index, ItemWidget)
  local LuaIndex = Index + 1
  local CurItemInfo = self.RewardList[LuaIndex]
  if not CurItemInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_Horde_SettleAccounts:RefreshRewards    Rewards is nil by IndexNum:%d", LuaIndex))
    return
  end
  if self.BindTab_RewardItem[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardItem[LuaIndex].Clicked)
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.BindTab_RewardItem[LuaIndex].ListDelegateID)
  end
  self.BindTab_RewardItem[LuaIndex] = {}
  self.BindTab_RewardItem[LuaIndex].ListDelegateID = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, ItemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, CurItemInfo.item_id, tostring(CurItemInfo.item_num), nil, true)
  self.BindTab_RewardItem[LuaIndex].Clicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemWidget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardItem, LuaIndex)
  _SP.Logger.LogWarn(string.format("c_UMG_Horde_SettleAccounts:RefreshRewards    CurItemInfo.is_new:%s", tostring(CurItemInfo.is_new)))
  ItemWidget.Slot_CornerTag:SetVisibility(CurItemInfo.is_new and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  ItemWidget.Slot_CornerTag:SetActiveByTag("TextTag")
  local TagWidget = ItemWidget.Slot_CornerTag:GetActiveChildWidget()
  if TagWidget then
    TagWidget.Img_Bg:SetColorAndOpacity(TagWidget.ImgBgColor[2])
    TagWidget.Text_CornerTag:SetText(self.IsNewTxt)
  end
end

function c_UMG_Horde_SettleAccount_New:ReleasedRewards(delegateID, Index, ItemWidget)
  local LuaIndex = Index + 1
  if self.BindTab_RewardItem[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_RewardItem[LuaIndex].Clicked)
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.BindTab_RewardItem[LuaIndex].ListDelegateID)
    self.BindTab_RewardItem[LuaIndex] = nil
  end
end

function c_UMG_Horde_SettleAccount_New:OnClicked_RewardItem(delegateID, SelectIndex)
  if not self.RewardList or next(self.RewardList) == nil then
    return
  end
  local Len = _SP.SPUtil.CountTableNum(self.RewardList)
  local ItemListIdsV = {}
  local ItemNumListV = {}
  for i = 1, Len do
    ItemListIdsV[i] = self.RewardList[i].item_id
    if ItemNumListV then
      if self.RewardList[i].item_num > 0 then
        ItemNumListV[i] = self.RewardList[i].item_num
      else
        ItemNumListV = nil
      end
    end
  end
  local args = {
    ItemListIds = ItemListIdsV,
    CurClickIndex = SelectIndex,
    ItemNumList = ItemNumListV
  }
  if self.PopupSystem then
    self.PopupSystem:OnShowPropsTips(args, "DungeonsSettlementUI")
  end
end

function c_UMG_Horde_SettleAccount_New:BindEvent_ButtonExit_ButtonClickedEvent()
  if self.ZombieWaveSettlementUISys then
    self.ZombieWaveSettlementUISys:CloseThisWidget()
  end
  if self.LuaObject and self.CloseCallBack then
    self.CloseCallBack(self.LuaObject)
    self.LuaObject = nil
    self.CloseCallBack = nil
  end
end

function c_UMG_Horde_SettleAccount_New:ProcessItemStack()
  local ItemGroups = {}
  for _, Item in ipairs(self.RewardList) do
    if not ItemGroups[Item.item_id] then
      ItemGroups[Item.item_id] = {
        num = Item.item_num,
        isNotStack = true,
        isNew = Item.is_new
      }
    else
      ItemGroups[Item.item_id].isNotStack = false
      ItemGroups[Item.item_id].num = ItemGroups[Item.item_id].num + Item.item_num
    end
  end
  local MaxStackCount = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "ObtainItemsUIAutoStack")) or 500
  local NewItemList = {}
  for ID, Item in pairs(ItemGroups) do
    if Item.isNotStack == true then
      table.insert(NewItemList, {
        item_id = ID,
        item_num = Item.num,
        is_new = Item.isNew
      })
    else
      local Remain = Item.num
      while Remain > 0 do
        local stackNum = math.min(Remain, MaxStackCount)
        table.insert(NewItemList, {
          item_id = ID,
          item_num = stackNum,
          is_new = Item.isNew
        })
        Remain = Remain - stackNum
      end
    end
  end
  self.RewardList = NewItemList
end

function c_UMG_Horde_SettleAccount_New:ProcessItemSort()
  local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  table.sort(self.RewardList, function(a, b)
    local ItemAInfo = ItemTable[a.item_id]
    local ItemBInfo = ItemTable[b.item_id]
    local rareA = ItemAInfo.Rare and ItemAInfo.Rare or 0
    local rareB = ItemBInfo.Rare and ItemBInfo.Rare or 0
    local itemIDA = a.item_id and a.item_id or 0
    local itemIDB = b.item_id and b.item_id or 0
    if rareA == rareB then
      return itemIDA < itemIDB
    end
    return rareA > rareB
  end)
end

return c_UMG_Horde_SettleAccount_New
