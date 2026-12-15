local c_UMG_Popup_DecomposeConfirm = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local EDecomposeType = _SP.DataManager.DataEnumTypeConfig.EDecomposeType
local EquipmentSortType = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType
local EquipmentSortOrder = _SP.DataManager.DataEnumTypeConfig.EquipmentSortOrder
local RefinePetalCount = 5

function c_UMG_Popup_DecomposeConfirm:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Button_Cancel_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Button_Confirm_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_DecomposeTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_ReturnTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRich_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Return_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EmptyPlaceHolder_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Button_Cancel_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Button_Confirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.DUISystem = self:GetSubModuleSystem("DecomposeUI")
  self.DecomposeModule = self:GetOtherSubModule("Decompose")
  self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.Popup = self:GetOtherSubModule("Popup")
  self.DecomposeItems = {}
  self.ResultItems = {}
  self.ItemClickBind = {}
  self.ReturnItemsClickBind = {}
  self.ImgTable = {}
  self:BindListEvent()
end

function c_UMG_Popup_DecomposeConfirm:OnUnInitialize()
  if self.ItemInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemInitHandle)
    self.ItemInitHandle = nil
  end
  if self.ItemReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemReleasedHandle)
    self.ItemReleasedHandle = nil
  end
  if self.MaterialInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MaterialInitHandle)
    self.MaterialInitHandle = nil
  end
  if self.MaterialReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MaterialReleasedHandle)
    self.MaterialReleasedHandle = nil
  end
  for _, Bind in pairs(self.ItemClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Bind)
  end
  self.ItemClickBind = {}
  for _, Bind in pairs(self.ReturnItemsClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Bind)
  end
  self.ReturnItemsClickBind = {}
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Popup_DecomposeConfirm:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Button_Cancel_WBPText", 1010300252)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Button_Confirm_WBPText", 1012100009)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Button_Cancel_Key_Console_Txt_Key_Text", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Button_Confirm_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Title_Text", 1012100001)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_DecomposeTips_Text", 1012100002)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_ReturnTips_Text", 1012100003)
  self:SetWidgetLuaBindingLocalizedText("SPRich_Tips_Text", 1012100004)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1012100015)
  self.CurDecomposeType = self.DUISystem:GetCurrDecomposeType()
  self.DecomposeItems = self:GetDecomposeItems()
  self.ResultItems = self.DUISystem:CalculateSelectedDecomposeResult()
  local DecomposeItemsCount = _SP.CountOfTableValue(self.DecomposeItems)
  local ResultItemsCount = _SP.CountOfTableValue(self.ResultItems)
  self.WidgetBP.UniFallView_DecomposeList:BP_SetListItems(DecomposeItemsCount)
  self.WidgetBP.UniFallView_ReturnList:BP_SetListItems(ResultItemsCount)
  self.WidgetBinding.Overlay_Return_Content_Visibility = ResultItemsCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_Common_EmptyPlaceHolder_Visibility = ResultItemsCount > 0 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_Popup_DecomposeConfirm:OnHidden()
end

function c_UMG_Popup_DecomposeConfirm:BindListEvent()
  self.ItemInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_DecomposeList.BP_OnEntryInitialized, self, self.OnItemInitialized)
  self.ItemReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_DecomposeList.BP_OnEntryReleased, self, self.OnItemReleased)
  self.MaterialInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_ReturnList.BP_OnEntryInitialized, self, self.OnMaterialInitialized)
  self.MaterialReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_ReturnList.BP_OnEntryReleased, self, self.OnMaterialReleased)
end

