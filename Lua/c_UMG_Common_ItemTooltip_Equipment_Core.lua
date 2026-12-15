local c_UMG_Common_ItemTooltip_Equipment_Core = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_ItemTooltip_Equipment_Core:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MainPanel_Image_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Image_ItemIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AttrUniFallView_UniFallView_AttrText_P_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipSkill_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipSkill_Text_EffectDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GetMethod_Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Part_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_EquipState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EquipState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectDesc_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectDesc_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Text_EffectDesc_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectDesc_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Text_EffectDesc_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectDesc_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EquipEnchant_Text_EffectDesc_4_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EquipEnchant_Text_EffectDesc_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnUnInitialize()
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnShow()
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnHidden()
end

function c_UMG_Common_ItemTooltip_Equipment_Core:ItemTooltip_Equipment_Core_Init(ParentSubModule, Tag, OpenType, bHideGetWay)
  self.ParentSubModule = ParentSubModule
  self.AccessPathModule = ParentSubModule:GetOtherSubModule("AccessPath")
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self.ParentSubModule:GetOtherSubModule("OutsideAttribute")
  self.itemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_Common_ItemTooltip_Equipment_Core" .. Tag)
  self.ItemData = {}
  self.PopupModule = self.ParentSubModule:GetOtherSubModule("Popup")
  self.OpenType = OpenType
  self.bHideGetWay = bHideGetWay
end

function c_UMG_Common_ItemTooltip_Equipment_Core:ItemTooltip_Equipment_Core_UnInit()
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
  if self.bindInitJump then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindInitJump)
  end
  self.bindInitJump = nil
  if self.bindEquipLocked then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.bindEquipLocked)
  end
  self.bindEquipLocked = nil
  if self.bindLockClicked then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindLockClicked)
    self.bindLockClicked = nil
  end
  if self.WidgetBP.GetMethod and self.WidgetBP.GetMethod.UniFallView_MethodList then
    self.WidgetBP.GetMethod.UniFallView_MethodList:ClearItems()
  end
  if self.WidgetBP.AttrUniFallView then
    self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S:ClearItems()
    self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P:ClearItems()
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
  self.CEDataSystem = nil
  self.OutsideAttributeModule = nil
  self.SourceDatas = nil
  self.ItemData = nil
  self.OpenType = nil
end

function c_UMG_Common_ItemTooltip_Equipment_Core:ShowItemToolTip(ItemData)
  if not ItemData then
    _SP.Logger.LogError("UMG_Common_ItemTooltip_Equipment_Core:ShowItemToolTip ItemData is nil")
    return
  end
  self.ItemData = ItemData
  self.EquipUID = ItemData.UID
  self.ItemID = ItemData.ItemTID
  if self.bindLockClicked then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindLockClicked)
    self.bindLockClicked = nil
  end
  self.bindLockClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ItemState.ButtonClickedEvent, self, self.OnClickedLockButton)
  self:OnShowEquipInfo()
  self:ShowGetWayInfo()
  if self.WidgetBP.MainPanel and self.WidgetBP.MainPanel.SPScrollBox_Content then
    self.WidgetBP.MainPanel.SPScrollBox_Content:ScrollToStart()
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnClickedLockButton()
  if not self.ItemData then
    _SP.Logger.LogError("c_UMG_Common_ItemTooltip_Equipment_Core:OnClickedLockButton ItemData is nil")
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

function c_UMG_Common_ItemTooltip_Equipment_Core:OnShowEquipInfo()
  self.CEDataSystem = self.ParentSubModule:GetSubModuleSystem("CEData")
  self.SlotConfig = {}
  self.SubAttr = {}
  self.MainAttr = {}
  self.ItemLocked = false
  self.IsMainEquip = false
  self.EquipMaxRefineLv = self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax()
  if self.bindEquipLocked then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.bindEquipLocked)
    self.bindEquipLocked = nil
  end
  self.bindEquipLocked = self.PlayerDetailDataModule:RegisterEquipmentLockDelegate(self, self.OnShowLocked)
  self:ShowEquipInfo()
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnShowLocked(UID, IsLocked)
  self.ItemLocked = IsLocked
  self.WidgetBP.ItemState:WBPSetActive(self.ItemLocked)
