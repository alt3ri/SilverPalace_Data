local c_UMG_CharacterMotive_Info = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_CharacterMotive_Info:GetPlayerDetailDataModule()
  if self.PlayerDetailDataModule == nil then
    self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  end
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Info:GetPlayerDetailDataModule PlayerDetailDataModule is nil")
  end
  return self.PlayerDetailDataModule
end

function c_UMG_CharacterMotive_Info:GetOutsideAttributeModule()
  if self.OutsideAttributeModule == nil then
    self.OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  end
  return self.OutsideAttributeModule
end

function c_UMG_CharacterMotive_Info:OnConstruct()
  self.MotiveTableID = nil
  self.MotiveLevel = nil
  self.MotiveRefine = nil
  self.bPreviewMaxLevel = false
  self.MotiveData = {}
  self.MainAttr = {}
  self.MotiveSubAttr = {}
  self.bindBreak = nil
  self.bindSubAttr = nil
  if self.WidgetBP then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1)
  end
end

function c_UMG_CharacterMotive_Info:OnInitialize()
end

function c_UMG_CharacterMotive_Info:OnUnInitialize()
  if self.bindBreak then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindBreak)
    self.bindBreak = nil
  end
  if self.bindSubAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSubAttr)
    self.bindSubAttr = nil
  end
  self.MotiveTableID = nil
  self.MotiveLevel = nil
  self.MotiveRefine = nil
  self.bPreviewMaxLevel = nil
  self.MotiveData = nil
  self.MainAttr = nil
  self.MotiveSubAttr = nil
  self.PlayerDetailDataModule = nil
  self.OutsideAttributeModule = nil
end

function c_UMG_CharacterMotive_Info:OnShow()
end

function c_UMG_CharacterMotive_Info:OnHidden()
end

function c_UMG_CharacterMotive_Info:SetMotiveTableID(MotiveTableID, MotiveLevel, MotiveRefine, bPreviewMaxLevel)
  if not MotiveTableID or 0 == MotiveTableID then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Info:SetMotiveTableID MotiveTableID is nil or 0")
    return
  end
  self.MotiveTableID = MotiveTableID
  self.MotiveLevel = MotiveLevel
  self.MotiveRefine = MotiveRefine
  self.bPreviewMaxLevel = bPreviewMaxLevel or false
  if self.WidgetBP == nil then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Info:SetMotiveTableID WidgetBP is nil, MotiveTableID: %d", MotiveTableID)
    return
  end
  self.WidgetBP.ItemState:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:OnShowMotiveInfo()
end

function c_UMG_CharacterMotive_Info:OnShowMotiveInfo()
  local PlayerDetailDataModule = self:GetPlayerDetailDataModule()
  if not PlayerDetailDataModule then
    return
  end
  local motiveItemID = PlayerDetailDataModule:GetItemIDByMotiveID(self.MotiveTableID, true)
  if not motiveItemID then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Info:OnShowMotiveInfo MotiveItemID is nil, MotiveTableID: %d", self.MotiveTableID)
    return
  end
  if self.bPreviewMaxLevel then
    local previewRefine = self.MotiveRefine
    if type(previewRefine) ~= "number" then
      previewRefine = PlayerDetailDataModule:GetMotiveMaxRefineByTableID(self.MotiveTableID)
    end
    self.MotiveData = PlayerDetailDataModule:BuildMotiveMaxPreviewData(motiveItemID, previewRefine)
  else
    self.MotiveData = PlayerDetailDataModule:BuildMotivePreviewData(motiveItemID, self.MotiveLevel, self.MotiveRefine)
  end
  if not self.MotiveData then
    return
  end
  self.WidgetBP.CharShow_IntroductionTitle_1.Text_Introduction:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900095))
  self.WidgetBP.CharShow_IntroductionTitle_2.Text_Introduction:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900096))
  self:ShowMotiveItemInfo()
  self:ShowMotiveAttrInfo()
end

