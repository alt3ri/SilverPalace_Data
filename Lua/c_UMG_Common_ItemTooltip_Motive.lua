local c_UMG_Common_ItemTooltip_Motive = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_ItemTooltip_Motive:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MainPanel_Image_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Image_ItemIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MainPanel_Text_ItemName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AttrUniFallView_UniFallView_AttrText_P_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MotiveId_Text_Target_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEffect_Text_EffectName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MotiveEffect_Text_EffectDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Text_PropDescription_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDesc_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GetMethod_Text_GetMethod_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ItemType_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MotiveStar_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MotiveEffect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_EquipState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EquipState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_Common_ItemTooltip_Motive:OnUnInitialize()
end

function c_UMG_Common_ItemTooltip_Motive:OnShow()
end

function c_UMG_Common_ItemTooltip_Motive:OnHidden()
end

function c_UMG_Common_ItemTooltip_Motive:ItemTooltip_Motive_Init(ParentSubModule, Tag, OpenType, bHideGetWay)
  self.ParentSubModule = ParentSubModule
  self.AccessPathModule = ParentSubModule:GetOtherSubModule("AccessPath")
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self.ParentSubModule:GetOtherSubModule("OutsideAttribute")
  self.itemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  self.IconLoader = _SP.UIManager:CreateIconLoader("UMG_Common_ItemTooltip_Motive" .. Tag)
  self.ItemData = {}
  self.PopupModule = self.ParentSubModule:GetOtherSubModule("Popup")
  self.OpenType = OpenType
  self.bHideGetWay = bHideGetWay
end

function c_UMG_Common_ItemTooltip_Motive:ItemTooltip_Motive_UnInit()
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
  if self.BindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.BindMotiveLocked)
  end
  self.BindMotiveLocked = nil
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
  self.UniqueID = nil
end

function c_UMG_Common_ItemTooltip_Motive:ShowItemToolTip(ItemData)
  if not ItemData then
    _SP.Logger.LogError("c_UMG_Common_ItemTooltip_Motive:ShowItemToolTip MotiveData is nil")
    return
  end
  self.ItemData = ItemData
  self.UniqueID = ItemData.UniqueID
  self.ItemID = ItemData.ItemID
  if self.bindLockClicked then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindLockClicked)
    self.bindLockClicked = nil
  end
  if type(self.UniqueID) == "number" and self.UniqueID > 0 then
    self.bindLockClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ItemState.ButtonClickedEvent, self, self.OnClickedLockButton)
  else
    self.WidgetBP.ItemState:WBPSetActive(false)
  end
  self:OnShowMotiveToolTip()
  self:ShowGetWayInfo()
  if self.WidgetBP.MainPanel and self.WidgetBP.MainPanel.SPScrollBox_Content then
    self.WidgetBP.MainPanel.SPScrollBox_Content:ScrollToStart()
  end
end

function c_UMG_Common_ItemTooltip_Motive:OnShowMotiveToolTip()
  self.ItemLocked = false
  self:ShowItemInfo()
  self:OnShowMotiveInfo()
  self:ShowOwnerInfo()
  self.MainAttr = {}
  local MainAttrEnum = self.ItemData.MainAttribute
  self.SubAttr = {}
  local use_unique_id = type(self.ItemData.UniqueID) == "number" and self.ItemData.UniqueID > 0
  local MotiveAttr = use_unique_id and self.PlayerDetailDataModule:GetMotiveLevelUpAttribute(self.ItemData.UniqueID) or self.PlayerDetailDataModule:GetMotiveLevelUpAttributeByTableID(self.ItemData.ID, self.ItemData.Level, self.ItemData.Break, self.ItemData.Refine)
  if not MotiveAttr then
    _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Motive:OnShowMotiveToolTip MotiveAttr is nil! MotiveID:" .. self.ItemData.ItemID)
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
  if self.BindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.BindMotiveLocked)
    self.BindMotiveLocked = nil
  end
  if type(self.ItemData.UniqueID) == "number" and self.ItemData.UniqueID > 0 then
    self.BindMotiveLocked = self.PlayerDetailDataModule:RegisterMotiveLockDelegate(self, self.OnShowLocked)
  end