end

function c_UMG_Common_ItemTooltip_Equipment_Core:ShowEquipInfo()
  self.IsMainEquip = self.ItemData.IsMainEquipment
  self.ItemLocked = self.ItemData.LockState
  self.WidgetBP.ItemState:WBPSetActive(self.ItemLocked)
  self.WidgetBinding.Text_Level_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(self.ItemData.Level)
  self:ShowItemInfo()
  self:ShowEquipSlotInfo()
  self:ShowOwnerInfo()
  self.MainAttr = self.ItemData.MainAttributes
  self.SubAttr = self.ItemData.SubAttributes
  self:ShowMainAttrInfo()
  self:ShowSubAttrInfo()
  self:OnShowEquipEnchant()
end

function c_UMG_Common_ItemTooltip_Equipment_Core:ShowItemInfo()
  local ItemID = self.ItemData.ItemTID or self.ItemData.ItemID
  local ItemTableReader = _SP.ModuleManager.CurrentModule ~= nil and _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader or nil
  local ItemConfig = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(ItemID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemID)
  if not ItemConfig or not ItemConfig.Name then
    _SP.Logger.LogCfgError("C_ItemUITable", ItemID, nil, "c_UMG_Common_ItemTooltip_Equipment_Core:ShowEquipInfo ItemConfig is nil, ItemTID: %d", ItemID)
    return
  end
  local Rare = ItemConfig.Rare
  local BGPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, Rare)
  self.IconLoader:LoadIcon(BGPath, self, self.OnLoadItemBG)
  self.WidgetBinding.MainPanel_Text_ItemName_Text = _SP.MultiLanguageManager:GetLanguageTransData(ItemConfig.Name)
  if ItemConfig.Desc then
    local Desc = ItemConfig.BackgroundDesc
    local DescText = _SP.MultiLanguageManager:GetLanguageTransData(Desc)
    self.WidgetBinding.ItemDesc_Text_PropDescription_Text = DescText
  end
  if ItemConfig.Icon then
    self.IconLoader:LoadIcon(ItemConfig.Icon, self, self.OnLoadItemIcon)
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnLoadItemBG(Image)
  if Image then
    self.WidgetBinding.MainPanel_Image_Quality_SetBrushFromTexture = Image
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnLoadItemIcon(Image)
  if Image then
    self.WidgetBinding.MainPanel_Image_ItemIcon_SetBrushFromTexture = Image
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:ShowGetWayInfo()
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

function c_UMG_Common_ItemTooltip_Equipment_Core:JumpEntryInitialized(DelegateID, Index, Widget)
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

function c_UMG_Common_ItemTooltip_Equipment_Core:OnClickedJump(DelegateID, LuaIndex)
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

function c_UMG_Common_ItemTooltip_Equipment_Core:OnEntryHover(DelegateID, LuaIndex)
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    return
  end
  if self.WidgetBP.MainPanel and self.WidgetBP.MainPanel.SPScrollBox_Content then
    self.WidgetBP.MainPanel.SPScrollBox_Content:SPScrollWidgetIntoView(self.WidgetBP.GetMethod.UniFallView_MethodList, true, UE.EDescendantScrollDestination.Center, 0)
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:ShowEquipSlotInfo()
  local SlotConfig = {}
  if not self.SlotConfig[self.ItemData.UID] then
    self.SlotConfig[self.ItemData.UID] = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSlotTable, self.ItemData.Slot)
  end
  SlotConfig = self.SlotConfig[self.ItemData.UID]
  if not SlotConfig or not SlotConfig.Name then
    _SP.Logger.LogCfgError("C_EquipmentSlotTable", self.ItemData.Slot, "Name", "c_UMG_Common_ItemTooltip_Equipment_Core:ShowEquipInfo SlotConfig is nil, Slot: %d", self.ItemData.UID)
    return
  end
  self.WidgetBinding.Text_Part_Text = _SP.MultiLanguageManager:GetLanguageTransData(SlotConfig.Name)
