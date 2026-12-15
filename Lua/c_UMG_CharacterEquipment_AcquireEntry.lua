local c_UMG_CharacterEquipment_AcquireEntry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterEquipment_AcquireEntry:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enchant_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enchant_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Use_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Current_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Duplicate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_LevelMaxed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Discard_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Entry_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Enchant_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Discard_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Use_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.TokenInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Token.BP_OnEntryInitialized, self, self.OnTokenInitialized)
  self.PlayerDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.CESystem = self:GetSubModuleSystem("CEData")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self:SetWidgetLuaBindingLocalizedText("Btn_Use_Text_Info_Text", 1011910054)
  self:SetWidgetLuaBindingLocalizedText("Btn_Enchant_Text_Info_Text", 1011900035)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1011900027)
end

function c_UMG_CharacterEquipment_AcquireEntry:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TokenInitHandle)
end

function c_UMG_CharacterEquipment_AcquireEntry:InitEnchantResult(msg)
  self.msg = msg
end

function c_UMG_CharacterEquipment_AcquireEntry:OnShow()
  self.SelectIndex = 1
  self.CurEquipData = self.CESystem:GetSelectEquipmentData()
  self.CESystem:SetOpenEnchantSelect(true)
  self.EnchantBind = self.PlayerDataModule:RegisterEquipmentEnchantDelegate(self, self.UpdateEnchant)
  self.NeedCostItemList = {
    {
      ItemID = self.PlayerDataModule:GetMainEquipmentEnchantCostItemID(),
      Count = self.PlayerDataModule:GetMainEquipmentEnchantCostItemCount(),
      ItemType = 1
    },
    {
      MoneyType = self.PlayerDataModule:GetMainEquipmentEnchantCostMoneyType(),
      MoneyCount = self.PlayerDataModule:GetMainEquipmentEnchantCostMoneyCount(),
      ItemType = 2
    }
  }
  self:UpdateEnchant(self.msg, true)
end

function c_UMG_CharacterEquipment_AcquireEntry:OnHidden()
  self.CESystem:SetOpenEnchantSelect(false)
  if self.EnchantBind ~= nil then
    self.PlayerDataModule:UnRegisterEquipmentEnchantDelegate(self.EnchantBind)
    self.EnchantBind = nil
  end
end

function c_UMG_CharacterEquipment_AcquireEntry:OnTokenInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local CostData = self.NeedCostItemList[LuaIndex]
  if not CostData then
    return
  end
  local IsItemType = 1 == CostData.ItemType
  local ItemID = CostData.ItemID
  local NeedCostCount = CostData.Count
  if not IsItemType then
    ItemID = self.ItemTableReader and self.ItemTableReader:GetItemIDByMoneyType(CostData.MoneyType) or 1
    NeedCostCount = CostData.MoneyCount
  end
  local ItemStockCount = self.PlayerDataModule:GetItemCount(ItemID)
  local bEnough = NeedCostCount <= ItemStockCount
  local TextID = IsItemType and (bEnough and 1011900033 or 1011900034) or bEnough and 1011900031 or 1011900032
  local ItemCountText = _SP.MultiLanguageManager:GetLanguageTransData(TextID)
  if IsItemType then
    ItemCountText = string.gsub(ItemCountText, "{0}", tostring(ItemStockCount))
    ItemCountText = string.gsub(ItemCountText, "{1}", tostring(NeedCostCount))
  else
    ItemCountText = string.gsub(ItemCountText, "{0}", tostring(NeedCostCount))
  end
  Widget.Txt_Num:SetText(ItemCountText)
end

