local c_UMG_BagItemInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BagItemInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ShowItemDesIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HungerVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfoHungerIncrease = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMGItemGet = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SourceVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemType = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfoVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LockVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CollectionVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Use_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Use_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BagShowSystem = self.ParentSubModule:GetSubModuleSystem("BagShow")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.StaminaExchangeModule = self:GetOtherSubModule("StaminaExchange")
  self.DecomposeUIModule = self:GetOtherSubModule("DecomposeUI")
  self.bIsDecompose = false
  self.BindClickJump = {}
  self.bindLoad = {}
  self.bindHovered = {}
  self.bindUnHovered = {}
  self.bindPressed = {}
  self.bindReleased = {}
  self.SourceDatas = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_BagItemInfo:OnShow()
  if self.bindAttrData then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindAttrData)
    self.bindAttrData = nil
  end
  self.bindAttrData = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_AttrList.BP_OnEntryInitialized, self, self.AttrDescEntryInitialized)
  self.WidgetBP.UniFallView_AttrList:BP_SetListItems(1)
  self:SetWidgetLuaBindingValue("LockVis", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CollectionVis", UE.ESlateVisibility.Collapsed)
  self.bindReleaseJump = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList.BP_OnEntryReleased, self, self.JumpEntryReleased)
  if self.bindInitJump then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitJump)
    self.bindInitJump = nil
  end
  self.bindInitJump = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList.BP_OnEntryInitialized, self, self.JumpEntryInitialized)
  if self.SourceDatas and #self.SourceDatas > 0 then
    self:OnShowJumpList()
  else
    self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:BP_SetListItems(1)
  end
  if nil ~= self.DecomposeUIModule and self.DecomposeUIModule:GetBIsActive() then
    self.Bind_DecomposeItemUpdate = self.DecomposeUIModule:RegisterOnSelectItemUpdate(self, self.SetDecomposeData)
  end
end

function c_UMG_BagItemInfo:OnUnInitialize()
  self:OnHidden()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BagItemInfo:OnHidden()
  for _, v in pairs(self.BindClickJump) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindClickJump = {}
  if self.bindAttrData then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindAttrData)
    self.bindAttrData = nil
  end
  if self.bindInitJump then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitJump)
    self.bindInitJump = nil
  end
  if self.bindReleaseJump then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindReleaseJump)
    self.bindReleaseJump = nil
  end
  for _, v in pairs(self.bindHovered) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindHovered = {}
  for _, v in pairs(self.bindPressed) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindPressed = {}
  for _, v in pairs(self.bindUnHovered) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindUnHovered = {}
  for _, v in pairs(self.bindReleased) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.bindReleased = {}
  self.BagListItemIndex = nil
  self.HoverItemIndex = nil
  if nil ~= self.DecomposeUIModule and nil ~= self.Bind_DecomposeItemUpdate then
    self.DecomposeUIModule:UnRegisterOnSelectItemUpdate(self.Bind_DecomposeItemUpdate)
  end
  self:ClearPendingCoreCollectionIconSearch()
end

function c_UMG_BagItemInfo:ClearPendingCoreCollectionIconSearch()
  local BagDataSystem = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if BagDataSystem then
    if self.OnItemUsedHandle then
      BagDataSystem.OnBagItemUsedEvent:UnRegister(self.OnItemUsedHandle)
    end
    if self.OnItemUseFailedHandle then
      BagDataSystem.OnBagItemUseFailedEvent:UnRegister(self.OnItemUseFailedHandle)
    end
  end
  self.OnItemUsedHandle = nil
  self.OnItemUseFailedHandle = nil
  self.PendingItemID = nil
  self.PendingFoundInstanceID = nil
  self.PendingTrackedID = nil
end

