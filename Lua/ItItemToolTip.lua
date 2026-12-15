local ItItemToolTip = {}

function ItItemToolTip:OnConstruct(ParentSubModule, Widget, Tag, OpenType, bHideGetWay)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self.ParentSubModule:GetOtherSubModule("OutsideAttribute")
  self.itemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  self.IconLoader = _SP.UIManager:CreateIconLoader("ItItemToolTip" .. Tag)
  self.ItemData = {}
  self.PopupModule = self.ParentSubModule:GetOtherSubModule("Popup")
  self.OpenType = OpenType
  self.bHideGetWay = bHideGetWay
end

function ItItemToolTip:ShowItemToolTip(ItemData)
  if not ItemData then
    _SP.Logger.LogError("ItItemToolTip:ShowItemToolTip ItemData is nil")
    return
  end
  self.ItemData = ItemData
  if ItemData.UID then
    self.EquipUID = ItemData.UID
    self.ItemID = ItemData.ItemTID
    if self.bindLockClicked then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindLockClicked)
      self.bindLockClicked = nil
    end
    self.bindLockClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Widget.ItemState.ButtonClickedEvent, self, self.OnClickedLockButton)
    self:OnShowEquipInfo()
  elseif ItemData.UniqueID then
    self.UniqueID = ItemData.UniqueID
    self.ItemID = ItemData.ItemID
    if self.bindLockClicked then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindLockClicked)
      self.bindLockClicked = nil
    end
    self.bindLockClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Widget.ItemState.ButtonClickedEvent, self, self.OnClickedLockButton)
    self:OnShowMotiveToolTip()
  else
    self.ItemID = ItemData.ItemID
    self:OnShowItemToolTip()
  end
  self:ShowGetWayInfo()
  if self.Widget.MainPanel and self.Widget.MainPanel.SPScrollBox_Content then
    self.Widget.MainPanel.SPScrollBox_Content:ScrollToStart()
  end
end