function c_UMG_CharacterEquipment_AcquireEntry:UpdateEnchant(msg, IsFirst)
  if not IsFirst then
    self:PlayAnimation("Switch_In")
  end
  self.msg = msg
  self.WidgetBP.UniFallView_Token:BP_ResetItems(#self.NeedCostItemList)
  local EnchantState = self.CESystem:GetEnchantResultStateByMsg(msg, self.CurEquipData)
  self.CESystem:SetEnchantResultState(EnchantState)
  self.EnchantResultState = EnchantState
  if 0 == EnchantState or 3 == EnchantState then
    self:UpdateNewEntry(msg)
  elseif 1 == EnchantState then
    self:UpdateDuplicateEntry(msg)
  elseif 2 == EnchantState then
    self:UpdateLevelMaxed(msg)
  end
  local IsEnough = self:CheckCostEnough()
  self.WidgetBP.Btn_Enchant:WBPSetDisableNotHit(not IsEnough)
end

function c_UMG_CharacterEquipment_AcquireEntry:UpdateNewEntry(msg)
  self:SetWidgetLuaBindingValue("SW_Entry_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingLocalizedText("Btn_Discard_Text_Info_Text", 1011910053)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_New_Text", 1011910051)
  local EntryNewController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Entry_New)
  local EnchantData = self.CESystem:GetEnchantDataByID(msg.candidate, msg.upgrade and msg.upgrade.enchant_level or 0)
  EntryNewController:SetEnchantData(EnchantData, false, false, true)
  EntryNewController:PlayAnimationByName("Common_In")
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Current_Text", 1011910052)
  self.EnchantDataList = self.CESystem:GetEnchantDataList(self.CurEquipData)
  for Index, EnchantData in ipairs(self.EnchantDataList) do
    if 0 == EnchantData.EnchantID then
      self.SelectIndex = Index
      break
    end
  end
  self.WidgetBP.UniFallView_Entry:BP_ResetItems(#self.EnchantDataList)
  self.WidgetBP.Btn_Use:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CharacterEquipment_AcquireEntry:BindEvent_UniFallView_Entry_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_AcquireEntry:BindEvent_UniFallView_Entry_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_CharacterEquipment_AcquireEntry:BindEvent_UniFallView_Entry_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  EntryController:SetEnchantData(self.EnchantDataList[LuaIndex], nil, true, 1 == LuaIndex)
end

function c_UMG_CharacterEquipment_AcquireEntry:UpdateDuplicateEntry(msg)
  self:SetWidgetLuaBindingValue("SW_Entry_ActiveWidgetIndex", 1)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Duplicate_Text", 1011910055)
  local EnchantDataList = self.CESystem:GetEnchantDataList(self.CurEquipData)
  local SlotIndex = msg.upgrade.enchant_index + 1
  local EntryNewController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Entry_Duplicate)
  EntryNewController:SetEnchantData(EnchantDataList[SlotIndex], false, false, true, true)
  EntryNewController:PlayAnimationByName("Common_In")
  self.WidgetBP.Btn_Use:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Btn_Discard_Text_Info_Text", 1011910063)
end

function c_UMG_CharacterEquipment_AcquireEntry:UpdateLevelMaxed(msg)
  self:SetWidgetLuaBindingValue("SW_Entry_ActiveWidgetIndex", 2)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_LevelMaxed_Text", 1011910056)
  local EnchantDataList = self.CESystem:GetEnchantDataList(self.CurEquipData)
  local SlotIndex = self.CurEquipData:GetEnchantSlotIndex(msg.candidate)
  local EntryNewController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Entry_LevelMaxed)
  EntryNewController:SetEnchantData(EnchantDataList[SlotIndex], true, false, true)
  EntryNewController:PlayAnimationByName("Common_In")
  self.WidgetBP.Btn_Use:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Btn_Discard_Text_Info_Text", 1011910063)
end

function c_UMG_CharacterEquipment_AcquireEntry:BindEvent_Btn_Discard_ButtonClickedEvent()
  if 3 == self.EnchantResultState or 0 == self.EnchantResultState then
    self.PlayerDataModule:Request_EquipmentEnchantConfirm(self.CurEquipData.UID, 0)
    self.ViewModel:CloseWidget(self.WidgetName)
  else
    self.ViewModel:CloseWidget(self.WidgetName)
    self.CESystem:BroadcastEnchantResult(self.msg, true)
  end
  self.CESystem:SetEnchantResultState(-1)
end

function c_UMG_CharacterEquipment_AcquireEntry:BindEvent_Btn_Use_ButtonClickedEvent()
  if 3 == self.EnchantResultState then
    self.ViewModel:OpenWidget("UMG_CharacterEquipment_Popup_ReplaceEntry")
  elseif 0 == self.EnchantResultState then
    self.PlayerDataModule:Request_EquipmentEnchantConfirm(self.CurEquipData.UID, self.SelectIndex)
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_CharacterEquipment_AcquireEntry:BindEvent_Btn_Enchant_ButtonClickedEvent()
  if not self:CheckCostEnough() then
    return
  end
  local EquipData = self.CurEquipData
  local Success = self.PlayerDataModule:Request_EquipmentEnchant(EquipData.UID)
  if not Success then
    _SP.Logger.LogError("c_UMG_CharacterEquipment_AcquireEntry Request_EquipmentEnchant failed")
  end
end

function c_UMG_CharacterEquipment_AcquireEntry:CheckCostEnough()
  for _, CostData in pairs(self.NeedCostItemList) do
    local IsItemType = 1 == CostData.ItemType
    local ItemID = CostData.ItemID
    local NeedCostCount = CostData.Count
    if not IsItemType then
      ItemID = self.ItemTableReader and self.ItemTableReader:GetItemIDByMoneyType(CostData.MoneyType) or 1
      NeedCostCount = CostData.MoneyCount
    end
    local ItemStockCount = self.PlayerDataModule:GetItemCount(ItemID)
    if NeedCostCount > ItemStockCount then
      return false
    end
  end
  return true
end

return c_UMG_CharacterEquipment_AcquireEntry
