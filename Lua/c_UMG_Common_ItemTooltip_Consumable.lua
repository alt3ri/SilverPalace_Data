local c_UMG_Common_ItemTooltip_Consumable = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_ItemTooltip_Consumable:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MainPanel_Image_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Image_ItemIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FoodEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GetMethod_Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ItemType_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemCollection_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_Common_ItemTooltip_Consumable:OnUnInitialize()
end

function c_UMG_Common_ItemTooltip_Consumable:OnShow()
end

function c_UMG_Common_ItemTooltip_Consumable:OnHidden()
end

function c_UMG_Common_ItemTooltip_Consumable:ItemTooltip_Consumable_Init(ParentSubModule, Tag, OpenType, bHideGetWay)
  self.ParentSubModule = ParentSubModule
  self.AccessPathModule = ParentSubModule:GetOtherSubModule("AccessPath")
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  self.itemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_Common_ItemTooltip_Consumable" .. Tag)
  self.ItemData = {}
  self.PopupModule = self.ParentSubModule:GetOtherSubModule("Popup")
  self.OpenType = OpenType
  self.bHideGetWay = bHideGetWay
  self.TimedItemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.TimedItem)
  if self.TimedItemController then
    self.TimedItemController:ItemTooltip_TimedItem_Init()
  end
end

function c_UMG_Common_ItemTooltip_Consumable:ItemTooltip_Consumable_UnInit()
  if self.TimedItemController then
    self.TimedItemController:ItemTooltip_TimedItem_UnInit()
    self.TimedItemController = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.bindInitJump then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitJump)
  end
  self.bindInitJump = nil
  if self.BindFoodAttrDataID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindFoodAttrDataID)
    self.BindFoodAttrDataID = nil
  end
  if self.WidgetBP.GetMethod and self.WidgetBP.GetMethod.UniFallView_MethodList then
    self.WidgetBP.GetMethod.UniFallView_MethodList:ClearItems()
  end
  if self.WidgetBP.FoodEffect and self.WidgetBP.FoodEffect.UniFallView then
    self.WidgetBP.FoodEffect.UniFallView:ClearItems()
  end
  if self.BindClickJump then
    for _, v in pairs(self.BindClickJump) do
      if v then
        _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
        _SP.DelegateEntry:UnRegisterCppDelegate(v.OnHovered)
      end
    end
  end
  self.BindClickJump = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
  self.SourceDatas = nil
  self.IconPathList = nil
  self.attrDescTextList = nil
  self.ItemData = nil
  self.OpenType = nil
end

function c_UMG_Common_ItemTooltip_Consumable:ShowItemToolTip(ItemData)
  if not ItemData then
    _SP.Logger.LogError("c_UMG_Common_ItemTooltip_Consumable:ShowItemToolTip ItemData is nil")
    return
  end
  self.ItemData = ItemData
  self.ItemID = ItemData.ItemID
  if self.TimedItemController then
    self.TimedItemController:ShowItemToolTip(ItemData)
  end
  self:OnShowItemToolTip()
  self:ShowGetWayInfo()
  if self.WidgetBP.MainPanel and self.WidgetBP.MainPanel.SPScrollBox_Content then
    self.WidgetBP.MainPanel.SPScrollBox_Content:ScrollToStart()
  end
end