end

function c_UMG_Common_ItemTooltip_Equipment_Core:ShowOwnerInfo()
  local OwnerInstID = self.ItemData.OwnerUID
  if OwnerInstID and 0 ~= OwnerInstID then
    self.WidgetBinding.Overlay_EquipState_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local OwnerIconName = self.PlayerDetailDataModule:GetCharacterHeadIcon(OwnerInstID)
    local headIconPath = OwnerIconName
    self.IconLoader:LoadIcon(headIconPath, self, self.OnLoadHeadIcon)
    self.WidgetBinding.Text_EquipState_Text = _SP.MultiLanguageManager:GetLanguageTransData(1910000187)
  else
    self.WidgetBinding.Overlay_EquipState_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnLoadHeadIcon(Image)
  if Image then
    local headMaterial = self.WidgetBP.Icon_CharacterHead:GetDynamicMaterial()
    headMaterial:SetTextureParameterValue("BaseTexture", Image)
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:ShowMainAttrInfo()
  local equipDataLen = self.MainAttr and _SP.SPUtil.CountTableNum(self.MainAttr) or 0
  if 0 == equipDataLen then
    self.WidgetBinding.AttrUniFallView_UniFallView_AttrText_P_Visibility = UE.ESlateVisibility.Collapsed
    return
  end
  self.WidgetBinding.AttrUniFallView_UniFallView_AttrText_P_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local entryLen = self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P:GetEntryListNum()
  if entryLen > 0 then
    if equipDataLen == entryLen then
      self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P:ResetAllItems()
    else
      self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P:BP_ResetItems(equipDataLen)
    end
  else
    if self.bindMainAttr then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindMainAttr)
      self.bindMainAttr = nil
    end
    self.bindMainAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P.BP_OnEntryInitialized, self, self.OnMainAttrEntryInitialized)
    self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P:BP_SetListItems(equipDataLen)
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnMainAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local MainAttr = self.MainAttr[Index]
  if not MainAttr then
    _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Core:OnMainAttrEntryInitialized MainAttr is nil, Index: %d", Index)
    return
  end
  local MainAttrConfig = {}
  if self.ItemData.UID then
    MainAttrConfig = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, MainAttr)
    if not MainAttrConfig or not MainAttrConfig.ShowName then
      _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Core:OnMainAttrEntryInitialized MainAttrConfig is nil, AttributeType: " .. MainAttr.Type)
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

function c_UMG_Common_ItemTooltip_Equipment_Core:OnLoadMainAttrIcon(Image, Index)
  local Widget = self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Icon_Attribute:SetBrushFromTexture(Image)
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:ShowSubAttrInfo()
  local equipDataLen = self.SubAttr and _SP.SPUtil.CountTableNum(self.SubAttr) or 0
  if 0 == equipDataLen then
    _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Core:ShowEquipSubAttrInfo SubAttr is nil, EquipUID: %d", self.EquipUID)
    return
  end
  local entryLen = self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S:GetEntryListNum()
  if entryLen > 0 then
    if equipDataLen == entryLen then
      self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S:ResetAllItems()
    else
      self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S:BP_ResetItems(equipDataLen)
    end
  else
    if self.bindSubAttr then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSubAttr)
      self.bindSubAttr = nil
    end
    self.bindSubAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S.BP_OnEntryInitialized, self, self.OnSubAttrEntryInitialized)
    self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S:BP_SetListItems(equipDataLen)
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnSubAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local SubAttr = self.SubAttr[Index]
  if not SubAttr then
    _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Core:OnSubAttrEntryInitialized SubAttr is nil, Index: %d", Index)
    return
  end
  local SubAttrConfig = {}
  if self.ItemData.UID then
    SubAttrConfig = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, SubAttr)
    if not SubAttrConfig or not SubAttrConfig.ShowName then
      _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Equipment_Core:OnSubAttrEntryInitialized SubAttrConfig is nil, AttributeType: " .. SubAttr.Type)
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