function c_UMG_BagItemInfo:SetData(Data)
  self:SetWidgetLuaBindingLocalizedText("Button_Use_Text_Info_Text", 1010700011)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("ItemEffect", _SP.MultiLanguageManager:GetLanguageTransData(1010700027))
  self:SetWidgetLuaBindingLocalizedText("UMGItemGet", 1010700071)
  self.Data = Data
  self:PlayAnimation("Common_In")
  if not self.Data then
    _SP.Logger.LogWarn("c_UMG_BagItemInfo:SetData: Data is nil")
    return
  end
  local itemName = Data.Name
  local itemNum = self.bIsDecompose and Data.item_count or Data.item_num or 1
  local itemRare = Data.Rare
  local itemDesc = Data.Desc
  local itemTypeDesc = ""
  if "" ~= Data.TypeDesc then
    itemTypeDesc = _SP.MultiLanguageManager:GetLanguageTransData(Data.TypeDesc)
  else
    itemTypeDesc = ""
  end
  local itemIconName = Data.HudIcon
  local itemBgName = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, tonumber(itemRare))
  if itemIconName then
    self.IconLoader:LoadIcon(itemIconName, self, self.OnLoadItemIcon, self.WidgetBP.Image_ItemIcon)
  else
    _SP.Logger.LogWarn("c_UMG_BagItemInfo:SetData: itemIconName  is nil")
  end
  if itemBgName then
    self.IconLoader:LoadIcon(itemBgName, self, self.OnLoadItemIcon, self.WidgetBP.Image_Quality)
  else
    _SP.Logger.LogWarn("c_UMG_BagItemInfo:SetData: itemBgName  is nil")
  end
  self:SetWidgetLuaBindingLocalizedText("ItemName", itemName)
  self:SetWidgetLuaBindingValue("ItemNum", "x" .. "<BagInfo_ItemNum>" .. itemNum .. "</>")
  self:SetWidgetLuaBindingValue("ItemType", itemTypeDesc)
  if itemDesc then
    local desc_params = Data.DescParams
    if type(desc_params) == "string" and "" ~= desc_params then
      desc_params = _SP.SPUtil.split(desc_params, "#", true)
    end
    if type(desc_params) == "table" and #desc_params > 0 then
      self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("ItemDesc", itemDesc, nil, table.unpack(desc_params))
    else
      self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("ItemDesc", itemDesc)
    end
  else
    _SP.Logger.Log("c_UMG_BagItemInfo:SetData:  ItemtableData.Desc is nil")
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("ItemDesc", "")
  end
  local itemInfo = Data.BackgroundDesc
  if itemInfo then
    self:SetWidgetLuaBindingLocalizedText("ItemInfo", itemInfo)
    self:SetWidgetLuaBindingValue("ItemInfoVis", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("ItemInfoVis", UE.ESlateVisibility.Collapsed)
  end
  if not self.BagShowSystem then
    _SP.Logger.LogWarn("c_UMG_BagList : BagShowSystem is nil")
    return
  end
  local isSatiety = self.BagShowSystem:GetIsSatietyByID(Data.item_id)
  if isSatiety then
    self:SetWidgetLuaBindingValue("HungerVis", UE.ESlateVisibility.SelfHitTestInvisible)
    local satietyValue = self.BagShowSystem:GetSatietyValueByID(Data.item_id)
    self:SetWidgetLuaBindingValue("ItemInfoHungerIncrease", "+" .. satietyValue)
  else
    self:SetWidgetLuaBindingValue("HungerVis", UE.ESlateVisibility.Collapsed)
  end
  if Data.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyAttr or self:_IsStaminaRestoreItem(Data.item_id) then
    self.WidgetBinding.Button_Use_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Button_Use_Visibility = UE.ESlateVisibility.Collapsed
  end
  if Data.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.BookCollection then
    local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
    if ItemTableReader then
      local itemData = ItemTableReader:GetItemTableDataByID(Data.item_id)
      local UseEffectType = ItemTableReader:GetItemUseEffectTypeByID(Data.item_id)
      local OpenCollectionParam = itemData.Param[1]
      if UseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.OpenBookUI and OpenCollectionParam > 0 then
        self.WidgetBinding.Button_Use_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      end
    end
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if ItemTableReader then
    local UseEffectType = ItemTableReader:GetItemUseEffectTypeByID(Data.item_id)
    if UseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.ShowCoreCollectionIcon then
      self.WidgetBinding.Button_Use_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
  end
  local isShowAttr = self.BagShowSystem:GetIsShowByID(Data.item_id)
  if isShowAttr then
    self:SetWidgetLuaBindingValue("ShowItemDesIndex", 1)
    self.attrDescTextList = {}
    local OutsideBuffModule = self:GetOtherSubModule("OutsideBuff")
    local BuffList = Data.AttrData and Data.AttrData.BuffList
    if OutsideBuffModule and BuffList then
      for index, buff_id in ipairs(BuffList) do
        self.attrDescTextList[index] = OutsideBuffModule:GetBuffDescText(buff_id) or ""
      end
    end
    self.iconPath = {}
    local iconList = self:GetOtherSubModule("ItemTableReader"):GetShowEffectIconByID(Data.item_id)
    if iconList then
      _SP.CopyTable(iconList, self.iconPath)
    end
    local len = #self.attrDescTextList
    local listLen = self.WidgetBP.UniFallView_AttrList:GetEntryListNum()
    if len <= 0 then
      return
    end
    if len == listLen then
      self.WidgetBP.UniFallView_AttrList:ResetAllItems()
    else
      self.WidgetBP.UniFallView_AttrList:BP_ResetItems(len)
    end
  else
    self:SetWidgetLuaBindingValue("ShowItemDesIndex", 0)
  end
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("ItemUseButtonVis", UE.ESlateVisibility.SelfHitTestInvisible)
  self.SourceDatas = {}
  local access_path = self:GetOtherSubModule("AccessPath")
  local paths = access_path and access_path:BuildAccessPathDataList(Data.AccessPathIDs) or {}
  if #paths <= 0 then
    self:SetWidgetLuaBindingValue("SourceVis", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("SourceVis", UE.ESlateVisibility.SelfHitTestInvisible)
  self.SourceDatas = paths
  if not self.bIsDecompose then
    self:OnShowJumpList()
  end
end

function c_UMG_BagItemInfo:SetDecomposeData(Data)
  self.bIsDecompose = true
  self:SetData(Data)
  self.WidgetBinding.Button_Use_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.SourceVis = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HungerVis = UE.ESlateVisibility.Collapsed
end

function c_UMG_BagItemInfo:OnShowJumpList()
  local len = #self.SourceDatas
  local listLen = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryListNum()
  if len <= 0 then
    return
  end
  if len > listLen then
    self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:AddItems(len - listLen)
    local listTArray = _SP.TypeConversion.toLuaTArray(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryIndexArray())
    for i = 1, len do
      local widget = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryWidgetFromItem(listTArray[i])
      self:JumpEntryInitialized(0, listTArray[i], widget)
    end
  elseif len == listLen then
    local listTArray = _SP.TypeConversion.toLuaTArray(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryIndexArray())
    for i = 1, len do
      local widget = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryWidgetFromItem(listTArray[i])
      self:JumpEntryInitialized(0, listTArray[i], widget)
    end
  else
    local listTArray1 = _SP.TypeConversion.toLuaTArray(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryIndexArray())
    for i = len + 1, listLen do
      self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:RemoveItemByIndex(listTArray1[i])
    end
    local listTArray = _SP.TypeConversion.toLuaTArray(self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryIndexArray())
    for i = 1, len do
      local widget = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetEntryWidgetFromItem(listTArray[i])
      self:JumpEntryInitialized(0, listTArray[i], widget)
    end
  end
end

function c_UMG_BagItemInfo:AttrDescEntryInitialized(delegateID, index, widget)
  index = index + 1
  local DescText = self.attrDescTextList and self.attrDescTextList[index]
  local iconPath = self.iconPath[index]
  if not widget or not DescText then
    return
  end
  if widget.SPRichTextBlock then
    widget.SPRichTextBlock:SetText(DescText)
  end
  if widget.Buff_Icon and iconPath and "" ~= iconPath then
    self.IconLoader:LoadIcon(iconPath, self, self.OnLoadIcon, index)
  end
end

function c_UMG_BagItemInfo:JumpEntryInitialized(delegateID, index, widget)
  local dataIndex = self.WidgetBP.UMG_Common_GetMethod.UniFallView_MethodList:GetIndexInList(index) + 1
  index = index + 1
  local sourceData = self.SourceDatas[dataIndex]
  if not sourceData or not widget then
    return
  end
  if type(sourceData) == "number" then
    widget.Button_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    if widget.Image_2 then
      widget.Image_2:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local Desc = _SP.MultiLanguageManager:GetLanguageTransData(sourceData)
    widget.TextBlock_Normal:SetText(Desc)
    widget.TextBlock_Locked:SetText(Desc)
  else
    local Desc = sourceData.Title
    local isUnLocked = sourceData:CanJump()
    if Desc then
      widget.TextBlock_Normal:SetText(Desc)
      widget.TextBlock_Locked:SetText(Desc)
    end
    if isUnLocked then
      widget.WidgetSwitcher:SetActiveWidgetIndex(0)
    else
      widget.WidgetSwitcher:SetActiveWidgetIndex(1)
    end
    widget.Button_Select:SetVisibility(UE.ESlateVisibility.Visible)
    if widget.Image_2 then
      widget.Image_2:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  if self.BindClickJump[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickJump[index])
  end
  if widget.Image_Hover then
    widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if widget.Overlay_Focus then
    widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.BindClickJump[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Select.OnClicked, self, self.OnClickedJump, sourceData)
  if self.bindHovered[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindHovered[index])
  end
  self.bindHovered[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Select.OnHovered, self, self.OnHovered, widget, index)
  if self.bindUnHovered[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindUnHovered[index])
  end
  self.bindUnHovered[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Select.OnUnHovered, self, self.OnUnHovered, widget)
  if self.bindPressed[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindPressed[index])
  end
  self.bindPressed[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Select.OnPressed, self, self.OnPressed, widget)
  if self.bindReleased[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindReleased[index])
  end
  self.bindReleased[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_Select.OnReleased, self, self.OnReleased, widget)
end

function c_UMG_BagItemInfo:JumpEntryReleased(delegateID, index, widget)
  index = index + 1
  if self.BindClickJump[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindClickJump[index])
    self.BindClickJump[index] = nil
  end
  if self.bindHovered[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindHovered[index])
    self.bindHovered[index] = nil
  end
  if self.bindUnHovered[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindUnHovered[index])
    self.bindUnHovered[index] = nil
  end
  if self.bindPressed[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindPressed[index])
    self.bindPressed[index] = nil
  end
  if self.bindReleased[index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindReleased[index])
    self.bindReleased[index] = nil
  end
end

function c_UMG_BagItemInfo:OnClickedJump(DeleID, sourceData)
  if not sourceData then
    return
  end
  local isUnLocked = sourceData:CanJump()
  if not isUnLocked then
    local popup = self:GetOtherSubModule("Popup")
    if popup then
      popup:ShowToastWidgetByID(1010700122)
      return
    end
  end
  sourceData:ExecuteJump()
end

function c_UMG_BagItemInfo:OnHovered(DeleID, Widget, index)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if Widget then
      self.WidgetBP.ScrollBox_Content:ScrollWidgetIntoView(Widget, true, 1, 0)
    end
    self.HoverItemIndex = index
  elseif Widget and Widget.Image_Hover then
    Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BagItemInfo:OnUnHovered(DeleID, Widget)
  if Widget and Widget.Image_Hover then
    Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BagItemInfo:OnPressed(DeleID, Widget)
  if Widget then
    Widget:SetRenderOpacity(0.6)
  end
end

function c_UMG_BagItemInfo:OnReleased(DeleID, Widget)
  if Widget then
    Widget:SetRenderOpacity(1)
  end
end

function c_UMG_BagItemInfo:OnLoadItemIcon(Object, widget)
  if widget and Object then
    widget:SetBrushFromTexture(Object)
  end
end

function c_UMG_BagItemInfo:OnLoadIcon(Object, index)
  local widget = self.WidgetBP.UniFallView_AttrList:GetEntryWidgetFromItem(index - 1)
  if widget and Object then
    widget.Buff_Icon:SetBrushFromTexture(Object)
  end
end

function c_UMG_BagItemInfo:BindEvent_Button_Use_ButtonClickedEvent()
  local itemUseData = {}
  if not self.Data then
    _SP.Logger.LogWarn("c_UMG_BagItemInfo:Button_UseItem_OnButtonClicked: Data is nil")
    return
  end
  if self.BagShowSystem then
    self.BagShowSystem:TrackDataReport_Bag_BagUpgradeClick({
      button_name = "2",
      item_id = self.Data.item_id,
      item_quality = self.Data.Rare or self.Data.item_quality or 0
    })
  end
  for k, v in pairs(self.Data) do
    if "item_num" == k then
      itemUseData[k] = 1
    else
      itemUseData[k] = v
    end
  end
  if self.Data and self.Data.CDData and self.Data.CDData.CDTime and self.Data.CDData.CDTime > 0 then
    if not _SP.GameTimeClockSystem:IsServerTimeValid() then
      _SP.Logger.LogError("c_UMG_StaminaCurrency_Mobile : OnShowCurStaminaTime : IsServerTimeValid is nil")
      return
    end
    local nowTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    local time = self.Data.CDData.CDTime - nowTime
    if time > 0 then
      local popup = self:GetOtherSubModule("Popup")
      if popup then
        popup:ShowToastWidgetByID(1010700127, _SP.LocalizeUtil.LocalizeMark(0), self.Data.Name, time)
        return
      end
    end
  end
  local ItemUseEffectType = 0
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if ItemTableReader then
    ItemUseEffectType = ItemTableReader:GetItemUseEffectTypeByID(self.Data.item_id)
  end
  if ItemUseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.ShowCoreCollectionIcon then
    self:UseCoreCollectionIconItem(itemUseData)
    return
  end
  local type = self.BagShowSystem:GetIsShowEffectByID(self.Data.item_id)
  if 0 == type then
    if self:_IsStaminaRestoreItem(itemUseData.item_id) then
      local StaminaType = self:_GetStaminaRestoreItemType(itemUseData.item_id)
      _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
        StaminaType = StaminaType,
        BagEntry = true,
        ItemId = itemUseData.item_id
      }, "StaminaExchangeUI")
      return
    end
    if itemUseData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.BookCollection then
      local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
      if ItemTableReader then
        local itemData = ItemTableReader:GetItemTableDataByID(itemUseData.item_id)
        local UseEffectType = ItemTableReader:GetItemUseEffectTypeByID(itemUseData.item_id)
        local OpenCollectionParam = itemData.Param[1]
        if UseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.OpenBookUI and OpenCollectionParam > 0 then
          local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
          local ItemType = 0
          if nil ~= PlayerDetailDataModule then
            local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
            ItemType = nil ~= ItemTableReader and ItemTableReader:GetItemTypeByID(itemUseData.item_id) or 0
          end
          if ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.BookCollection then
            return
          end
          local ViewData = {
            ItemID = itemUseData.item_id
          }
          _SP.SystemFunctionController:SwitchGroupByUserOperation("BookCollectionContentUI", ViewData)
          return
        end
      end
    end
    self.PlayerDetailDataModule:UseItemWithCharacterID(itemUseData)
  else
    self.BagShowSystem:OpenItemUsePopup(self.Data)
  end