function c_UMG_Common_ItemTooltip_Consumable:OnShowItemToolTip()
  self:ShowItemInfo()
  if self.ItemData.BackgroundDesc then
    self.WidgetBP.ItemDesc:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBinding.ItemDesc_Text_PropDescription_Text = _SP.MultiLanguageManager:GetLanguageTransData(self.ItemData.BackgroundDesc)
  else
    self.WidgetBP.ItemDesc:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local ItemNum = 0
  if self.ItemData.item_num then
    ItemNum = self.ItemData.item_num
  elseif self.ItemData.ItemCount then
    ItemNum = self.ItemData.ItemCount
  end
  self.WidgetBinding.Text_Num_Text = "x" .. "<BagInfo_ItemNum>" .. ItemNum .. "</>"
  if self.ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyAttr or self.ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyBuff or self.ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Satiety then
    if self.WidgetBP.FoodEffect then
      if not self.BindFoodAttrDataID then
        self.BindFoodAttrDataID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.FoodEffect.UniFallView.BP_OnEntryInitialized, self, self.AttrDescEntryInitialized)
      end
      self.attrDescTextList = {}
      local OutsideBuffModule = self:GetOtherSubModule("OutsideBuff")
      local BuffList = self.ItemData.AttrData and self.ItemData.AttrData.BuffList
      if OutsideBuffModule and BuffList then
        for index, buff_id in ipairs(BuffList) do
          self.attrDescTextList[index] = OutsideBuffModule:GetBuffDescText(buff_id) or ""
        end
      end
      self.IconPathList = self:GetOtherSubModule("ItemTableReader"):GetShowEffectIconByID(self.ItemData.item_id) or {}
      local Len = #self.attrDescTextList
      self.WidgetBinding.FoodEffect_Visibility = Len > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
      self.WidgetBP.FoodEffect.UniFallView:BP_ResetItems(Len)
    end
    self.WidgetBinding.ItemCollection_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Common_ItemTooltip_Consumable:AttrDescEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  local DescText = self.attrDescTextList and self.attrDescTextList[Index]
  local iconPath = self.IconPathList[Index]
  if not Widget or not DescText then
    return
  end
  Widget.WidgetSwitcher_Attr:SetActiveWidgetIndex(0)
  if Widget.SPRichTextBlock then
    Widget.SPRichTextBlock:SetText(DescText)
  end
  if Widget.Buff_Icon and iconPath and "" ~= iconPath then
    self.IconLoader:LoadIcon(iconPath, self, self.OnLoadIcon, Index)
  end
end

function c_UMG_Common_ItemTooltip_Consumable:OnLoadIcon(Image, Index)
  local Widget = self.WidgetBP.FoodEffect.UniFallView:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Buff_Icon:SetBrushFromTexture(Image)
  end
end

function c_UMG_Common_ItemTooltip_Consumable:ShowItemInfo()
  local ItemID = self.ItemData.ItemTID or self.ItemData.ItemID
  local ItemTableReader = _SP.ModuleManager.CurrentModule ~= nil and _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader or nil
  local ItemConfig = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(ItemID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemID)
  if not ItemConfig or not ItemConfig.Name then
    _SP.Logger.LogCfgError("C_ItemUITable", ItemID, nil, "c_UMG_Common_ItemTooltip_Consumable:ShowEquipInfo ItemConfig is nil, ItemTID: %d", ItemID)
    return
  end
  local Rare = ItemConfig.Rare
  local BGPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, Rare)
  self.IconLoader:LoadIcon(BGPath, self, self.OnLoadItemBG)
  self.WidgetBinding.MainPanel_Text_ItemName_Text = _SP.MultiLanguageManager:GetLanguageTransData(ItemConfig.Name)
  if ItemConfig.Desc then
    local Desc = ItemConfig.Desc
    local DescText
    if self.itemTableReader then
      DescText = self.itemTableReader:FormatItemDescription(Desc, ItemConfig.DescParams)
    else
      DescText = _SP.MultiLanguageManager:GetLanguageTransData(Desc)
    end
    self.WidgetBinding.ItemInfo_Text_Description_Text = DescText
    self.WidgetBP.ItemInfo:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.ItemInfo:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if ItemConfig.Icon then
    self.IconLoader:LoadIcon(ItemConfig.Icon, self, self.OnLoadItemIcon)
  end
  self:SetItemTypeDesc(self.ItemData.TypeDesc)
end

function c_UMG_Common_ItemTooltip_Consumable:OnLoadItemBG(Image)
  if Image then
    self.WidgetBinding.MainPanel_Image_Quality_SetBrushFromTexture = Image
  end
end

function c_UMG_Common_ItemTooltip_Consumable:OnLoadItemIcon(Image)
  if Image then
    self.WidgetBinding.MainPanel_Image_ItemIcon_SetBrushFromTexture = Image
  end
end

function c_UMG_Common_ItemTooltip_Consumable:SetItemTypeDesc(TextID)
  local ItemTypeDesc = TextID and _SP.MultiLanguageManager:GetLanguageTransData(TextID) or ""
  self.WidgetBinding.Text_ItemType_Text = ItemTypeDesc
end