function c_UMG_CharacterMotive_Info:ShowMotiveItemInfo()
  local PlayerDetailDataModule = self:GetPlayerDetailDataModule()
  if not PlayerDetailDataModule then
    return
  end
  local motiveName = self.MotiveData:GetMotiveName()
  if -1 == motiveName then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Info:ShowMotiveItemInfo MotiveName is invalid, MotiveTableID: %d", self.MotiveData.ID)
    return
  end
  self.WidgetBP.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveName))
  local motiveDesc = self.MotiveData:GetMotiveDesc()
  local motiveDescText = -1 ~= motiveDesc and _SP.MultiLanguageManager:GetLanguageTransData(motiveDesc) or ""
  self.WidgetBP.CharShow_PropDescription.Text_PropDescription:SetText(motiveDescText)
  local motiveEffectName = PlayerDetailDataModule:GetMotiveEffectNameByTableID(self.MotiveData.EffectID)
  local motiveEffectDesc, DescNums = PlayerDetailDataModule:GetMotiveEffectDescByTableID(self.MotiveData.EffectID)
  if -1 ~= motiveEffectName and -1 ~= motiveEffectDesc then
    self.WidgetBP.Text_EffectName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveEffectName))
    local motiveEffectDescText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(motiveEffectDesc), table.unpack(DescNums))
    self.WidgetBP.Text_EffectDescription:SetText(motiveEffectDescText)
  end
  local motiveRefine = math.floor(self.MotiveData.Refine)
  self.WidgetBP.UMG_CharacterMotive_Stack.Text_MotiveStar:SetText(motiveRefine)
  local refineText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700079), motiveRefine)
  self.WidgetBP.Text_MotiveEffect:SetText(refineText)
  local motiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, self.MotiveData.Identity)
  if not motiveIdentityData then
    _SP.Logger.LogCfgError("C_IdentityTable", self.MotiveData.Identity, nil, "c_UMG_CharacterMotive_Info:ShowMotiveItemInfo motiveIdentityData is nil, IdentityID: %d", self.MotiveData.Identity)
    return
  end
  local identityText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010900037), _SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.Name))
  if identityText then
    self.WidgetBP.Text_Target:SetText(identityText)
  end
  self.WidgetBP.Text_CharacterType:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.RichName))
  local motiveLevel = math.floor(self.MotiveData.Level)
  local motiveCurMaxLevel = PlayerDetailDataModule:GetMotiveCurrentMaxLevelByTableID(self.MotiveTableID, self.MotiveData.Break)
  local CurLevelText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010900128), motiveLevel)
  local LevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134)
  self.WidgetBP.Text_MotiveLevel:SetText(CurLevelText .. "/" .. LevelText .. motiveCurMaxLevel)
  local motiveMaxBreak = PlayerDetailDataModule:GetMotiveBreakLevelShowMax()
  local entryLen = self.WidgetBP.UniFallView_Star:GetListItems()
  if entryLen > 0 then
    self.WidgetBP.UniFallView_Star:ResetAllItems()
  else
    if self.bindBreak then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindBreak)
      self.bindBreak = nil
    end
    self.bindBreak = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Star.BP_OnEntryInitialized, self, self.OnBreakEntryInitialized)
    self.WidgetBP.UniFallView_Star:BP_SetListItems(motiveMaxBreak)
  end
end

function c_UMG_CharacterMotive_Info:OnBreakEntryInitialized(DeleID, i, Widget)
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

function c_UMG_CharacterMotive_Info:OnLoadHeadIcon(Image)
  if Image and self.WidgetBP then
    local headMaterial = self.WidgetBP.CharEquip_EquipState.Icon_Head:GetDynamicMaterial()
    headMaterial:SetTextureParameterValue("BaseTexture", Image)
  end
end