end

function c_UMG_BagItemInfo:Btn_Lock_OnButtonClicked()
end

function c_UMG_BagItemInfo:Btn_Lock_OnButtonHovered()
end

function c_UMG_BagItemInfo:Btn_Lock_OnButtonUnhovered()
end

function c_UMG_BagItemInfo:SetBagListItemIndex(index)
  self.BagListItemIndex = index
end

function c_UMG_BagItemInfo:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    if not self.BagListItemIndex or self.BagListItemIndex < 0 then
      return false
    end
    local UMG_BagList = self.ViewModel:GetWidgetBlueprintObject("UMG_BagList")
    _SP.UIManager:SetNextNavigationTo(UMG_BagList.UniFallView_BagList, self.BagListItemIndex - 1)
    self.BagListItemIndex = nil
    return true
  end
  return false
end

function c_UMG_BagItemInfo:UseCoreCollectionIconItem(ItemUseData)
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("c_UMG_BagItemInfo:UseCoreCollectionIconItem UrbanMemory SubModule is nil")
    return
  end
  local TrackedID = UrbanMemoryModule:GetTrackedCollectionInstanceID()
  if 0 ~= TrackedID then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      local ItemName = ""
      if ItemUseData.item_id then
        local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
        local ItemUIInfo = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(tonumber(ItemUseData.item_id)) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, tonumber(ItemUseData.item_id))
        if ItemUIInfo and ItemUIInfo.Name then
          ItemName = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(ItemUIInfo.Name)) or ""
        end
      end
      local Content_Temp = _SP.MultiLanguageManager:GetLanguageTransData(1010700150) or ""
      local Content = string.gsub(Content_Temp, "{0}", ItemName)
      Popup:OnOpenDialog({
        title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014) or "",
        content = Content,
        confirmCallBack = function()
          self:ExecuteCoreCollectionIconSearch(ItemUseData)
        end,
        cancelCallBack = function()
        end,
        luaObject = self
      })
    end
  else
    self:ExecuteCoreCollectionIconSearch(ItemUseData)
  end
