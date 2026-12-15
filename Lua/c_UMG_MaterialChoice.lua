local c_UMG_MaterialChoice = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MaterialChoice:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTxt_Materials_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Materials_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_SelectedMaterials_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ItemComposeSystem = self:GetSubModuleSystem("ItemCompose")
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Name_Text", 1880000150)
  self:SetWidgetLuaBindingLocalizedText("Txt_Content_Text", 1880000151)
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_Text_Info_Text", 1880000154)
end

function c_UMG_MaterialChoice:OnUnInitialize()
end

function c_UMG_MaterialChoice:OnShow()
end

function c_UMG_MaterialChoice:OnHidden()
end

function c_UMG_MaterialChoice:SetComposeCostID(InComposeCostID, InSelectConsumables)
  if not self.ItemComposeSystem then
    return
  end
  self.ComposeCostID = InComposeCostID
  self.Material_Data = self.ItemComposeSystem:GetRecipeMaterialByID(InComposeCostID)
  if not self.Material_Data then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:UpdateMaterialsItem self.Material_Data is nil")
    return
  end
  self.SelectConsumables = {}
  self.SelectList = {}
  for _, val in pairs(InSelectConsumables or {}) do
    self.SelectConsumables[val.ItemID] = val.Count
    for index = 1, val.Count do
      table.insert(self.SelectList, val.ItemID)
    end
  end
  local Count = _SP.SPUtil.CountTableNum(self.Material_Data.CostItemID or {})
  local countMap = {}
  for _, id in ipairs(self.Material_Data.CostItemID) do
    countMap[id] = self.ItemComposeSystem:GetItemCountByID(id)
  end
  table.sort(self.Material_Data.CostItemID, function(a, b)
    local countA = countMap[a] or 0
    local countB = countMap[b] or 0
    if countA ~= countB then
      return countA > countB
    end
    return a < b
  end)
  self.WidgetBP.List_Materials:BP_SetListItems(Count)
  self.WidgetBP.List_SelectedMaterials:BP_SetListItems(self.Material_Data.CostItemCount)
  self:UpdataMaterialChoiceTip()
end

function c_UMG_MaterialChoice:BindEvent_List_Materials_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:BindEvent_List_Materials_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:BindEvent_List_Materials_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  EntryController:InitView()
  self:UpdateMaterialsItem(EntryController, LuaIndex)
  local ItemID = self.Material_Data and self.Material_Data.CostItemID and self.Material_Data.CostItemID[LuaIndex]
  EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedMaterialItem, 0, ItemID, Index)
  EntryController:BindClickedEvent_Btn_Reduce(self, self.OnMaterialItemReduce, 0, ItemID)
end

function c_UMG_MaterialChoice:UpdateMaterialsItem(EntryController, LuaIndex)
  if not self.ItemComposeSystem then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:UpdateMaterialsItem self.ItemComposeSystem is nil")
    return
  end
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:UpdateMaterialsItem EntryController is nil")
    return
  end
  local ItemID = self.Material_Data and self.Material_Data.CostItemID and self.Material_Data.CostItemID[LuaIndex]
  local ItemCount = self.ItemComposeSystem:GetItemCountByID(ItemID)
  local ShowText = tostring(ItemCount)
  _SP.UIManager:SetNavigationContextId(EntryController.WidgetBP, 5, false)
  if ItemCount > 0 then
    EntryController:SetTag_Slot_State("None")
    local Count = self.SelectConsumables[ItemID]
    if not Count then
      EntryController:SetTag_Slot_Reduce("None")
    else
      if Count == ItemCount then
        EntryController:SetTag_Slot_State("Mask")
      end
      if Count > 0 then
        ShowText = tostring(Count) .. "/" .. tostring(ItemCount)
      end
      EntryController:SetTag_Slot_Reduce("Reduce")
      _SP.UIManager:SetNavigationContextId(EntryController.WidgetBP, 4, false)
    end
  else
    EntryController:SetTag_Slot_Reduce("None")
    EntryController:SetTag_Slot_State("Mask")
    ShowText = "<S_Red20>0</>"
  end
  EntryController:SetItemID(ItemID)
  EntryController:SetItemCountText(ShowText)
end

function c_UMG_MaterialChoice:BindEvent_List_Materials_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_ItemCompose:BindEvent_List_Materials_BP_OnEntryReleased EntryController is nil")
    return
  end
  EntryController:UnBindClickedEvent_Btn_ClickArea()
  EntryController:UnBindClickedEvent_Btn_Reduce()
end

function c_UMG_MaterialChoice:OnClickedMaterialItem(DeleID, ItemID, Index)
  if not self.ItemComposeSystem then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:OnClickedMaterialItem self.ItemComposeSystem is nil")
    return
  end
  self.WidgetBP.List_Materials:BP_SetSelectedItem(Index)
  local ItemCount = self.ItemComposeSystem:GetItemCountByID(ItemID) or 0
  local Count = self.SelectConsumables[ItemID] or 0
  if ItemCount ~= Count then
    self:AddMaterialsByID(ItemID)
  end
end

function c_UMG_MaterialChoice:OnMaterialItemReduce(DeleID, ItemID)
  self:RemoveMaterialsByID(ItemID)
end