end

function c_UMG_Common_ItemTooltip_Motive:OnClickedLockButton()
  if not self.ItemData then
    _SP.Logger.LogError("c_UMG_Common_ItemTooltip_Motive:OnClickedLockButton ItemData is nil")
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
  elseif type(self.ItemData.UniqueID) == "number" and self.ItemData.UniqueID > 0 then
    self.PlayerDetailDataModule:Request_MotiveLock(self.ItemData.UniqueID, nextLocked and 1 or 0)
  end
  self:BagTrackData(nextLocked)
end

function c_UMG_Common_ItemTooltip_Motive:ShowItemInfo()
  local use_unique_id = type(self.ItemData.UniqueID) == "number" and self.ItemData.UniqueID > 0
  local name_id = use_unique_id and self.PlayerDetailDataModule:GetMotiveName(self.ItemData.UniqueID) or self.PlayerDetailDataModule:GetMotiveNameByTableID(self.ItemData.ID, self.ItemData.Level)
  local icon_path = use_unique_id and self.PlayerDetailDataModule:GetMotiveIconPath(self.ItemData.UniqueID) or self.PlayerDetailDataModule:GetMotiveIconPathByTableID(self.ItemData.ID, self.ItemData.Level)
  local type_desc = use_unique_id and self.PlayerDetailDataModule:GetMotiveTypeDesc(self.ItemData.UniqueID) or self.PlayerDetailDataModule:GetMotiveTypeDescByTableID(self.ItemData.ID)
  local isSouvenir = self.ItemData:IsSouvenir()
  type_desc = isSouvenir and 1010900185 or type_desc
  local bg_path = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Info_Quality_2K, self.ItemData.Rare)
  self.IconLoader:LoadIcon(bg_path, self, self.OnLoadItemBG)
  self.WidgetBinding.MainPanel_Text_ItemName_Text = _SP.MultiLanguageManager:GetLanguageTransData(name_id)
  if "" ~= icon_path then
    self.IconLoader:LoadIcon(icon_path, self, self.OnLoadItemIcon)
  end
  self:SetItemTypeDesc(type_desc)
end

function c_UMG_Common_ItemTooltip_Motive:OnLoadItemBG(Image)
  if Image then
    self.WidgetBinding.MainPanel_Image_Quality_SetBrushFromTexture = Image
  end
end

function c_UMG_Common_ItemTooltip_Motive:OnLoadItemIcon(Image)
  if Image then
    self.WidgetBinding.MainPanel_Image_ItemIcon_SetBrushFromTexture = Image
  end
end

function c_UMG_Common_ItemTooltip_Motive:SetItemTypeDesc(TextID)
  local ItemTypeDesc = TextID and _SP.MultiLanguageManager:GetLanguageTransData(TextID) or ""
  self.WidgetBinding.Text_ItemType_Text = ItemTypeDesc
end