function c_UMG_Popup_DecomposeConfirm:OnItemInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local ItemList = self.WidgetBP.UniFallView_DecomposeList
  local ItemID = self.CurDecomposeType ~= EDecomposeType.Equip and self.DecomposeItems[ItemIndex].ItemID or self.DecomposeItems[ItemIndex].ItemTID
  self.ItemClickBind[ItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_temIcon_Small_2K.Button_OnSele.OnClicked, self, self.OnClicked_ListItems, ItemIndex, false)
  local Args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false
  }
  self.ImgTable[#self.ImgTable + 1] = _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget.UMG_temIcon_Small_2K, ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_2K, Args, true)
  local Vis_Motive = self.CurDecomposeType == EDecomposeType.Motive and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Widget.Overlay_Star:SetVisibility(Vis_Motive)
  Widget.Image_CharacterTypeIcon:SetVisibility(Vis_Motive)
  Widget.Refine_Item:SetVisibility(UE.ESlateVisibility.Collapsed)
  for i = 1, RefinePetalCount do
    Widget["DecoActive_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.CurDecomposeType == EDecomposeType.Motive then
    local MotiveData = self.DecomposeItems[ItemIndex]
    local Text_Level = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. MotiveData.Level
    Widget.TextBlock_134:SetText(tostring(MotiveData.Refine))
    local IdentityRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, math.floor(MotiveData.Identity))
    local IdentityIconPath = IdentityRow and IdentityRow.IconPath or nil
    self.IconLoader:LoadIcon(IdentityIconPath, self, self.OnLoadIcon, Index, ItemList, "Image_CharacterTypeIcon")
    Widget.UMG_temIcon_Small_2K.TextBlock_ItemNum:SetText(Text_Level)
  end
  if self.CurDecomposeType == EDecomposeType.Equip then
    local EquipData = self.DecomposeItems[ItemIndex]
    local bRefineUnlock = EquipData.IsMainEquipment and self.PlayerDetailModule:IsMainEquipmentEnchantFunctionUnlocked() or not EquipData.IsMainEquipment and self.PlayerDetailModule:IsSubEquipmentRefineFunctionUnlocked()
    local Text_Level = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(EquipData.Level)
    Widget.UMG_temIcon_Small_2K.TextBlock_ItemNum:SetText(EquipData.IsMainEquipment and "1" or Text_Level)
    if bRefineUnlock then
      Widget.Refine_Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local EquipSubAttr = EquipData.SubAttributes
      local RefineLv = 0
      if EquipSubAttr and _SP.SPUtil.CountTableNum(EquipSubAttr) > 0 then
        for i, _ in ipairs(EquipSubAttr) do
          RefineLv = RefineLv + EquipData:GetRefineLevel(i)
        end
      end
      if RefineLv > 0 then
        local MaxRefineLevel = EquipData.IsMainEquipment and self.PlayerDetailModule:GetMainEquipmentRefineLevelMax() or self.PlayerDetailModule:GetSubEquipmentRefineLevelMax()
        local RefineMax = MaxRefineLevel and MaxRefineLevel * _SP.SPUtil.CountTableNum(EquipSubAttr)
        RefineLv = RefineLv == RefineMax and RefinePetalCount or 3
      end
      for i = 1, RefinePetalCount do
        local Vis_Refine = i <= RefineLv and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
        Widget["DecoActive_" .. i]:SetVisibility(Vis_Refine)
      end
    end
  end
  if self.CurDecomposeType == EDecomposeType.Item then
    local ItemData = self.DecomposeItems[ItemIndex]
    Widget.UMG_temIcon_Small_2K.TextBlock_ItemNum:SetText(tostring(ItemData.item_num))
  end
end

function c_UMG_Popup_DecomposeConfirm:OnItemReleased(DelegateID, Index, Widget)
  local NewIndex = Index + 1
  if self.ItemClickBind[NewIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBind[NewIndex])
    self.ItemClickBind[NewIndex] = nil
  end
end

function c_UMG_Popup_DecomposeConfirm:OnMaterialInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local MaterialData = self.ResultItems[ItemIndex]
  if nil == MaterialData then
    return
  end
  local Args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false,
    Num = MaterialData.item_num
  }
  self.ImgTable[#self.ImgTable + 1] = _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget, MaterialData.ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_2K, Args, true)
  self.ReturnItemsClickBind[ItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_OnSele.OnClicked, self, self.OnClicked_ListItems, ItemIndex, true)
end

function c_UMG_Popup_DecomposeConfirm:OnMaterialReleased(DelegateID, Index, Widget)
  local IndexNum = Index + 1
  if self.ReturnItemsClickBind[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ReturnItemsClickBind[IndexNum])
    self.ReturnItemsClickBind[IndexNum] = nil
  end
end

function c_UMG_Popup_DecomposeConfirm:OnClickedItem(DelegateID, ItemIndex)
  local PreSelectIndex = self.SelectItemIndex
  local NewItemIndex = ItemIndex + 1
  local ItemWidget = self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(ItemIndex)
  local PreItemWidget = self.WidgetBP.UniFallView_ItemList:GetEntryWidgetFromItem(PreSelectIndex - 1)
  local ItemData = self.ItemList[NewItemIndex]
  if nil == ItemWidget then
    return
  end
  self.SelectItemIndex = NewItemIndex
end

function c_UMG_Popup_DecomposeConfirm:OnClicked_ListItems(DelegateID, SelectIndex, bResult)
  local ItemList = bResult and self.ResultItems or self.DecomposeItems
  local SelectItem = ItemList and ItemList[SelectIndex] or nil
  if not bResult and self.CurDecomposeType == EDecomposeType.Equip and SelectItem and SelectItem.IsMainEquipment then
    return
  end
  if self.Popup == nil then
    self.Popup = self:GetOtherSubModule("Popup")
    if self.Popup == nil then
      _SP.Logger.LogWarn("c_UMG_Popup_DecomposeConfirm:OnClicked_ListItems Popup is nil")
      return
    end
  end
  local ItemListIds = {}
  for i, v in ipairs(ItemList) do
    local ItemID = not bResult and self.CurDecomposeType == EDecomposeType.Equip and v.ItemTID or v.ItemID
    if ItemID then
      ItemListIds[#ItemListIds + 1] = tonumber(ItemID)
    end
  end
  if #ItemListIds <= 0 then
    _SP.Logger.LogWarn("c_UMG_Popup_DecomposeConfirm:OnClicked_ListItems ItemListIds is empty")
    return
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = SelectIndex}
  self.Popup:OnShowPropsTips(args, "DecomposeUI")
end

function c_UMG_Popup_DecomposeConfirm:OnLoadIcon(Texture, Index, List, IconName)
  local Widget = List:GetEntryWidgetFromItem(Index)
  if not Texture or not Widget then
    return
  end
  Widget[IconName]:SetBrushFromTexture(Texture)
end

function c_UMG_Popup_DecomposeConfirm:GetDecomposeItems()
  self.DecomposeItems = self.DUISystem:GetSelectItems()
  local FinalDecomposeItems = {}
  local bShowTips = false
  for _, DecomposeItem in pairs(self.DecomposeItems) do
    FinalDecomposeItems[#FinalDecomposeItems + 1] = DecomposeItem
    if DecomposeItem.Rare and DecomposeItem.Rare > _SP.DataManager.DataEnumTypeConfig.ItemRare.Blue then
      bShowTips = true
    end
  end
  if self.CurDecomposeType == EDecomposeType.Motive then
    self:SortMotiveItems(FinalDecomposeItems)
  elseif self.CurDecomposeType == EDecomposeType.Item then
    self:SortDecomposeItems(FinalDecomposeItems)
  elseif self.CurDecomposeType == EDecomposeType.Equip then
    local SorterContext = {
      sort_type = EquipmentSortType.Level,
      sort_order = EquipmentSortOrder.Descending,
      character_inst_id = nil
    }
    self.PlayerDetailModule:SortEquipmentData(SorterContext, FinalDecomposeItems)
  end
  self.WidgetBinding.Overlay_Tips_Visibility = bShowTips and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  return FinalDecomposeItems
end

function c_UMG_Popup_DecomposeConfirm:SortDecomposeItems(DecomposeItems)
  if not DecomposeItems then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:SortDecomposeItems: DecomposeItems is nil")
    return
  end
  table.sort(DecomposeItems, function(A, B)
    if A.Rare ~= B.Rare then
      return A.Rare > B.Rare
    elseif A.item_num ~= B.item_num then
      return A.item_num < B.item_num
    else
      return A.ItemID < B.ItemID
    end
  end)
end

function c_UMG_Popup_DecomposeConfirm:SortMotiveItems(DecomposeItems)
  if not DecomposeItems then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:SortMotiveItems: DecomposeItems is nil")
    return
  end
  table.sort(DecomposeItems, function(A, B)
    if A.Rare ~= B.Rare then
      return A.Rare > B.Rare
    else
      return A.UniqueID < B.UniqueID
    end
  end)
end

function c_UMG_Popup_DecomposeConfirm:BindEvent_UMG_Common_Button_Cancel_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Popup_DecomposeConfirm:BindEvent_UMG_Common_Button_Confirm_ButtonClickedEvent()
  self.DUISystem:ReqDecomposeSelectedItems()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Popup_DecomposeConfirm:BindEvent_Button_Return_OnClicked()
  self:OnClicked_ListItems(nil, 1, true)
end

function c_UMG_Popup_DecomposeConfirm:BindEvent_Button_Decompose_OnClicked()
  self:OnClicked_ListItems(nil, 1, false)
end

return c_UMG_Popup_DecomposeConfirm