end

function c_UMG_BagItemInfo:GetCurrentSubRegionName()
  local WorldRegionModule = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  if not WorldRegionModule then
    return ""
  end
  local SubRegionManager = WorldRegionModule.SubSystems and WorldRegionModule.SubSystems.WorldSubRegionManager
  local WorldSubRegionSystemUE = SubRegionManager and SubRegionManager.WorldSubRegionSystemUE
  if not WorldSubRegionSystemUE then
    return ""
  end
  local SubRegionID = WorldSubRegionSystemUE:GetCurSubRegionID()
  if not SubRegionID or 0 == SubRegionID then
    return ""
  end
  local SubRegionConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, SubRegionID)
  if SubRegionConfig and SubRegionConfig.NameID then
    return _SP.MultiLanguageManager:GetLanguageTransData(SubRegionConfig.NameID) or ""
  end
  return ""
end

function c_UMG_BagItemInfo:ExecuteCoreCollectionIconSearch(ItemUseData)
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    _SP.Logger.LogWarn("c_UMG_BagItemInfo:ExecuteCoreCollectionIconSearch UrbanMemory SubModule is nil")
    return
  end
  if self.OnItemUsedHandle then
    if UrbanMemoryModule:IsCoreCollectionIconSearchPending(self.PendingItemID, self.PendingFoundInstanceID) then
      return
    end
    self:ClearPendingCoreCollectionIconSearch()
  end
  local CollectionObjectModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if not CollectionObjectModule then
    _SP.Logger.LogWarn("c_UMG_BagItemInfo:ExecuteCoreCollectionIconSearch CollectionObject SubModule is nil")
    return
  end
  local CoreCollectionItemID = -1
  local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  if ItemTable and ItemTable[ItemUseData.item_id] and ItemTable[ItemUseData.item_id].Param then
    CoreCollectionItemID = ItemTable[ItemUseData.item_id].Param[1]
  end
  local FoundLocation, FoundInstanceLocation, FoundInstanceID = CollectionObjectModule:GetNearestCoreCollectionLocation(CoreCollectionItemID)
  if not FoundLocation then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      local ItemName = ""
      if ItemUseData.item_id then
        local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
        local ItemUIInfo = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(tonumber(ItemUseData.item_id)) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, tonumber(ItemUseData.item_id))
        if ItemUIInfo and ItemUIInfo.Name then
          ItemName = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(ItemUIInfo.Name)) or ""
        end
      end
      local RawText = _SP.MultiLanguageManager:GetLanguageTransData(1010700151) or ""
      local FormattedText = string.gsub(RawText, "{0}", ItemName)
      Popup:OnOpenDialog({
        title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014) or "",
        content = FormattedText,
        confirmCallBack = function()
        end,
        luaObject = self
      })
    end
    return
  end
  local TrackedID = UrbanMemoryModule:GetTrackedCollectionInstanceID()
  local BagDataSystem = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not BagDataSystem then
    _SP.Logger.LogWarn("c_UMG_BagItemInfo:ExecuteCoreCollectionIconSearch BagData is nil")
    return
  end
  if not UrbanMemoryModule:BeginCoreCollectionIconSearch(ItemUseData.item_id, FoundInstanceID) then
    return
  end
  self.PendingItemID = ItemUseData.item_id
  self.PendingFoundInstanceID = FoundInstanceID
  self.PendingTrackedID = TrackedID
  self.OnItemUsedHandle = BagDataSystem.OnBagItemUsedEvent:Register(self, self.OnBagItemUsedCallback)
  self.OnItemUseFailedHandle = BagDataSystem.OnBagItemUseFailedEvent:Register(self, self.OnBagItemUseFailedCallback)
  local IsSent = self.PlayerDetailDataModule:UseItemWithCharacterID(ItemUseData)
  if not IsSent then
    UrbanMemoryModule:CancelCoreCollectionIconSearch(ItemUseData.item_id, FoundInstanceID)
    self:ClearPendingCoreCollectionIconSearch()
  end
