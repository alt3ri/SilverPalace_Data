local c_UMG_SelectGift_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SelectGift_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeQuantity_Num_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SelectGift_Popup_Top_SPText_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup:OnInitialize() PlayerDetailDataModule is nil")
    return
  end
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup:OnInitialize() ItemTableReader is nil")
    return
  end
  self.SelectGiftSystem = self.ParentSubModule:GetSubModuleSystem("SelectGift")
  if not self.SelectGiftSystem then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main:OnInitialize() SelectGiftSystem is nil")
    return
  end
  self.PopupSystem = self:GetOtherSubModule("Popup")
  if not self.PopupSystem then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_Main:OnInitialize() PopupSystem is nil")
    return
  end
  self.BagItemChangedHandle = self.PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.FinishSelectGift)
  self:ResetParam()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", 1010700189)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", 1010700192)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText", 1000001002)
  self.SliderObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.ChangeQuantity)
  if self.SliderObject then
    self.SliderObject:BindChangeValueEvent(self, self.OnChangeValueEvent)
  else
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup:OnInitialize: SliderObject is nil ")
  end
end

function c_UMG_SelectGift_Popup:OnUnInitialize()
  if self.BagItemChangedHandle then
    self.PlayerDetailDataModule:UnRegisterOnBagItemChanged(self.BagItemChangedHandle)
    self.BagItemChangedHandle = nil
  end
  if self.SliderObject then
    self.SliderObject:UnBindChangeValueEvent()
  end
end

function c_UMG_SelectGift_Popup:OnShow()
  self:UpdatePopupTitle()
  self:UpdateSelectPopupGiftUIInfo()
end

function c_UMG_SelectGift_Popup:OnHidden()
  self:ResetParam()
end

function c_UMG_SelectGift_Popup:ResetParam()
  self.UseItem = 1
  self.NeedSelectCount = 1
  self.SelectedIndexSet = {}
  self.EntryControllerIDMap = {}
  self.ItemIDList = {}
end

