local It_CSM_CM_MotivePreviewInfo = {}

function It_CSM_CM_MotivePreviewInfo:OnConstruct(ParentSubModule, Widget, Index)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  self.PreviewSystem = self.ParentSubModule:GetSubModuleSystem("CharacterMotivePreviewSystem")
  self.OutsideAttributeModule = self.ParentSubModule:GetOtherSubModule("OutsideAttribute")
  self.Tag = Index and tostring(Index) or "Default"
  self.IconLoader = _SP.UIManager:CreateIconLoader("It_CSM_CM_MotivePreviewInfo" .. self.Tag)
  self.MotiveData = {}
  _SP.UIManager:SetNavigationContextId(Widget, 1)
end

function It_CSM_CM_MotivePreviewInfo:SetMotiveTableID(MotiveTableID, MotiveLevel, MotiveRefine)
  if not MotiveTableID or 0 == MotiveTableID then
    _SP.Logger.LogError("It_CSM_CM_MotivePreviewInfo:SetMotiveUID MotiveTableID is nil or 0")
    return
  end
  self.MotiveTableID = MotiveTableID
  self.MotiveLevel = MotiveLevel
  self.MotiveRefine = MotiveRefine
  self.Widget.ItemState:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:OnShowMotiveInfo()
end

function It_CSM_CM_MotivePreviewInfo:OnShowMotiveInfo()
  local motiveItemID = self.PlayerDetailDataModule:GetItemIDByMotiveID(self.MotiveTableID, true)
  if not motiveItemID then
    _SP.Logger.LogError("It_CSM_CM_MotivePreviewInfo:OnShowMotiveInfo MotiveItemID is nil, MotiveTableID: %d", self.MotiveTableID)
    return
  end
  self.MotiveData = self.PreviewSystem ~= nil and self.PreviewSystem:GetMotiveData(motiveItemID, self.MotiveLevel, self.MotiveRefine) or nil
  if not self.MotiveData then
    return
  end
  self.Widget.CharShow_IntroductionTitle_1.Text_Introduction:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900095))
  self.Widget.CharShow_IntroductionTitle_2.Text_Introduction:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900096))
  self:ShowMotiveItemInfo()
  self:ShowMotiveAttrInfo()
end

function It_CSM_CM_MotivePreviewInfo:ShowMotiveItemInfo()
  local motiveName = self.MotiveData:GetMotiveName()
  if -1 == motiveName then
    _SP.Logger.LogError("It_CSM_CM_MotivePreviewInfo:ShowMotiveItemInfo MotiveName is invalid, MotiveTableID: %d", self.MotiveData.ID)
    return
  end
  self.Widget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveName))
  local motiveDesc = self.MotiveData:GetMotiveDesc()
  local motiveDescText = -1 ~= motiveDesc and _SP.MultiLanguageManager:GetLanguageTransData(motiveDesc) or ""
  self.Widget.CharShow_PropDescription.Text_PropDescription:SetText(motiveDescText)
  local motiveEffecetName = self.PlayerDetailDataModule:GetMotiveEffectNameByTableID(self.MotiveData.EffectID)
  local motiveEffecetDesc, DescNums = self.PlayerDetailDataModule:GetMotiveEffectDescByTableID(self.MotiveData.EffectID)
  if -1 ~= motiveEffecetName and -1 ~= motiveEffecetDesc then
    self.Widget.Text_EffectName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveEffecetName))
    local motiveEffecetDescText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(motiveEffecetDesc), table.unpack(DescNums))
    self.Widget.Text_EffectDescription:SetText(motiveEffecetDescText)
  end
  local motiveRefine = math.floor(self.MotiveData.Refine)
  self.Widget.UMG_CharacterMotive_Stack.Text_MotiveStar:SetText(motiveRefine)
  local refineText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700079), motiveRefine)
  self.Widget.Text_MotiveEffect:SetText(refineText)
  local motiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, self.MotiveData.Identity)
  if not motiveIdentityData then
    _SP.Logger.LogCfgError("C_IdentityTable", self.MotiveData.Identity, nil, "It_CSM_CM_MotivePreviewInfo:ShowMotiveItemInfo motiveIdentityData is nil, IdentityID: %d", self.MotiveData.Identity)
    return
  end
  local identityText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010900037), _SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.Name))
  if identityText then
    self.Widget.Text_Target:SetText(identityText)
  end
  self.Widget.Text_CharacterType:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.RichName))
  local motiveLevel = math.floor(self.MotiveData.Level)
  local motiveCurMaxLevel = self.PlayerDetailDataModule:GetMotiveCurrentMaxLevelByTableID(self.MotiveTableID, self.MotiveData.Break)
  local CurLevelText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010900128), motiveLevel)
  local LevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134)
  self.Widget.Text_MotiveLevel:SetText(CurLevelText .. "/" .. LevelText .. motiveCurMaxLevel)
  local motiveMaxBreak = 6
  local entryLen = self.Widget.UniFallView_Star:GetListItems()
  if entryLen > 0 then
    self.Widget.UniFallView_Star:ResetAllItems()
  else
    if self.bindBreak then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindBreak)
      self.bindBreak = nil
    end
    self.bindBreak = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.UniFallView_Star.BP_OnEntryInitialized, self, self.OnBreakEntryInitialized)
    self.Widget.UniFallView_Star:BP_SetListItems(motiveMaxBreak)
  end
end

function It_CSM_CM_MotivePreviewInfo:OnBreakEntryInitialized(DeleID, i, Widget)
  if not Widget then
    return
  end
  Widget:StopAllAnimations()
  local motiveBreak = self.MotiveData.Break or 0
  i = i + 1
  if motiveBreak >= i then
    Widget.Grey:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget:PlayAnimation(Widget.Star_UpNormal)
  else
    Widget.Grey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget:PlayAnimation(Widget.Star_Normal)
  end