function ItItemToolTip:ShowGetWayInfo()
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
    if self.Widget.GetMethod and self.Widget.GetMethod.UniFallView_MethodList then
      self.Widget.GetMethod.UniFallView_MethodList:ClearItems()
    end
    self.Widget.ItemDesc.Img_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.GetMethod:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local access_path_ids = self.ItemData.AccessPathIDs
  if self.OpenType == "Bag" then
    local ItemData = self.itemTableReader and self.itemTableReader:GetItemInfoById(self.ItemID)
    if ItemData then
      access_path_ids = ItemData.AccessPathIDs
    end
  end
  self.BindClickJump = {}
  self.SourceDatas = {}
  local access_path = self.ParentSubModule:GetOtherSubModule("AccessPath")
  if access_path and access_path_ids then
    access_path:BuildAccessPathDataList(access_path_ids, self.SourceDatas)
  end
  if not self.bindInitJump then
    self.bindInitJump = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.GetMethod.UniFallView_MethodList.BP_OnEntryInitialized, self, self.JumpEntryInitialized)
  end
  if #self.SourceDatas > 0 then
    local Title = _SP.MultiLanguageManager:GetLanguageTransData(1920100257)
    self.Widget.GetMethod.Text_GetMethod:SetText(Title)
    self.Widget.ItemDesc.Img_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.GetMethod:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.GetMethod.UniFallView_MethodList:BP_ResetItems(#self.SourceDatas)
  else
    self.Widget.ItemDesc.Img_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.GetMethod:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function ItItemToolTip:JumpEntryInitialized(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local sourceData = self.SourceDatas[LuaIndex]
  if not sourceData or not Widget then
    return
  end
  if type(sourceData) == "number" then
    local Desc = _SP.MultiLanguageManager:GetLanguageTransData(sourceData)
    Widget.Text_GetMethod_1:SetText(Desc)
    Widget.Text_GetMethod_2:SetText(Desc)
    Widget.Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Btn_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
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
  end
  if self.BindClickJump[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickJump[LuaIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindClickJump[LuaIndex].OnHovered)
  end
  self.BindClickJump[LuaIndex] = {}
  self.BindClickJump[LuaIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnClickedJump, LuaIndex)
  self.BindClickJump[LuaIndex].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnHovered, self, self.OnEntryHover, LuaIndex)
end

function ItItemToolTip:OnClickedJump(DelegateID, LuaIndex)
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

function ItItemToolTip:OnEntryHover(DelegateID, LuaIndex)
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    return
  end
  if self.Widget.MainPanel and self.Widget.MainPanel.SPScrollBox_Content then
    self.Widget.MainPanel.SPScrollBox_Content:SPScrollWidgetIntoView(self.Widget.GetMethod.UniFallView_MethodList, true, UE.EDescendantScrollDestination.Center, 0)
  end
end

function ItItemToolTip:OnShowMotiveToolTip()
  self.ItemLocked = false
  self:ShowMotiveItemInfo()
  self:OnShowMotiveInfo()
  self:ShowOwnerInfo()
  self.MainAttr = {}
  local MainAttrEnum = self.ItemData.MainAttribute
  self.SubAttr = {}
  local MotiveAttr = self.PlayerDetailDataModule:GetMotiveLevelUpAttribute(self.ItemData.UniqueID)
  if not MotiveAttr then
    _SP.Logger.LogWarn("ItItemToolTip:OnShowMotiveToolTip MotiveAttr is nil! MotiveID:" .. self.ItemData.ItemID)
    self:ShowMainAttrInfo()
    self:ShowSubAttrInfo()
    return
  end
  for _, Attr in ipairs(MotiveAttr) do
    if MainAttrEnum == Attr.ID then
      table.insert(self.MainAttr, Attr)
    else
      table.insert(self.SubAttr, Attr)
    end
  end
  self:ShowMainAttrInfo()
  self:ShowSubAttrInfo()
  self:ShowStarInfo()
  if self.BindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.BindMotiveLocked)
    self.BindMotiveLocked = nil
  end
  self.BindMotiveLocked = self.PlayerDetailDataModule:RegisterMotiveLockDelegate(self, self.OnShowLocked)
end

function ItItemToolTip:OnShowMotiveInfo()
  self.ItemLocked = 1 == self.ItemData.LockState
  self.Widget.ItemState:WBPSetActive(self.ItemLocked)
  local motiveRefine = self.ItemData.Refine or 0
  self.Widget.Text_MotiveStar:SetText(motiveRefine)
  local motiveRefineText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700079), motiveRefine)
  self.Widget.Text_MotiveEffect:SetText(motiveRefineText)
  local motiveLevel = self.ItemData.Level or 0
  self.Widget.Text_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. motiveLevel)
  local motiveLock = 1 == self.ItemData.LockState
  self.Widget.ItemState:WBPSetActive(motiveLock)
  local motiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, self.ItemData.Identity)
  local characterBaseInfo = self.ParentSubModule:GetCurrentCharacterData()
  local motiveIdentityTextID = 1010900037
  if self.OpenType ~= "Bag" then
    motiveIdentityTextID = self.ItemData.Identity == characterBaseInfo.Identity_Type and 1010900037 or 1010900038
  end
  local motiveIdentityText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityTextID), _SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.Name))
  self.Widget.MotiveId.Text_Target:SetText(motiveIdentityText)
  local motiveID = self.ItemData.UniqueID
  local motiveEffecetName = self.PlayerDetailDataModule:GetMotiveEffectName(motiveID)
  motiveEffecetName = -1 ~= motiveEffecetName and _SP.MultiLanguageManager:GetLanguageTransData(motiveEffecetName) or ""
  self.Widget.MotiveEffect.Text_EffectName:SetText(motiveEffecetName)
  local motiveEffecetDesc, DescNums = self.PlayerDetailDataModule:GetMotiveEffectDesc(motiveID)
  if -1 ~= motiveEffecetDesc then
    motiveEffecetDesc = self:GetTextUseID(motiveEffecetDesc, table.unpack(DescNums))
  else
    motiveEffecetDesc = ""
  end
  self.Widget.MotiveEffect.Text_EffectDesc:SetText(motiveEffecetDesc)
  local BackgroundDesc = self.PlayerDetailDataModule:GetMotiveDesc(motiveID)
  BackgroundDesc = -1 ~= BackgroundDesc and _SP.MultiLanguageManager:GetLanguageTransData(BackgroundDesc) or ""
  self.Widget.ItemDesc.Text_PropDescription:SetText(BackgroundDesc)
end

