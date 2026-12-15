local c_asePopup_Present = _SP.MakeClass("Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Base")

function c_asePopup_Present:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_CornerTag_Discount_Text_Discount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Icon_CornerTag_Discount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Price_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Price_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Common_Function_Tip_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemPopup_Title_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Slider_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PurchasePopup_ExchangeCount_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PurchasePopup_ExchangeCount_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Common_ChangeQuantity_TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Common_ChangeQuantity_ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_Slider_ChangeCount_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    Common_ChangeQuantity_TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemPopup_Icon_Icon_Prop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemPopup_Icon_Icon_Present_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:OnInitialize_Base()
  self.DropIDTab = {}
  self.Handle_DropItem = {}
  self.Handle_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward_1.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.Handle_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward_1.BP_OnEntryReleased, self, self.ReleasedItemList)
end

function c_asePopup_Present:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemList)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_ItemListReleased)
  self:OnUnInitialize_Base()
end

function c_asePopup_Present:OnShow()
  self:OnShow_Base()
  self:InitGoodsCommonUI()
  local ItemsLen = self:InitListInfo()
  self.WidgetBP.List_Reward_1:BP_SetListItems(ItemsLen)
  local TempLocalText = _SP.MultiLanguageManager:GetLanguageTransData(1010700237)
  self.WidgetBP.Text_Reward_1:SetText(TempLocalText)
  self:RegisterTick_Base()
end

function c_asePopup_Present:OnHidden()
  self:OnHidden_Base()
end

function c_asePopup_Present:InitGoodsIcon(Icon)
  self.WidgetBP.ItemPopup_Icon.SW_Icon:SetActiveWidgetIndex(3)
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Present_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.IconLoader:LoadIcon(Icon, self, self.OnLoadTexture, self.WidgetBP.ItemPopup_Icon.Icon_Present)
end

function c_asePopup_Present:InitListInfo()
  local ItemInfo = self.GoodsClickPopupCommonSys:GetItemInfoData()
  local DropID = ItemInfo and ItemInfo.Param and ItemInfo.Param[1]
  if not DropID then
    return 0
  end
  local RewardShowTab = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(DropID)
  if not RewardShowTab then
    return 0
  end
  local WholeInfo = self.GoodsClickPopupCommonSys:GetWholeGoodsInfo()
  local ItemNum = WholeInfo and WholeInfo.ItemNum or 1
  self.DropIDTab = {}
  for _, RewardShow in pairs(RewardShowTab) do
    local StrItemID, StrItemNum = RewardShow:match("^(.-)=(.*)$")
    local ItemID = tonumber(StrItemID)
    local ItemCount = tonumber(StrItemNum)
    if ItemID and ItemCount then
      self.DropIDTab[_SP.SPUtil.CountTableNum(self.DropIDTab) + 1] = {
        ItemID,
        ItemCount * ItemNum
      }
    end
  end
  return _SP.SPUtil.CountTableNum(self.DropIDTab)
end

function c_asePopup_Present:GetListInfoByIndex(TabIndex)
  return self.DropIDTab[TabIndex]
end

function c_asePopup_Present:RefreshItemList(delegateID, itemIndex, ItemListChild)
  local itemIndexNum = itemIndex + 1
  local ListItemSingleInfo = self:GetListInfoByIndex(itemIndexNum)
  if not ListItemSingleInfo then
    return
  end
  local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, tonumber(ListItemSingleInfo[1]))
  if not ItemUIInfo then
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, ItemListChild.UMG_Common_Item_Small, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemUIInfo.ID, ListItemSingleInfo[2], nil, true)
  local TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(ItemUIInfo.Name)
  ItemListChild.Text_Review:SetText(TempTextStr)
  if self.Handle_DropItem[itemIndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_DropItem[itemIndexNum])
  end
  self.Handle_DropItem[itemIndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.UMG_Common_Item_Small.Btn_ClickArea.OnClicked, self, self.OnClicked_DropItem, itemIndexNum)
end

function c_asePopup_Present:ReleasedItemList(delegateID, itemIndex, ItemListChild)
  local itemIndexNum = itemIndex + 1
  if self.Handle_DropItem[itemIndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_DropItem[itemIndexNum])
    self.Handle_DropItem[itemIndexNum] = nil
  end
end

function c_asePopup_Present:OnClicked_DropItem(DelegateID, itemIndexNum)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_asePopup_Present : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemIdIntTab = {}
  local DropIDTabLen = _SP.SPUtil.CountTableNum(self.DropIDTab)
  if DropIDTabLen > 0 then
    for i = 1, DropIDTabLen do
      ItemIdIntTab[i] = tonumber(self.DropIDTab[i][1])
    end
  end
  local args = {ItemListIds = ItemIdIntTab, CurClickIndex = itemIndexNum}
  self.PopupSystem:OnShowPropsTips(args, "GoodsClickPopupUI")
end

return c_asePopup_Present