end

function It_CSM_CM_MotivePreviewInfo:OnLoadHeadIcon(Image)
  if Image and self.Widget then
    local headMaterial = self.Widget.CharEquip_EquipState.Icon_Head:GetDynamicMaterial()
    headMaterial:SetTextureParameterValue("BaseTexture", Image)
  end
end

function It_CSM_CM_MotivePreviewInfo:ShowMotiveAttrInfo()
  self.MainAttr = {}
  local MainAttrEnum = self.MotiveData.MainAttribute
  self.MotiveSubAttr = {}
  local MotiveAttr = self.PlayerDetailDataModule:GetMotiveLevelUpAttributeByTableID(self.MotiveData.ID, self.MotiveData.Level, self.MotiveData.Break, self.MotiveData.Refine)
  if not MotiveAttr then
    _SP.Logger.LogError("It_CSM_CM_MotivePreviewInfo:ShowMotiveAttrInfo MotiveAttr is nil, MotiveTableID: %d", self.MotiveData.ID)
    self.Widget.CharShow_PrimaryAttr:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.UniFallView_SecondaryAttr:BP_SetListItems(0)
    return
  end
  for _, Attr in ipairs(MotiveAttr) do
    if MainAttrEnum == Attr.ID then
      table.insert(self.MainAttr, Attr)
    else
      table.insert(self.MotiveSubAttr, Attr)
    end
  end
  self:ShowMainAttrInfo()
  self:ShowSubAttrInfo()
end

function It_CSM_CM_MotivePreviewInfo:ShowMainAttrInfo()
  local Widget = self.Widget.CharShow_PrimaryAttr
  local MainAttr = self.MainAttr[1] or {}
  if not MainAttr or not MainAttr.ID then
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local MainAttrConfig = {}
  MainAttrConfig = MainAttr
  Widget.Text_Attribute:SetText(MainAttrConfig.ShowName)
  local Value = MainAttrConfig.Value or MainAttrConfig.ValueBefore
  Widget.Text_AttributeValue:SetText(Value)
  local attributeIconPath = self.OutsideAttributeModule:GetAttributeIconPath(MainAttrConfig.ID)
  self.IconLoader:LoadIcon(attributeIconPath, self, self.OnLoadMainAttrIcon)
end

function It_CSM_CM_MotivePreviewInfo:OnLoadMainAttrIcon(Image)
  if Image and self.Widget then
    self.Widget.CharShow_PrimaryAttr.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function It_CSM_CM_MotivePreviewInfo:ShowSubAttrInfo()
  local equipDataLen = self.MotiveSubAttr and _SP.SPUtil.CountTableNum(self.MotiveSubAttr) or 0
  if 0 == equipDataLen then
    _SP.Logger.LogWarn(" It_CSM_CM_MotivePreviewInfo:ShowSubAttrInfo() MotiveSubAttr is nil, MotiveUID: %d", self.MotiveTableID)
    self.Widget.UniFallView_SecondaryAttr:BP_SetListItems(0)
    return
  end
  local entryLen = self.Widget.UniFallView_SecondaryAttr:GetEntryListNum()
  if entryLen > 0 then
    if equipDataLen == entryLen then
      self.Widget.UniFallView_SecondaryAttr:ResetAllItems()
    else
      self.Widget.UniFallView_SecondaryAttr:BP_ResetItems(equipDataLen)
    end
  else
    if self.bindSubAttr then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSubAttr)
      self.bindSubAttr = nil
    end
    self.bindSubAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.UniFallView_SecondaryAttr.BP_OnEntryInitialized, self, self.OnSubAttrEntryInitialized)
    self.Widget.UniFallView_SecondaryAttr:BP_SetListItems(equipDataLen)
  end
end

function It_CSM_CM_MotivePreviewInfo:OnSubAttrEntryInitialized(DeleID, i, Widget)
  if not Widget then
    return
  end
  i = i + 1
  local MotiveSubAttr = self.MotiveSubAttr[i]
  if not MotiveSubAttr then
    _SP.Logger.LogWarn("It_CSM_CM_MotivePreviewInfo:OnSubAttrEntryInitialized MotiveSubAttr is nil, Index: %d", i)
    return
  end
  local MotiveSubAttrConfig = MotiveSubAttr
  if not MotiveSubAttrConfig or not MotiveSubAttrConfig.ShowName then
    _SP.Logger.LogError("It_CSM_CM_MotivePreviewInfo:OnSubAttrEntryInitialized MotiveSubAttrConfig is nil, AttributeType: %d", MotiveSubAttr.AttributeData.Type)
    return
  end
  Widget.Text_Attribute:SetText(MotiveSubAttrConfig.ShowName)
  Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
  Widget.Text_AttributeValue:SetText(MotiveSubAttrConfig.ValueBefore)
  local attributeIconPath = self.OutsideAttributeModule:GetAttributeIconPath(MotiveSubAttrConfig.ID)
  self.IconLoader:LoadIcon(attributeIconPath, self, self.OnLoadSubAttrIcon, i)
end

function It_CSM_CM_MotivePreviewInfo:OnLoadSubAttrIcon(Image, Index)
  local Widget = self.Widget.UniFallView_SecondaryAttr:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function It_CSM_CM_MotivePreviewInfo:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.bindBreak then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindBreak)
    self.bindBreak = nil
  end
  if self.bindSubAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSubAttr)
    self.bindSubAttr = nil
  end
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
  self.PreviewSystem = nil
  self.OutsideAttributeModule = nil
end

return It_CSM_CM_MotivePreviewInfo
