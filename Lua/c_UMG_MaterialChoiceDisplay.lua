local c_UMG_MaterialChoiceDisplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MaterialChoiceDisplay:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPRich_Obtain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switch_Materials_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    List_Consumables_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_EquipsParts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ItemComposeSystem = self:GetSubModuleSystem("ItemCompose")
  self.ConsumablesBtnBindIDList = {}
  self:RegisterEquipPartsBind()
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_MaterialChoiceDisplay")
end

function c_UMG_MaterialChoiceDisplay:OnUnInitialize()
  for Index, _ in pairs(self.ConsumablesBtnBindIDList) do
    self:UnRegisterConsumablesEvent(Index)
  end
  self:UnRegisterEquipPartsBind()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_MaterialChoiceDisplay:OnShow()
  self.ItemComposeObject = self.ViewModel:GetWidgetLuaObject("UMG_ItemCompose")
  if not self.ItemComposeObject then
    _SP.Logger.LogWarn("c_UMG_MaterialChoiceDisplay:OnShow ItemComposeObject is nil")
    return
  end
end

function c_UMG_MaterialChoiceDisplay:OnHidden()
end

function c_UMG_MaterialChoiceDisplay:UpdateConsumptionList(MaterialTopTextID, ActiveIndex, DataList, EquipGroup, SynthesisCount, IsCanSynthesized)
  self.IsCanSynthesized = IsCanSynthesized
  self.SynthesisCount = SynthesisCount or 1
  self:SetWidgetLuaBindingLocalizedText("SPRich_Obtain_Text", MaterialTopTextID)
  self:SetWidgetLuaBindingValue("Switch_Materials_ActiveWidgetIndex", ActiveIndex)
  if DataList then
    self.DataList = DataList
    local Len = #DataList
    if 1 == ActiveIndex then
      self.EquipGroup = EquipGroup
      self.WidgetBP.UniFallView_EquipsParts:BP_SetListItems(Len)
      self:SetWidgetLuaBindingValue("UniFallView_EquipsParts_Visibility", Len > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    elseif 0 == ActiveIndex then
      local OldLen = self.WidgetBP.List_Consumables:GetListItems()
      if Len == OldLen then
        self:UpdataConsumablesAllItem(SynthesisCount, true)
      else
        self.WidgetBP.List_Consumables:BP_SetListItems(Len)
      end
      self:SetWidgetLuaBindingValue("List_Consumables_Visibility", Len > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
    self:SetWidgetLuaBindingValue("Overlay_Key_Visibility", 2 == ActiveIndex and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_MaterialChoiceDisplay:UpdateConsumablesQuantity(RecipeID, NowRecipeData)
  self.RecipeID = RecipeID
  self.NowRecipeData = NowRecipeData
end

function c_UMG_MaterialChoiceDisplay:UpdataConsumablesAllItem(SynthesisCount, IsResetBind)
  self.SynthesisCount = SynthesisCount
  if 0 ~= self.WidgetBinding.Switch_Materials_ActiveWidgetIndex then
    return
  end
  local ItemsNum = self.WidgetBP.List_Consumables:GetListItems()
  ItemsNum = math.min(ItemsNum, #self.DataList)
  for i = 1, ItemsNum do
    self:UpdateConsumablesByIndex(i, IsResetBind)
  end
end

function c_UMG_MaterialChoiceDisplay:BindEvent_List_Consumables_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_ItemCompose:BindEvent_List_Equip_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_ItemCompose:BindEvent_List_Equip_BP_OnEntryInitialized EntryController is nil")
    return
  end
  EntryController:InitView()
  local LuaIndex = Index + 1
  self:UpdateConsumablesItem(EntryController, LuaIndex, true)
end

function c_UMG_MaterialChoiceDisplay:UpdateConsumablesItem(EntryController, LuaIndex, IsRestBind)
  local ConsumptionData = self.DataList[LuaIndex]
  if not ConsumptionData then
    _SP.Logger.LogWarn("c_UMG_MaterialChoiceDisplay:UpdateConsumablesItem ConsumptionData is nil")
    return
  end
  EntryController:SetTag_Slot_Reduce("None")
  if -1 == ConsumptionData.ItemID then
    EntryController:SetTag_Slot_Empty("Empty")
    EntryController:SetItemID()
  else
    EntryController:SetTag_Slot_Empty("None")
    if ConsumptionData.ChoiceListID then
      EntryController:SetTag_Slot_Reduce("Switch")
    end
    EntryController:SetItemID(ConsumptionData.ItemID)
    local SynthesisCount = ConsumptionData.Count * (0 == self.SynthesisCount and 1 or self.SynthesisCount)
    local ItemCount = self.ItemComposeSystem:GetItemCountByID(ConsumptionData.ItemID)
    local ShowText
    if SynthesisCount > ItemCount then
      ShowText = "<S_Red20>" .. string.format("%d", ItemCount) .. "</>/" .. string.format("%d", SynthesisCount)
    else
      ShowText = string.format("%d", ItemCount) .. "/" .. string.format("%d", SynthesisCount)
    end
    EntryController:SetItemCountText(ShowText)
  end
  if IsRestBind then
    self:UnRegisterConsumablesEvent(LuaIndex)
    EntryController:UnBindClickedEvent_Btn_ClickArea()
    if -1 == ConsumptionData.ItemID then
      EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedAddConsumeMaterialItem, 0, LuaIndex)
    else
      if ConsumptionData.ChoiceListID then
        local ActiveCornerTagWidget = EntryController:GetNameSlotActiveWidget("Slot_Reduce")
        if ActiveCornerTagWidget then
          ActiveCornerTagWidget.SizeBox_SwitchType:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          self.ConsumablesBtnBindIDList[LuaIndex].Switch = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ActiveCornerTagWidget.Btn_ClickArea.OnClicked, self, self.OnClickedSwitchConsumeMaterialItem, LuaIndex)
        end
      end
      EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedConsumeMaterialItem, 0, LuaIndex)
    end
  end
end

function c_UMG_MaterialChoiceDisplay:OnClickedSwitchConsumeMaterialItem(DeleID, Index)
  local ConsumptionData = self.DataList[Index]
  if -1 ~= ConsumptionData.ItemID and self.ItemComposeSystem then
    self.ItemComposeSystem:OpenMaterialSelection(self.RecipeID)
  end
end

function c_UMG_MaterialChoiceDisplay:OnClickedAddConsumeMaterialItem(DeleID, Index)
  if 0 ~= self.WidgetBinding.Switch_Materials_ActiveWidgetIndex then
    _SP.Logger.LogWarn("c_UMG_MaterialChoiceDisplay OnClickedAddConsumeMaterialItem \229\189\147\229\137\141\230\157\144\230\150\153\233\128\137\230\139\169\231\149\140\233\157\162\233\157\158\230\182\136\232\128\151\229\147\129\229\144\136\230\136\144\239\188\129\239\188\129\239\188\129")
    return
  end
  local ConsumptionData = self.DataList[Index]
  if ConsumptionData then
    self.ItemComposeSystem:OpenMaterialSelection(self.RecipeID)
  end
end

function c_UMG_MaterialChoiceDisplay:OnClickedConsumeMaterialItem(DeleID, Index)
  if self.DataList then
    if self.DataList[Index].ChoiceListID then
      self.ItemComposeSystem:OpenMaterialSelection(self.RecipeID)
    else
      self:OpenFloatingWindow(Index)
    end
  end
end

function c_UMG_MaterialChoiceDisplay:BindEvent_List_Consumables_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  local LuaIndex = Index + 1
  self:UnRegisterConsumablesEvent(LuaIndex)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_ItemCompose:BindEvent_List_Equip_BP_OnEntryInitialized EntryController is nil")
    return
  end
  EntryController:UnBindClickedEvent_Btn_ClickArea()
end

function c_UMG_MaterialChoiceDisplay:UnRegisterConsumablesEvent(LuaIndex)
  local BindIDValue = self.ConsumablesBtnBindIDList[LuaIndex]
  if BindIDValue and BindIDValue.Switch then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindIDValue.Switch)
  end
  self.ConsumablesBtnBindIDList[LuaIndex] = {}