function ItItemToolTip:OnShowItemToolTip()
  self:ShowItemInfo()
  if self.ItemData.BackgroundDesc then
    self.Widget.ItemInfo.Text_Description:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.ItemInfo.Text_Description:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ItemData.BackgroundDesc))
  else
    self.Widget.ItemInfo.Text_Description:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local ItemNum = 0
  if self.ItemData.item_num then
    ItemNum = self.ItemData.item_num
  elseif self.ItemData.ItemCount then
    ItemNum = self.ItemData.ItemCount
  end
  self.Widget.Text_Num:SetText("x" .. "<BagInfo_ItemNum>" .. ItemNum .. "</>")
  if self.ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyAttr or self.ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyBuff or self.ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Satiety then
    if self.Widget.FoodEffect then
      if not self.BindFoodAttrDataID then
        self.BindFoodAttrDataID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.FoodEffect.UniFallView.BP_OnEntryInitialized, self, self.AttrDescEntryInitialized)
      end
      self.attrDescTextList = {}
      local OutsideBuffModule = self.ParentSubModule:GetOtherSubModule("OutsideBuff")
      local BuffList = self.ItemData.AttrData and self.ItemData.AttrData.BuffList
      if OutsideBuffModule and BuffList then
        for index, buff_id in ipairs(BuffList) do
          self.attrDescTextList[index] = OutsideBuffModule:GetBuffDescText(buff_id) or ""
        end
      end
      self.IconPathList = self.itemTableReader:GetShowEffectIconByID(self.ItemData.item_id) or {}
      local Len = #self.attrDescTextList
      self.Widget.FoodEffect:SetVisibility(Len > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      self.Widget.FoodEffect.UniFallView:BP_ResetItems(Len)
    end
    if self.Widget.ItemCollection then
      self.Widget.ItemCollection:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function ItItemToolTip:AttrDescEntryInitialized(DelegateID, Index, Widget)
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

function ItItemToolTip:OnLoadIcon(Image, Index)
  local Widget = self.Widget.FoodEffect.UniFallView:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Buff_Icon:SetBrushFromTexture(Image)
  end
end

function ItItemToolTip:OnShowEquipInfo()
  self.CEDataSystem = self.ParentSubModule:GetSubModuleSystem("CEData")
  self.EquipConfig = {}
  self.SlotConfig = {}
  self.SubAttr = {}
  self.MainAttr = {}
  self.ItemLocked = false
  self.IsMainEquip = false
  if self.bindEquipLocked then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.bindEquipLocked)
    self.bindEquipLocked = nil
  end
  self.bindEquipLocked = self.PlayerDetailDataModule:RegisterEquipmentLockDelegate(self, self.OnShowLocked)
  self:ShowEquipInfo()
end

function ItItemToolTip:ShowEquipInfo()
  self.IsMainEquip = self.ItemData.IsMainEquipment
  if self.IsMainEquip then
    self.EquipMaxRefineLv = self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax()
  else
    self.EquipMaxRefineLv = self.PlayerDetailDataModule:GetSubEquipmentRefineLevelMax()
  end
  self.ItemLocked = self.ItemData.LockState
  self.Widget.ItemState:WBPSetActive(self.ItemLocked)
  self.Widget.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(self.ItemData.Level))
  self:ShowItemInfo()
  self:ShowEquipSlotInfo()
  self:ShowOwnerInfo()
  self.MainAttr = self.ItemData.MainAttributes
  self.SubAttr = self.ItemData.SubAttributes
  self:ShowMainAttrInfo()
  self:ShowSubAttrInfo()
  if self.IsMainEquip then
    self:OnShowEquipEnchant()
  else
    self:OnShowEquipEffect()
  end
end

function ItItemToolTip:ShowStarInfo()
end

function ItItemToolTip:StarEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    return
  end
  Widget:StopAllAnimations()
  local MotiveBreak = self.ItemData.Break or 0
  if Index <= MotiveBreak then
    Widget.WidgetSwitcher_Star:SetActiveWidgetIndex(1)
  else
    Widget.WidgetSwitcher_Star:SetActiveWidgetIndex(0)
  end
end

function ItItemToolTip:ShowMotiveItemInfo()
  local motive_unique_id = self.ItemData.UniqueID
  local rare = self.PlayerDetailDataModule:GetMotiveRare(motive_unique_id)
  local bg_path = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, rare)
  self.IconLoader:LoadIcon(bg_path, self, self.OnLoadItemBG)
  local name_id = self.PlayerDetailDataModule:GetMotiveName(motive_unique_id)
  self.Widget.MainPanel.Text_ItemName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(name_id))
  local icon_path = self.PlayerDetailDataModule:GetMotiveIconPath(motive_unique_id)
  if "" ~= icon_path then
    self.IconLoader:LoadIcon(icon_path, self, self.OnLoadItemIcon)
  end
  self:SetItemTypeDesc(self.PlayerDetailDataModule:GetMotiveTypeDesc(motive_unique_id))