function c_UMG_Common_ItemTooltip_Motive:OnShowMotiveInfo()
  self.ItemLocked = 1 == self.ItemData.LockState
  self.WidgetBP.ItemState:WBPSetActive(self.ItemLocked)
  local motiveRefine = self.ItemData.Refine or 0
  self.WidgetBinding.Text_MotiveStar_Text = motiveRefine
  local motiveRefineText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700079), motiveRefine)
  self.WidgetBinding.Text_MotiveEffect_Text = motiveRefineText
  local motiveLevel = self.ItemData.Level or 0
  self.WidgetBinding.Text_Num_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. motiveLevel
  local motiveLock = 1 == self.ItemData.LockState
  self.WidgetBP.ItemState:WBPSetActive(motiveLock)
  local motiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, self.ItemData.Identity)
  local characterBaseInfo = self.PlayerDetailDataModule:GetCurrentCharacterData()
  local motiveIdentityTextID = 1010900037
  if self.OpenType ~= "Bag" and nil ~= characterBaseInfo then
    motiveIdentityTextID = self.ItemData.Identity == characterBaseInfo.Identity_Type and 1010900037 or 1010900038
  end
  local motiveIdentityText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityTextID), _SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.Name))
  self.WidgetBinding.MotiveId_Text_Target_Text = motiveIdentityText
  local use_unique_id = type(self.ItemData.UniqueID) == "number" and self.ItemData.UniqueID > 0
  local motiveID = self.ItemData.UniqueID
  local motiveEffecetName = use_unique_id and self.PlayerDetailDataModule:GetMotiveEffectName(motiveID) or self.PlayerDetailDataModule:GetMotiveEffectNameByTableID(self.ItemData.EffectID)
  motiveEffecetName = -1 ~= motiveEffecetName and _SP.MultiLanguageManager:GetLanguageTransData(motiveEffecetName) or ""
  self.WidgetBinding.MotiveEffect_Text_EffectName_Text = motiveEffecetName
  local motiveEffecetDesc, DescNums
  if use_unique_id then
    motiveEffecetDesc, DescNums = self.PlayerDetailDataModule:GetMotiveEffectDesc(motiveID)
  else
    motiveEffecetDesc, DescNums = self.PlayerDetailDataModule:GetMotiveEffectDescByTableID(self.ItemData.EffectID)
  end
  if -1 ~= motiveEffecetDesc then
    motiveEffecetDesc = self:GetTextUseID(motiveEffecetDesc, table.unpack(DescNums))
  else
    motiveEffecetDesc = ""
  end
  self.WidgetBinding.MotiveEffect_Text_EffectDesc_Text = motiveEffecetDesc
  local isShowExtraBreak = self.ItemData:IsBreakSkinClaimed() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP.Img_CornerTag:SetVisibility(isShowExtraBreak)
  local BackgroundDesc = use_unique_id and self.PlayerDetailDataModule:GetMotiveDesc(motiveID) or self.PlayerDetailDataModule:GetMotiveDescByTableID(self.ItemData.ID)
  BackgroundDesc = -1 ~= BackgroundDesc and _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(BackgroundDesc)) or ""
  self.WidgetBinding.ItemDesc_Text_PropDescription_Text = BackgroundDesc
end

function c_UMG_Common_ItemTooltip_Motive:GetTextUseID(TextID, ...)
  local Text = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TextID))
  Text = _SP.LocalizeUtil.FormatText(Text, ...)
  return Text
end

function c_UMG_Common_ItemTooltip_Motive:ShowOwnerInfo()
  local has_unique_id = type(self.UniqueID) == "number" and self.UniqueID > 0
  local OwnerInstID = has_unique_id and self.ItemData.OwnerInstID or self.ItemData.OwnerUID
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

function c_UMG_Common_ItemTooltip_Motive:OnLoadHeadIcon(Image)
  if Image then
    local headMaterial = self.WidgetBP.Icon_CharacterHead:GetDynamicMaterial()
    headMaterial:SetTextureParameterValue("BaseTexture", Image)
  end
end

function c_UMG_Common_ItemTooltip_Motive:ShowMainAttrInfo()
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

function c_UMG_Common_ItemTooltip_Motive:OnMainAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local MainAttr = self.MainAttr[Index]
  if not MainAttr then
    _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Motive:OnMainAttrEntryInitialized MainAttr is nil, Index: %d", Index)
    return
  end
  local MainAttrConfig = {}
  if self.ItemData.UID then
    MainAttrConfig = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, MainAttr)
    if not MainAttrConfig or not MainAttrConfig.ShowName then
      _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Motive:OnMainAttrEntryInitialized MainAttrConfig is nil, AttributeType: " .. MainAttr.Type)
      return
    end
  elseif type(self.ItemData.UniqueID) == "number" then
    MainAttrConfig = MainAttr
  end
  Widget.Text_Attribute:SetText(MainAttrConfig.ShowName)
  local Value = MainAttrConfig.Value or MainAttrConfig.ValueBefore
  Widget.Text_AttributeValue:SetText(Value)
  local attributeIconPath = self.OutsideAttributeModule:GetAttributeIconPath(MainAttrConfig.ID)
  self.IconLoader:LoadIcon(attributeIconPath, self, self.OnLoadMainAttrIcon, Index)
