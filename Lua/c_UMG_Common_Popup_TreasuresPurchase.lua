local c_UMG_Common_Popup_TreasuresPurchase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Popup_TreasuresPurchase:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Item01_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Item02_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Addition_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.Params = nil
  self.ItemClickHandles = {}
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1000002001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1000002012)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText", 1000001002)
end

function c_UMG_Common_Popup_TreasuresPurchase:OnUnInitialize()
  self:UnBindItemClicks()
  self.SwitcherHandle = nil
  self.Params = nil
end

function c_UMG_Common_Popup_TreasuresPurchase:OnShow()
end

function c_UMG_Common_Popup_TreasuresPurchase:OnHidden()
  self:UnBindItemClicks()
end

function c_UMG_Common_Popup_TreasuresPurchase:InitData(args)
  self.SwitcherHandle = args and args.SwitcherHandle or nil
  local ActiveParams = args and args.ActiveParams or {}
  self.Params = ActiveParams.SingleExchange
  self:Refresh()
end

function c_UMG_Common_Popup_TreasuresPurchase:Refresh()
  local Params = self.Params
  if not Params then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Popup_Top_TextBlock_Title_Text", Params.Title or "")
  self:SetWidgetLuaBindingValue("Text_Addition_Text", Params.Desc or "")
  local ItemTableReader = self.ParentSubModule.ItemTableReaderModule
  self:SetWidgetLuaBindingValue("TextBlock_Item01_Text", self:GetItemName(ItemTableReader, Params.SourceItemID))
  self:SetWidgetLuaBindingValue("TextBlock_Item02_Text", self:GetItemName(ItemTableReader, Params.TargetItemID))
  local NeedSourceCount = Params.NeedSourceCount or 1
  local bEnough = NeedSourceCount <= (Params.SourceOwnedCount or 0)
  local SourceText = bEnough and tostring(NeedSourceCount) or string.format("<S_Red20>%d</>", NeedSourceCount)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, self.WidgetBP.StabilizerItem, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, Params.SourceItemID, SourceText, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, false)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, self.WidgetBP.EnergyItem, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, Params.TargetItemID, tostring(Params.TargetCount or 1), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, false)
  self:UnBindItemClicks()
  self.ItemClickHandles[1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.StabilizerItem.Btn_ClickArea.OnClicked, self, self.OnItemClicked, 1)
  self.ItemClickHandles[2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.EnergyItem.Btn_ClickArea.OnClicked, self, self.OnItemClicked, 2)
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Frame_Popup.UMG_Common_TopInfo_Group)
  if TopInfoController then
    TopInfoController:SetCurrencyInfoList({
      {
        ItemID = Params.SourceItemID,
        bShowAddButton = false
      },
      {
        ItemID = Params.TargetItemID,
        bShowAddButton = false
      }
    })
  end
end

function c_UMG_Common_Popup_TreasuresPurchase:OnItemClicked(DelegateID, Index)
  local Params = self.Params
  if not Params then
    return
  end
  local ItemID = 1 == Index and Params.SourceItemID or Params.TargetItemID
  self.ParentSubModule.PopupModule:OnShowPropsTips({
    ItemListIds = {ItemID},
    CurClickIndex = 1
  })
end

function c_UMG_Common_Popup_TreasuresPurchase:UnBindItemClicks()
  for Index, Handle in pairs(self.ItemClickHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    self.ItemClickHandles[Index] = nil
  end
end

function c_UMG_Common_Popup_TreasuresPurchase:GetItemName(ItemTableReader, ItemID)
  if not ItemTableReader then
    return ""
  end
  local ItemInfo = ItemTableReader:GetItemInfoById(ItemID)
  local NameID = ItemInfo and tonumber(ItemInfo.Name) or 0
  return _SP.MultiLanguageManager:GetLanguageTransData(NameID)
end

function c_UMG_Common_Popup_TreasuresPurchase:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local Params = self.Params
  if not Params then
    return
  end
  if (Params.SourceOwnedCount or 0) < (Params.NeedSourceCount or 1) then
    if Params.OnExchangeFail then
      Params.OnExchangeFail(Params.LuaObject)
    else
      self.ParentSubModule.PopupModule:ShowToastWidgetByID(1010700179)
    end
    self:CloseSelfWidget()
    return
  end
  if Params.ConfirmCallback then
    Params.ConfirmCallback(Params.LuaObject, Params.ConfirmParams)
  end
end

function c_UMG_Common_Popup_TreasuresPurchase:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self:OnCancel()
end

function c_UMG_Common_Popup_TreasuresPurchase:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:OnCancel()
end

function c_UMG_Common_Popup_TreasuresPurchase:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnCancel()
end

function c_UMG_Common_Popup_TreasuresPurchase:BindEvent_Btn_ShowAll_OnClicked()
  local Params = self.Params
  if not Params then
    return
  end
  self.ParentSubModule.PopupModule:OnShowPropsTips({
    ItemListIds = {
      Params.SourceItemID,
      Params.TargetItemID
    },
    CurClickIndex = 1
  })
end

function c_UMG_Common_Popup_TreasuresPurchase:OnCancel()
  local Params = self.Params
  if Params and Params.CancelCallback then
    Params.CancelCallback(Params.LuaObject)
  end
  self:CloseSelfWidget()
end

function c_UMG_Common_Popup_TreasuresPurchase:CloseSelfWidget()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return c_UMG_Common_Popup_TreasuresPurchase