end

function c_UMG_MaterialChoiceDisplay:RegisterEquipPartsBind()
  self.EquipsPartsBindIDMap = {}
  self.EquipsPartsBindIDMap.BtnBindMap = {}
  self.EquipsPartsBindIDMap.BindID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_EquipsParts.BP_OnEntryInitialized, self, self.OnEquipsPartsInitialized)
  self.EquipsPartsBindIDMap.UnBindID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_EquipsParts.BP_OnEntryReleased, self, self.OnEquipsPartsReleased)
end

function c_UMG_MaterialChoiceDisplay:UnRegisterEquipPartsBind()
  if self.EquipsPartsBindIDMap then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EquipsPartsBindIDMap.BindID)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EquipsPartsBindIDMap.UnBindID)
    for _, v in pairs(self.EquipsPartsBindIDMap.BtnBindMap) do
      if v then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
      end
    end
  end
  self.EquipsPartsBindIDMap = {}
  self.EquipsPartsBindIDMap.BtnBindMap = {}
end

function c_UMG_MaterialChoiceDisplay:OnEquipsPartsInitialized(DeleID, Index, Widget)
  self:OnEquipsPartsReleased(DeleID, Index, Widget)
  self.EquipsPartsBindIDMap.BtnBindMap[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnEquipsPartsItemClicked, Index)
  local LuaIndex = Index + 1
  local InID = self.NowRecipeData and self.NowRecipeData.List and self.NowRecipeData.List[LuaIndex]
  local Data = self.ItemComposeSystem:GetEquipmentDataByID(InID)
  local ActiveIndex = self.EquipGroup and self.EquipGroup - 1 or 0
  Widget.Switch_Item:SetActiveWidgetIndex(ActiveIndex)
  if Data then
    local ItemData = self.ItemComposeSystem:GetItemDataByID(InID)
    if ItemData then
      self.IconLoader:LoadIcon(ItemData.Icon, self, self.OnLoadEquipsPartsItem, Index)
    end
    local SoltData = self.ItemComposeSystem:GetEquipmentSlotDataByID(Data.Slot)
    if SoltData then
      Widget:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SoltData.Name))
    end
  end