end

function c_UMG_Common_ItemTooltip_Motive:OnLoadMainAttrIcon(Image, Index)
  local Widget = self.WidgetBP.AttrUniFallView.UniFallView_AttrText_P:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Icon_Attribute:SetBrushFromTexture(Image)
  end
end

function c_UMG_Common_ItemTooltip_Motive:ShowSubAttrInfo()
  local equipDataLen = self.SubAttr and _SP.SPUtil.CountTableNum(self.SubAttr) or 0
  if 0 == equipDataLen then
    _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Motive:ShowEquipSubAttrInfo SubAttr is nil, EquipUID: %d", self.EquipUID or 0)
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

function c_UMG_Common_ItemTooltip_Motive:OnSubAttrEntryInitialized(DeleID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local SubAttr = self.SubAttr[Index]
  if not SubAttr then
    _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Motive:OnSubAttrEntryInitialized SubAttr is nil, Index: %d", Index)
    return
  end
  local SubAttrConfig = {}
  if self.ItemData.UID then
    SubAttrConfig = self.OutsideAttributeModule:GetOutsideAttributeDisplayDataClass().NewFromBriefData(_SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterEquipment, SubAttr)
    if not SubAttrConfig or not SubAttrConfig.ShowName then
      _SP.Logger.LogWarn("c_UMG_Common_ItemTooltip_Motive:OnSubAttrEntryInitialized SubAttrConfig is nil, AttributeType: " .. SubAttr.Type)
      return
    end
  elseif type(self.ItemData.UniqueID) == "number" then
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

function c_UMG_Common_ItemTooltip_Motive:OnLoadSubAttrIcon(Image, Index)
  local Widget = self.WidgetBP.AttrUniFallView.UniFallView_AttrText_S:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Icon_Attribute:SetBrushFromTexture(Image)
  end
end

function c_UMG_Common_ItemTooltip_Motive:OnShowLocked(UID, IsLocked)
  self.ItemLocked = IsLocked
  self.WidgetBP.ItemState:WBPSetActive(self.ItemLocked)
end

function c_UMG_Common_ItemTooltip_Motive:ShowGetWayInfo()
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
  if not access_path_ids and self.OpenType == "Bag" then
    local ItemData = self.itemTableReader and self.itemTableReader:GetItemInfoById(self.ItemID)
    if ItemData then
      access_path_ids = ItemData.AccessPathIDs
    end
  end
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

function c_UMG_Common_ItemTooltip_Motive:JumpEntryInitialized(DelegateID, Index, Widget)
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

function c_UMG_Common_ItemTooltip_Motive:OnClickedJump(DelegateID, LuaIndex)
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

function c_UMG_Common_ItemTooltip_Motive:OnEntryHover(DelegateID, LuaIndex)
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    return
  end
  if self.WidgetBP.MainPanel and self.WidgetBP.MainPanel.SPScrollBox_Content then
    self.WidgetBP.MainPanel.SPScrollBox_Content:SPScrollWidgetIntoView(self.WidgetBP.GetMethod.UniFallView_MethodList, true, UE.EDescendantScrollDestination.Center, 0)
  end
end

function c_UMG_Common_ItemTooltip_Motive:OnBag_ItemGainWayClick()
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

function c_UMG_Common_ItemTooltip_Motive:BagTrackData(nextLocked)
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

return c_UMG_Common_ItemTooltip_Motive