function c_UMG_CharacterMotive_Info:ShowMotiveAttrInfo()
  self.MainAttr = {}
  local MainAttrEnum = self.MotiveData.MainAttribute
  self.MotiveSubAttr = {}
  local PlayerDetailDataModule = self:GetPlayerDetailDataModule()
  if not PlayerDetailDataModule then
    return
  end
  local MotiveAttr = PlayerDetailDataModule:GetMotiveLevelUpAttributeByTableID(self.MotiveData.ID, self.MotiveData.Level, self.MotiveData.Break, self.MotiveData.Refine)
  if not MotiveAttr then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Info:ShowMotiveAttrInfo MotiveAttr is nil, MotiveTableID: %d", self.MotiveData.ID)
    self.WidgetBP.CharShow_PrimaryAttr:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.UniFallView_SecondaryAttr:BP_SetListItems(0)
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

function c_UMG_CharacterMotive_Info:ShowMainAttrInfo()
  local Widget = self.WidgetBP.CharShow_PrimaryAttr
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
  local OutsideAttributeModule = self:GetOutsideAttributeModule()
  if not OutsideAttributeModule then
    return
  end
  local attributeIconPath = OutsideAttributeModule:GetAttributeIconPath(MainAttrConfig.ID)
  self:LoadIcon(attributeIconPath, self, self.OnLoadMainAttrIcon)
end

function c_UMG_CharacterMotive_Info:OnLoadMainAttrIcon(Image)
  if Image and self.WidgetBP then
    self.WidgetBP.CharShow_PrimaryAttr.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterMotive_Info:ShowSubAttrInfo()
  local equipDataLen = self.MotiveSubAttr and _SP.SPUtil.CountTableNum(self.MotiveSubAttr) or 0
  if 0 == equipDataLen then
    _SP.Logger.LogWarn(" c_UMG_CharacterMotive_Info:ShowSubAttrInfo() MotiveSubAttr is nil, MotiveTableID: %d", self.MotiveTableID)
    self.WidgetBP.UniFallView_SecondaryAttr:BP_SetListItems(0)
    return
  end
  local entryLen = self.WidgetBP.UniFallView_SecondaryAttr:GetEntryListNum()
  if entryLen > 0 then
    if equipDataLen == entryLen then
      self.WidgetBP.UniFallView_SecondaryAttr:ResetAllItems()
    else
      self.WidgetBP.UniFallView_SecondaryAttr:BP_ResetItems(equipDataLen)
    end
  else
    if self.bindSubAttr then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSubAttr)
      self.bindSubAttr = nil
    end
    self.bindSubAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_SecondaryAttr.BP_OnEntryInitialized, self, self.OnSubAttrEntryInitialized)
    self.WidgetBP.UniFallView_SecondaryAttr:BP_SetListItems(equipDataLen)
  end
end

function c_UMG_CharacterMotive_Info:OnSubAttrEntryInitialized(DeleID, i, Widget)
  if not Widget then
    return
  end
  i = i + 1
  local MotiveSubAttr = self.MotiveSubAttr[i]
  if not MotiveSubAttr then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_Info:OnSubAttrEntryInitialized MotiveSubAttr is nil, Index: %d", i)
    return
  end
  local MotiveSubAttrConfig = MotiveSubAttr
  if not MotiveSubAttrConfig or not MotiveSubAttrConfig.ShowName then
    _SP.Logger.LogError("c_UMG_CharacterMotive_Info:OnSubAttrEntryInitialized MotiveSubAttrConfig is nil, AttributeType: %d", MotiveSubAttr.AttributeData.Type)
    return
  end
  Widget.Text_Attribute:SetText(MotiveSubAttrConfig.ShowName)
  Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
  Widget.Text_AttributeValue:SetText(MotiveSubAttrConfig.ValueBefore)
  local OutsideAttributeModule = self:GetOutsideAttributeModule()
  if not OutsideAttributeModule then
    return
  end
  local attributeIconPath = OutsideAttributeModule:GetAttributeIconPath(MotiveSubAttrConfig.ID)
  self:LoadIcon(attributeIconPath, self, self.OnLoadSubAttrIcon, i)
end

function c_UMG_CharacterMotive_Info:OnLoadSubAttrIcon(Image, Index)
  if not self.WidgetBP then
    return
  end
  local Widget = self.WidgetBP.UniFallView_SecondaryAttr:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

return c_UMG_CharacterMotive_Info