function c_UMG_Common_ItemTooltip_Consumable:ShowGetWayInfo()
  if self.BindClickJump then
    for _, v in pairs(self.BindClickJump) do
      if v then
        _SP.DelegateEntry:UnRegisterCppDelegate(v.OnClicked)
        _SP.DelegateEntry:UnRegisterCppDelegate(v.OnHovered)
      end
    end
  end
  self.BindClickJump = {}
  if self.bHideGetWay then
    self.SourceDatas = {}
    if self.WidgetBP.GetMethod and self.WidgetBP.GetMethod.UniFallView_MethodList then
      self.WidgetBP.GetMethod.UniFallView_MethodList:ClearItems()
    end
    self.WidgetBinding.ItemDesc_Img_Line_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.GetMethod_Visibility = UE.ESlateVisibility.Collapsed
    return
  end
  local access_path_ids = self.ItemData.AccessPathIDs
  self.SourceDatas = {}
  if self.AccessPathModule and access_path_ids then
    self.AccessPathModule:BuildAccessPathDataList(access_path_ids, self.SourceDatas)
  end
  if not self.bindInitJump then
    self.bindInitJump = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.GetMethod.UniFallView_MethodList.BP_OnEntryInitialized, self, self.JumpEntryInitialized)
  end
  if #self.SourceDatas > 0 then
    local Title = _SP.MultiLanguageManager:GetLanguageTransData(1920100257)
    self.WidgetBinding.GetMethod_Text_GetMethod_Text = Title
    self.WidgetBinding.ItemDesc_Img_Line_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.GetMethod_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.GetMethod.UniFallView_MethodList:BP_ResetItems(#self.SourceDatas)
  else
    self.WidgetBinding.ItemDesc_Img_Line_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.GetMethod_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Common_ItemTooltip_Consumable:JumpEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local sourceData = self.SourceDatas[LuaIndex]
  if not sourceData or not Widget then
    return
  end
  if self.BindClickJump[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickJump[LuaIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickJump[LuaIndex].OnHovered)
  end
  if type(sourceData) == "number" then
    local Desc = _SP.MultiLanguageManager:GetLanguageTransData(sourceData)
    Widget.Text_GetMethod_1:SetText(Desc)
    Widget.Text_GetMethod_2:SetText(Desc)
    Widget.Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Btn_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Image_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    local Desc = sourceData.Title
    local isUnLocked = not sourceData:HasJump() or sourceData:CanJump()
    if Desc then
      Widget.Text_GetMethod_1:SetText(Desc)
      Widget.Text_GetMethod_2:SetText(Desc)
    end
    if isUnLocked then
      Widget.Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget.Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Locked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    Widget.Btn_Select:SetVisibility(sourceData:HasJump() and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    Widget.Image_Arrow:SetVisibility(sourceData:HasJump() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self.BindClickJump[LuaIndex] = {}
    self.BindClickJump[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnClickedJump, LuaIndex)
    self.BindClickJump[LuaIndex].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnHovered, self, self.OnEntryHover, LuaIndex)
  end
end

function c_UMG_Common_ItemTooltip_Consumable:OnClickedJump(DelegateID, LuaIndex)
  local SourceData = self.SourceDatas[LuaIndex]
  _SP.AudioUtil.PlayAudioAt2DSync(14013)
  if not SourceData then
    return
  end
  self:OnBag_ItemGainWayClick()
  local isUnLocked = SourceData:CanJump()
  if not isUnLocked and self.PopupModule then
    self.PopupModule:ShowToastWidgetByID(1010700122)
    return
  end
  SourceData:ExecuteJump()
end

function c_UMG_Common_ItemTooltip_Consumable:OnEntryHover(DelegateID, LuaIndex)
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    return
  end
  if self.WidgetBP.MainPanel and self.WidgetBP.MainPanel.SPScrollBox_Content then
    self.WidgetBP.MainPanel.SPScrollBox_Content:SPScrollWidgetIntoView(self.WidgetBP.GetMethod.UniFallView_MethodList, true, UE.EDescendantScrollDestination.Center, 0)
  end
end

function c_UMG_Common_ItemTooltip_Consumable:OnBag_ItemGainWayClick()
  if _SP.SystemFunctionController:IsSystemFunctionActive(_SP.SystemFunctionController.Config.SystemFunctionType.BagShow) and self.ItemData and (self.ItemData.ItemID or self.ItemData.item_id) then
    local BagModule = self.ParentSubModule:GetOtherSubModule("BagModule")
    local BagShowSystem = BagModule and BagModule:GetSubModuleSystem("BagShow")
    if BagShowSystem then
      BagShowSystem:TrackDataReport_Bag_ItemGainWayClick({
        item_id = self.ItemData.ItemID or self.ItemData.item_id
      })
    end
  end
end

return c_UMG_Common_ItemTooltip_Consumable