end

function ItItemToolTip:ShowItemInfo()
  local ItemID = self.ItemData.ItemTID or self.ItemData.ItemID
  local ItemConfig = self.itemTableReader ~= nil and self.itemTableReader:GetItemUIConfig(ItemID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemID)
  if not ItemConfig or not ItemConfig.Name then
    _SP.Logger.LogCfgError("C_ItemUITable", ItemID, nil, "ItItemToolTip:ShowEquipInfo ItemConfig is nil, ItemTID: %d", ItemID)
    return
  end
  local Rare = ItemConfig.Rare
  local BGPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, Rare)
  self.IconLoader:LoadIcon(BGPath, self, self.OnLoadItemBG)
  self.Widget.MainPanel.Text_ItemName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(ItemConfig.Name))
  if ItemConfig.Desc and not self.UniqueID then
    local Desc = self.EquipUID and ItemConfig.BackgroundDesc or ItemConfig.Desc
    local DescText
    if self.EquipUID or not self.itemTableReader then
      DescText = _SP.MultiLanguageManager:GetLanguageTransData(Desc)
    else
      DescText = self.itemTableReader:FormatItemDescription(Desc, ItemConfig.DescParams)
    end
    self.Widget.ItemDesc.Text_PropDescription:SetText(DescText)
  end
  if ItemConfig.Icon then
    self.IconLoader:LoadIcon(ItemConfig.Icon, self, self.OnLoadItemIcon)
  end
  self:SetItemTypeDesc(self.ItemData.TypeDesc)
end

function ItItemToolTip:SetItemTypeDesc(TextID)
  local ItemTypeDesc = TextID and _SP.MultiLanguageManager:GetLanguageTransData(TextID) or ""
  if self.Widget.Text_ItemType then
    self.Widget.Text_ItemType:SetText(ItemTypeDesc)
  end
end

function ItItemToolTip:OnShowLocked(UID, IsLocked)
  self.ItemLocked = IsLocked
  self.Widget.ItemState:WBPSetActive(self.ItemLocked)
end

function ItItemToolTip:OnLoadItemBG(Image)
  if Image and self.Widget then
    self.Widget.MainPanel.Image_Quality:SetBrushFromTexture(Image)
  end
end

function ItItemToolTip:OnLoadItemIcon(Image)
  if Image and self.Widget then
    self.Widget.MainPanel.Image_ItemIcon:SetBrushFromTexture(Image)
  end
end

function ItItemToolTip:ShowEquipSlotInfo()
  local SlotConfig = {}
  if not self.SlotConfig[self.ItemData.UID] then
    self.SlotConfig[self.ItemData.UID] = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSlotTable, self.ItemData.Slot)
  end
  SlotConfig = self.SlotConfig[self.ItemData.UID]
  if not SlotConfig or not SlotConfig.Name then
    _SP.Logger.LogCfgError("C_EquipmentSlotTable", self.ItemData.Slot, "Name", "ItItemToolTip:ShowEquipInfo SlotConfig is nil, Slot: %d", self.ItemData.UID)
    return
  end
  self.Widget.Text_Part:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SlotConfig.Name))
end

function ItItemToolTip:ShowOwnerInfo()
  local OwnerInstID = self.UniqueID and self.ItemData.OwnerInstID or self.ItemData.OwnerUID
  if OwnerInstID and 0 ~= OwnerInstID then
    self.Widget.Overlay_EquipState:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local OwnerIconName = self.PlayerDetailDataModule:GetCharacterHeadIcon(OwnerInstID)
    local headIconPath = OwnerIconName
    self.IconLoader:LoadIcon(headIconPath, self, self.OnLoadHeadIcon)
    self.Widget.Text_EquipState:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000187))
  else
    self.Widget.Overlay_EquipState:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function ItItemToolTip:OnLoadHeadIcon(Image)
  if Image and self.Widget then
    local headMaterial = self.Widget.Icon_CharacterHead:GetDynamicMaterial()
    headMaterial:SetTextureParameterValue("BaseTexture", Image)
  end
end