function c_UMG_SelectGift_Popup:SetGiftItemParam(SelectGiftParam)
  self.SelectGiftParam = SelectGiftParam
  self.ItemList = self.SelectGiftParam.ItemList
  self.NeedSelectCount = self.SelectGiftParam.SelectCount
  for _, ItemData in ipairs(self.ItemList) do
    self.ItemIDList[#self.ItemIDList + 1] = ItemData.ClaimItemID
  end
end

function c_UMG_SelectGift_Popup:UpdatePopupTitle()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", self.SelectGiftParam.Title)
end

function c_UMG_SelectGift_Popup:GetMaxUseCount()
  local ItemCount = self.PlayerDetailDataModule:GetItemCount(self.SelectGiftParam.GiftItemID)
  local GiftItemData = self.ItemTableReader:GetItemInfoById(self.SelectGiftParam.GiftItemID)
  if not GiftItemData then
    _SP.Logger.LogWarn("c_UMG_SelectGift_Popup:GetMaxUseCount: GiftItemData is nil ")
    return ItemCount
  end
  local UseLimit = math.floor(tonumber(GiftItemData.UseLimit) or 0)
  if UseLimit > 0 then
    ItemCount = math.min(ItemCount, UseLimit)
  end
  return ItemCount
end

function c_UMG_SelectGift_Popup:UpdateSelectPopupGiftUIInfo()
  local ItemCount = self.PlayerDetailDataModule:GetItemCount(self.SelectGiftParam.GiftItemID)
  self.UseItem = 1
  if self.SliderObject then
    self.SliderObject:SetParams({
      CurCount = self.UseItem,
      MaxCount = self:GetMaxUseCount(),
      MinCount = 1
    })
  end
  self:SetWidgetLuaBindingLocalizedText("ChangeQuantity_Num_Text_Num_Text", 1010700194, nil, ItemCount)
  local Length = _SP.SPUtil.CountTableNum(self.ItemList)
  if self.WidgetBP.UniFallView_Multi:GetEntryListNum() ~= Length then
    self.WidgetBP.UniFallView_Multi:BP_SetListItems(Length)
  else
    self.WidgetBP.UniFallView_Multi:BP_ResetItems(Length)
  end
  self:RefreshSelectCountText()
  self:RefreshConfirmButtonState()
end

function c_UMG_SelectGift_Popup:BindEvent_UniFallView_Multi_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  self.EntryControllerIDMap[Index] = EntryWidgetControllerID
end

function c_UMG_SelectGift_Popup:BindEvent_UniFallView_Multi_BP_OnEntryReleased()
end

function c_UMG_SelectGift_Popup:BindEvent_UniFallView_Multi_BP_OnListInitFinished()
end

function c_UMG_SelectGift_Popup:GetSelectGiftDataByEntryIndex(EntryIndex)
  return self.ItemList[EntryIndex + 1]
end

function c_UMG_SelectGift_Popup:GetItemIDList()
  return self.ItemIDList
end

function c_UMG_SelectGift_Popup:TryToggleSelectIndex(Index)
  local IsCurSelected = self:IsIndexSelected(Index)
  local CurSelectNum = self:GetCurrentSelectCount()
  if not IsCurSelected and CurSelectNum >= self.NeedSelectCount then
    return false
  end
  self.SelectedIndexSet[Index] = not IsCurSelected
  self:RefreshSelectCountText()
  self:RefreshConfirmButtonState()
  local EntryWidgetController = self.ViewModel:GetWidgetLuaObjectByID(self.EntryControllerIDMap[Index])
  if EntryWidgetController then
    EntryWidgetController:UpdateSelectState(self.SelectedIndexSet[Index])
  end
  return true
end

function c_UMG_SelectGift_Popup:IsIndexSelected(Index)
  return self.SelectedIndexSet[Index] == true
end

function c_UMG_SelectGift_Popup:GetCurrentSelectCount()
  local Count = 0
  for _, IsSelect in pairs(self.SelectedIndexSet) do
    if IsSelect then
      Count = Count + 1
    end
  end
  return Count
end

function c_UMG_SelectGift_Popup:GetAllSelectedIDList()
  local Result = {}
  for Index, IsSelect in pairs(self.SelectedIndexSet) do
    if IsSelect then
      table.insert(Result, self.ItemList[Index + 1].ClaimItemID)
    end
  end
  return Result
end

function c_UMG_SelectGift_Popup:RefreshSelectCountText()
  local CurNum = self:GetCurrentSelectCount()
  local Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700193), self.NeedSelectCount, CurNum, self.NeedSelectCount)
  self.WidgetBinding.UMG_SelectGift_Popup_Top_SPText_Number_Text = Text
end

function c_UMG_SelectGift_Popup:RefreshConfirmButtonState()
  local CurNum = self:GetCurrentSelectCount()
  local bDisable = false
  if CurNum < self.NeedSelectCount then
    bDisable = true
  end
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1:WBPSetDisable(bDisable)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_bDisable", bDisable)
end

function c_UMG_SelectGift_Popup:OnChangeValueEvent(Value)
  self:SetWidgetLuaBindingLocalizedText("ChangeQuantity_Num_Text_Num_Text", 1010700194, nil, Value)
  self.UseItem = Value
end

function c_UMG_SelectGift_Popup:FinishSelectGift()
  self.SelectGiftSystem:TryExitSystem()
end

function c_UMG_SelectGift_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local CurNum = self:GetCurrentSelectCount()
  if CurNum ~= self.NeedSelectCount then
    self.PopupSystem:ShowToastWidgetByID(1010700217)
    return
  end
  local SelectIndexList = self:GetAllSelectedIDList()
  self.ParentSubModule:ConfirmUseSelectAwardItem(self.SelectGiftParam.GiftItemID, self.UseItem, SelectIndexList)
end

function c_UMG_SelectGift_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.SelectGiftSystem:TryExitSystem()
end

function c_UMG_SelectGift_Popup:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self.SelectGiftSystem:TryExitSystem()
end

function c_UMG_SelectGift_Popup:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self.SelectGiftSystem:TryExitSystem()
end

return c_UMG_SelectGift_Popup