function c_UMG_Common_ItemTooltip_Equipment_Core:OnLoadSubAttrIcon(Image, Index)
  local Widget = self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Icon_Attribute:SetBrushFromTexture(Image)
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnShowEquipEnchant()
  local EquipTID = self.ItemData.ItemTID
  if not EquipTID then
    _SP.Logger.LogError("c_UMG_Common_ItemTooltip_Equipment_Core:OnShowEquipEnchant EquipTID   is nil")
    return
  end
  local MainEquipAffixData = self.PlayerDetailDataModule:GetMainEquipmentClientConfig(EquipTID)
  if not MainEquipAffixData then
    _SP.Logger.LogError("c_UMG_Common_ItemTooltip_Equipment_Core:OnShowEquipEnchant MainEquipAffixData   is nil")
    return
  end
  self.WidgetBinding.EquipSkill_Text_EffectName_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011900017)
  self.WidgetBinding.EquipSkill_Text_EffectDesc_Text = self.PlayerDetailDataModule:GetMainEquipmentAffixDesc(EquipTID, true)
  local IsEquipEnchant = self.PlayerDetailDataModule:IsMainEquipmentEnchantFunctionUnlocked()
  if not IsEquipEnchant or not self.ItemData:HasAnyEnchant() then
    self.WidgetBinding.EquipEnchant_Visibility = UE.ESlateVisibility.Collapsed
    return
  end
  self.WidgetBinding.EquipEnchant_Text_EffectName_Text = _SP.MultiLanguageManager:GetLanguageTransData(1011910046)
  for i = 1, 4 do
    local EnchantID = self.ItemData:GetEnchantID(i) or 0
    if 0 ~= EnchantID then
      local EnchantLevel = self.ItemData:GetEnchantLevel(i) or 0
      local Desc = self.PlayerDetailDataModule:GetMainEquipmentEnchantEffectDesc(EnchantID, EnchantLevel)
      if Desc then
        self.WidgetBinding["EquipEnchant_Text_EffectDesc_" .. i .. "_Text"] = Desc
        self.WidgetBinding["EquipEnchant_Text_EffectDesc_" .. i .. "_Visibility"] = UE.ESlateVisibility.SelfHitTestInvisible
      else
        self.WidgetBinding["EquipEnchant_Text_EffectDesc_" .. i .. "_Visibility"] = UE.ESlateVisibility.Collapsed
      end
    else
      self.WidgetBinding["EquipEnchant_Text_EffectDesc_" .. i .. "_Visibility"] = UE.ESlateVisibility.Collapsed
    end
  end
  self.WidgetBinding.EquipEnchant_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_Common_ItemTooltip_Equipment_Core:OnBag_ItemGainWayClick()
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

function c_UMG_Common_ItemTooltip_Equipment_Core:BagTrackData(nextLocked)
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

function c_UMG_Common_ItemTooltip_Equipment_Core:SetEquipStateVis(IsShow)
  if self.WidgetBP.Overlay_EquipState then
    self.WidgetBinding.Overlay_EquipState_Visibility = IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Common_ItemTooltip_Equipment_Core:SetLockStateVis(IsShow)
  if self.WidgetBP.VerticalBox_1 then
    self.WidgetBinding.VerticalBox_1_Visibility = IsShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  end
end

return c_UMG_Common_ItemTooltip_Equipment_Core