function c_UMG_MaterialChoice:BindEvent_List_SelectedMaterials_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:BindEvent_List_SelectedMaterials_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:BindEvent_List_SelectedMaterials_BP_OnEntryInitialized EntryController is nil")
    return
  end
  if not self.ItemComposeSystem then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:BindEvent_List_SelectedMaterials_BP_OnEntryInitialized self.ItemComposeSystem is nil")
    return
  end
  local LuaIndex = Index + 1
  EntryController:InitView()
  self:UpdateSelectedItem(EntryController, LuaIndex)
  EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedSelectedMaterialItem, 0, LuaIndex)
end

function c_UMG_MaterialChoice:UpdateSelectedItem(EntryController, LuaIndex)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:UpdateSelectedItem EntryController is nil")
    return
  end
  local ItemID = self.SelectList[LuaIndex]
  EntryController:SetItemID(ItemID, 0)
  if not ItemID then
    EntryController:SetTag_Slot_Empty("EmptyPlaceholder")
    return
  end
  EntryController:SetTag_Slot_Empty("None")
end

function c_UMG_MaterialChoice:BindEvent_List_SelectedMaterials_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_MaterialChoice:BindEvent_List_SelectedMaterials_BP_OnEntryReleased EntryController is nil")
    return
  end
  EntryController:UnBindClickedEvent_Btn_ClickArea()
end

function c_UMG_MaterialChoice:OnClickedSelectedMaterialItem(DeleID, LuaIndex)
  self:RemoveMaterialsByIndex(LuaIndex)
end

function c_UMG_MaterialChoice:UpdateMaterialsItemByIndex(LuaIndex)
  local Widget = self.WidgetBP.List_Materials:GetEntryWidgetFromItem(LuaIndex - 1)
  if Widget then
    local WidgetController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    if WidgetController then
      self:UpdateMaterialsItem(WidgetController, LuaIndex)
    end
  end
end

function c_UMG_MaterialChoice:UpdateSelectedItemByIndex(LuaIndex)
  local Widget = self.WidgetBP.List_SelectedMaterials:GetEntryWidgetFromItem(LuaIndex - 1)
  if Widget then
    local WidgetController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    if WidgetController then
      self:UpdateSelectedItem(WidgetController, LuaIndex)
    end
  end
end

function c_UMG_MaterialChoice:AddMaterialsByID(ItemID)
  local Count = _SP.SPUtil.CountTableNum(self.SelectList)
  if Count == self.Material_Data.CostItemCount then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(1880000152)
    end
    return
  end
  self.SelectConsumables[ItemID] = (self.SelectConsumables[ItemID] or 0) + 1
  for LuaIndex, Val in pairs(self.Material_Data.CostItemID) do
    if ItemID == Val then
      self:UpdateMaterialsItemByIndex(LuaIndex)
      break
    end
  end
  for LuaIndex = 1, self.Material_Data.CostItemCount do
    if not self.SelectList[LuaIndex] then
      self.SelectList[LuaIndex] = ItemID
      self:UpdateSelectedItemByIndex(LuaIndex)
      break
    end
  end
  self:UpdataMaterialChoiceTip()
end

function c_UMG_MaterialChoice:RemoveMaterialsByID(ItemID)
  for index = self.Material_Data.CostItemCount, 1, -1 do
    if self.SelectList[index] == ItemID then
      self:RemoveMaterialsByIndex(index)
      break
    end
  end
end

function c_UMG_MaterialChoice:RemoveMaterialsByIndex(Index)
  if self.SelectList[Index] then
    local ItemId = self.SelectList[Index]
    if not self.SelectConsumables[ItemId] then
      return
    end
    self.SelectConsumables[ItemId] = self.SelectConsumables[ItemId] - 1
    if 0 == self.SelectConsumables[ItemId] then
      self.SelectConsumables[ItemId] = nil
    end
    for LuaIndex, Val in pairs(self.Material_Data.CostItemID) do
      if ItemId == Val then
        self:UpdateMaterialsItemByIndex(LuaIndex)
        break
      end
    end
    self.SelectList[Index] = nil
    self:UpdateSelectedItemByIndex(Index)
    self:UpdataMaterialChoiceTip()
  end
end

function c_UMG_MaterialChoice:UpdataMaterialChoiceTip()
  local Text = ""
  local Count = _SP.SPUtil.CountTableNum(self.SelectList)
  if Count == self.Material_Data.CostItemCount then
    self.WidgetBP.Btn_Confirm:WBPSetDisable(false)
    Text = tostring(Count) .. "/" .. tostring(self.Material_Data.CostItemCount)
  else
    self.WidgetBP.Btn_Confirm:WBPSetDisable(true)
    Text = "<S_Red20>" .. tostring(Count) .. "</>/" .. tostring(self.Material_Data.CostItemCount)
  end
  self:SetWidgetLuaBindingLocalizedText("SPTxt_Materials_Text", 1880000153, nil, Text)
end

function c_UMG_MaterialChoice:BindEvent_Btn_Confirm_ButtonClickedEvent()
  local Count = _SP.SPUtil.CountTableNum(self.SelectList)
  if Count == self.Material_Data.CostItemCount then
    self.ItemComposeSystem:SetSelectConsumables(self.SelectList, self.ComposeCostID)
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_MaterialChoice:BindEvent_UMG_Common_Btn_New_ButtonClickedEvent()
  self:BindEvent_Btn_BlankSpace_OnClicked()
end

function c_UMG_MaterialChoice:BindEvent_Btn_BlankSpace_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_MaterialChoice