end

function c_UMG_MaterialChoiceDisplay:OnEquipsPartsItemClicked(DeleID, Index)
  if self.ItemComposeObject then
    self.ItemComposeObject:SwitchingEquipmentProduction(Index)
  end
end

function c_UMG_MaterialChoiceDisplay:OnLoadEquipsPartsItem(Image, Index)
  local InWidget = self.WidgetBP.UniFallView_EquipsParts:GetEntryWidgetFromItem(Index)
  if InWidget and Image then
    InWidget.Img_circle_Icon:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_MaterialChoiceDisplay:OnEquipsPartsReleased(DeleID, Index, Widget)
  if self.EquipsPartsBindIDMap.BtnBindMap[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EquipsPartsBindIDMap.BtnBindMap[Index])
  end
end

function c_UMG_MaterialChoiceDisplay:OpenFloatingWindow(Index)
  local RewardIdList = {}
  local CurClickIndex = Index
  for i, v in ipairs(self.DataList) do
    if -1 ~= v.ItemID then
      RewardIdList[#RewardIdList + 1] = tonumber(v.ItemID)
    elseif i <= Index then
      CurClickIndex = CurClickIndex - 1
    end
  end
  local args = {ItemListIds = RewardIdList, CurClickIndex = CurClickIndex}
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:OnShowPropsTips(args)
  end
end

function c_UMG_MaterialChoiceDisplay:UpdateConsumablesByIndex(LuaIndex, IsResetBind)
  local Widget = self.WidgetBP.List_Consumables:GetEntryWidgetFromItem(LuaIndex - 1)
  if Widget then
    local WidgetController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    if WidgetController then
      self:UpdateConsumablesItem(WidgetController, LuaIndex, IsResetBind)
    end
  end
end

return c_UMG_MaterialChoiceDisplay