function ItItemToolTip:ShowMainAttrInfo()
  local equipDataLen = self.MainAttr and _SP.SPUtil.CountTableNum(self.MainAttr) or 0
  if 0 == equipDataLen then
    self.Widget.AttrUniFallView.UniFallView_AttrText_P:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self.Widget.AttrUniFallView.UniFallView_AttrText_P:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local entryLen = self.Widget.AttrUniFallView.UniFallView_AttrText_P:GetEntryListNum()
  if entryLen > 0 then
    if equipDataLen == entryLen then
      self.Widget.AttrUniFallView.UniFallView_AttrText_P:ResetAllItems()
    else
      self.Widget.AttrUniFallView.UniFallView_AttrText_P:BP_ResetItems(equipDataLen)
    end
  else
    if self.bindMainAttr then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindMainAttr)
      self.bindMainAttr = nil
    end
    self.bindMainAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.AttrUniFallView.UniFallView_AttrText_P.BP_OnEntryInitialized, self, self.OnMainAttrEntryInitialized)
    self.Widget.AttrUniFallView.UniFallView_AttrText_P:BP_SetListItems(equipDataLen)
  end
end

function ItItemToolTip:OnMainAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local MainAttr = self.MainAttr[Index]
  if not MainAttr then
    _SP.Logger.LogWarn("ItItemToolTip:OnMainAttrEntryInitialized MainAttr is nil, Index: %d", Index)
    return
  end
  local MainAttrConfig = {}
  if self.ItemData.UID then
    MainAttrConfig = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, MainAttr)
    if not MainAttrConfig or not MainAttrConfig.ShowName then
      _SP.Logger.LogWarn("ItItemToolTip:OnMainAttrEntryInitialized MainAttrConfig is nil, AttributeType: " .. MainAttr.Type)
      return
    end
  elseif self.ItemData.UniqueID then
    MainAttrConfig = MainAttr
  end
  Widget.Text_Attribute:SetText(MainAttrConfig.ShowName)
  local Value = MainAttrConfig.Value or MainAttrConfig.ValueBefore
  Widget.Text_AttributeValue:SetText(Value)
  local attributeIconPath = self.OutsideAttributeModule:GetAttributeIconPath(MainAttrConfig.ID)
  self.IconLoader:LoadIcon(attributeIconPath, self, self.OnLoadMainAttrIcon, Index)
end

function ItItemToolTip:OnLoadMainAttrIcon(Image, Index)
  local Widget = self.Widget.AttrUniFallView.UniFallView_AttrText_P:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Icon_Attribute:SetBrushFromTexture(Image)
  end
end

function ItItemToolTip:ShowSubAttrInfo()
  local equipDataLen = self.SubAttr and _SP.SPUtil.CountTableNum(self.SubAttr) or 0
  if 0 == equipDataLen then
    _SP.Logger.LogWarn("ItItemToolTip:ShowEquipSubAttrInfo SubAttr is nil, EquipUID: %d", self.EquipUID)
    return
  end
  local entryLen = self.Widget.AttrUniFallView.UniFallView_AttrText_S:GetEntryListNum()
  if entryLen > 0 then
    if equipDataLen == entryLen then
      self.Widget.AttrUniFallView.UniFallView_AttrText_S:ResetAllItems()
    else
      self.Widget.AttrUniFallView.UniFallView_AttrText_S:BP_ResetItems(equipDataLen)
    end
  else
    if self.bindSubAttr then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSubAttr)
      self.bindSubAttr = nil
    end
    self.bindSubAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.AttrUniFallView.UniFallView_AttrText_S.BP_OnEntryInitialized, self, self.OnSubAttrEntryInitialized)
    self.Widget.AttrUniFallView.UniFallView_AttrText_S:BP_SetListItems(equipDataLen)
  end
end

function ItItemToolTip:OnSubAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local SubAttr = self.SubAttr[Index]
  if not SubAttr then
    _SP.Logger.LogWarn("ItItemToolTip:OnSubAttrEntryInitialized SubAttr is nil, Index: %d", Index)
    return
  end
  local SubAttrConfig = {}
  if self.ItemData.UID then
    SubAttrConfig = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, SubAttr)
    if not SubAttrConfig or not SubAttrConfig.ShowName then
      _SP.Logger.LogWarn("ItItemToolTip:OnSubAttrEntryInitialized SubAttrConfig is nil, AttributeType: " .. SubAttr.Type)
      return
    end
  elseif self.ItemData.UniqueID then
    SubAttrConfig = SubAttr
  end
  if Widget.Text_Attribute then
    Widget.Text_Attribute:SetText(SubAttrConfig.ShowName)
  end
  if Widget.Text_AttributeValue then
    local Value = SubAttrConfig.Value or SubAttrConfig.ValueBefore
    Widget.Text_AttributeValue:SetText(Value)
  end
  local attributeIconPath = self.OutsideAttributeModule:GetAttributeIconPath(SubAttrConfig.ID)
  self.IconLoader:LoadIcon(attributeIconPath, self, self.OnLoadSubAttrIcon, Index)