end

function c_UMG_BagItemInfo:OnBagItemUsedCallback(Msg)
  if not Msg or Msg.item_id ~= self.PendingItemID then
    return
  end
  local FoundInstanceID = self.PendingFoundInstanceID
  local TrackedID = self.PendingTrackedID
  self:ClearPendingCoreCollectionIconSearch()
  if 0 ~= Msg.result or (Msg.success or 0) <= 0 then
    return
  end
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    return
  end
  if not UrbanMemoryModule:ResolveCoreCollectionIconSearchResponse(Msg, FoundInstanceID) then
    return
  end
  _SP.Logger.LogFormat("[UrbanMemory] c_UMG_BagItemInfo:OnBagItemUsedCallback - Discovery confirmed, ItemID=%s, InstanceID=%s, NeedTrack=%s", tostring(Msg.item_id), tostring(FoundInstanceID), tostring(FoundInstanceID ~= TrackedID))
  if FoundInstanceID ~= TrackedID then
    UrbanMemoryModule:Send_CS_URBAN_MEMORY_SET_TRACK_REQ(FoundInstanceID)
  else
    _SP.SystemFunctionController:SwitchMutexGroup("BigMapPanel", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "BigMapPanel", {}, false)
  end
end

function c_UMG_BagItemInfo:OnBagItemUseFailedCallback(Ret)
  if Ret and Ret.item_id == self.PendingItemID then
    self:ClearPendingCoreCollectionIconSearch()
  end
end

function c_UMG_BagItemInfo:_IsStaminaRestoreItem(item_id)
  if self.StaminaExchangeModule == nil then
    return false
  end
  return nil ~= self.StaminaExchangeModule:GetStaminaTypeByItemID(item_id, true)
end

function c_UMG_BagItemInfo:_GetStaminaRestoreItemType(item_id)
  return self.StaminaExchangeModule:GetStaminaTypeByItemID(item_id, true)
end

return c_UMG_BagItemInfo