end

function ItItemToolTip:OnLoadSubAttrIcon(Image, Index)
  local Widget = self.Widget.AttrUniFallView.UniFallView_AttrText_S:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Icon_Attribute:SetBrushFromTexture(Image)
  end
end

function ItItemToolTip:OnShowEquipEnchant()
  local EquipTID = self.ItemData.ItemTID
  if not EquipTID then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnShowEquipEnchant EquipTID   is nil")
    return
  end
  local MainEquipAffixData = self.PlayerDetailDataModule:GetMainEquipmentClientConfig(EquipTID)
  if not MainEquipAffixData then
    _SP.Logger.LogError("It_CSM_CE_EquipMain:OnShowEquipEnchant MainEquipAffixData   is nil")
    return
  end
  self.Widget.EquipSkill.Text_EffectName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011900017))
  self.Widget.EquipSkill.Text_EffectDesc:SetText(self.PlayerDetailDataModule:GetMainEquipmentAffixDesc(EquipTID, true))
  local IsEquipEnchant = self.PlayerDetailDataModule:IsMainEquipmentEnchantFunctionUnlocked()
  if not IsEquipEnchant or not self.ItemData:HasAnyEnchant() then
    self.Widget.EquipEnchant:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self.Widget.EquipEnchant:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.Widget.EquipEnchant.Text_EffectName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1011910046))
  local EquipEnchant = self.Widget.EquipEnchant
  local WidgetNamePrefix = "Text_EffectDesc_"
  local EnchantIDs = self.ItemData.EnchantIDs or {}
  for i = 1, 4 do
    local EnchantID = EnchantIDs[i] or 0
    if EnchantID > 0 then
      EquipEnchant[WidgetNamePrefix .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local EnchantLevel = self.ItemData:GetEnchantLevel(i) or 0
      local Desc = self.PlayerDetailDataModule:GetMainEquipmentEnchantEffectDesc(EnchantID, EnchantLevel)
      EquipEnchant[WidgetNamePrefix .. i]:SetText(Desc)
    else
      EquipEnchant[WidgetNamePrefix .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function ItItemToolTip:OnShowEquipEffect()
  self.SuitIDList = {}
  local SuitID = self.PlayerDetailDataModule:GetSubEquipmentSuitID(self.ItemData.TID)
  if SuitID then
    table.insert(self.SuitIDList, SuitID)
  end
  if not self.bindSuit then
    self.bindSuit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.EquipEffect.UniFallView.BP_OnEntryInitialized, self, self.OnSuitListEntryInitialized)
  end
  local Num = #self.SuitIDList
  if Num > 0 then
    self.Widget.EquipEffect:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.Widget.EquipEffect:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.Widget.EquipEffect.UniFallView:BP_ResetItems(Num)
end

function ItItemToolTip:OnSuitListEntryInitialized(DelegateID, Index, Widget)
  local SuitID = self.SuitIDList[Index + 1]
  local SuitTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSuitTable, SuitID)
  if nil == SuitTable then
    _SP.Logger.LogCfgError("C_EquipmentSuitTable", SuitID, nil, "OnSuitListEntryInitialized: SuitTable not found")
    return
  end
  if SuitTable.Name then
    Widget.Text_EffectName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SuitTable.Name))
  else
    Widget.Text_EffectName:SetText("\230\156\170\233\133\141\231\189\174")
  end
  local Desc = self.PlayerDetailDataModule:GetSubEquipmentSuitEffectDesc(SuitID, 1, true)
  if Desc then
    Widget.Text_EffectDesc:SetText(Desc)
  else
    Widget.Text_EffectDesc:SetText("\230\156\170\233\133\141\231\189\174")
  end
end

function ItItemToolTip:OnClickedLockButton()
  if not self.ItemData then
    _SP.Logger.LogError("ItItemToolTip:OnClickedLockButton ItemData is nil")
    return
  end
  local nextLocked = not self.ItemLocked
  if self.ItemData.UID then
    if self.CEDataSystem then
      local CostList = self.CEDataSystem:GetMaterialCostList()
      if CostList and _SP.SPUtil.CountTableNum(CostList) > 0 then
        local hasEquip = false
        for _, v in ipairs(CostList) do
          if v and v.UID and v.UID == self.ItemData.UID then
            hasEquip = true
            break
          end
        end
        if hasEquip then
          self.PopupModule:ShowToastWidgetByID(1011900012)
          return
        end
      end
    end
    self.PlayerDetailDataModule:Request_EquipmentLock(self.ItemData.UID, nextLocked)
  elseif self.ItemData.UniqueID then
    self.PlayerDetailDataModule:Request_MotiveLock(self.ItemData.UniqueID, nextLocked and 1 or 0)
  end
  self:BagTrackData(nextLocked)
end

function ItItemToolTip:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.bindSubAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSubAttr)
    self.bindSubAttr = nil
  end
  if self.bindMainAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindMainAttr)
    self.bindMainAttr = nil
  end
  if self.bindSuit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSuit)
  end
  self.bindSuit = nil
  if self.bindInitJump then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitJump)
  end
  self.bindInitJump = nil
  if self.bindEquipLocked then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.bindEquipLocked)
  end
  self.bindEquipLocked = nil
  if self.BindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.BindMotiveLocked)
  end
  self.BindMotiveLocked = nil
  if self.bindLockClicked then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindLockClicked)
    self.bindLockClicked = nil
  end
  if self.BindFoodAttrDataID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindFoodAttrDataID)
    self.BindFoodAttrDataID = nil
  end
  if self.BindStarListID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindStarListID)
    self.BindStarListID = nil
  end
  if self.Widget.UniFallView_Star then
    self.Widget.UniFallView_Star:ClearItems()
  end
  if self.Widget.GetMethod and self.Widget.GetMethod.UniFallView_MethodList then
    self.Widget.GetMethod.UniFallView_MethodList:ClearItems()
  end
  if self.Widget.FoodEffect and self.Widget.FoodEffect.UniFallView then
    self.Widget.FoodEffect.UniFallView:ClearItems()
  end
  if self.Widget.EquipEffect and self.Widget.EquipEffect.UniFallView then
    self.Widget.EquipEffect.UniFallView:ClearItems()
  end
  if self.Widget.AttrUniFallView then
    self.Widget.AttrUniFallView.UniFallView_AttrText_S:ClearItems()
    self.Widget.AttrUniFallView.UniFallView_AttrText_P:ClearItems()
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
  self.EquipConfig = {}
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
  self.CEDataSystem = nil
  self.OutsideAttributeModule = nil
  self.SuitIDList = nil
  self.SourceDatas = nil
  self.IconPathList = nil
  self.attrDescTextList = nil
  self.ItemData = nil
  self.OpenType = nil
  self.UniqueID = nil
end

function ItItemToolTip:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  for index, value in ipairs({
    ...
  }) do
    Text = string.gsub(Text, "{" .. index - 1 .. "}", tostring(value or ""))
  end
  return Text
end

function ItItemToolTip:BagTrackData(nextLocked)
  if _SP.SystemFunctionController:IsSystemFunctionActive(_SP.SystemFunctionController.Config.SystemFunctionType.BagShow) then
    local BagModule = self.ParentSubModule:GetOtherSubModule("BagModule")
    local BagShowSystem = BagModule and BagModule:GetSubModuleSystem("BagShow")
    if BagShowSystem then
      BagShowSystem:TrackDataReport_Bag_ItemLockSuccess({
        item_id = self.ItemData.ItemID or self.ItemData.item_id or 0,
        item_id_uid = self.ItemData.UID or self.ItemData.UniqueID or 0,
        item_quality = self.ItemData.Rare or 0,
        after_status = nextLocked and "locked" or "unlocked"
      })
    end
  end
end

function ItItemToolTip:OnBag_ItemGainWayClick()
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

function ItItemToolTip:SetEquipStateVis(IsShow)
  if self.Widget.Overlay_EquipState then
    self.Widget.Overlay_EquipState:SetVisibility(IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function ItItemToolTip:SetLockStateVis(IsShow)
  if self.Widget.VerticalBox_1 then
    self.Widget.VerticalBox_1:SetVisibility(IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

return ItItemToolTip
