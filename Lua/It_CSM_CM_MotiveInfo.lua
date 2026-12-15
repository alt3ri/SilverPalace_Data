local It_CSM_CM_MotiveInfo = {}

function It_CSM_CM_MotiveInfo:OnConstruct(ParentSubModule, Widget, Index)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  self.OutsideAttributeModule = self.ParentSubModule:GetOtherSubModule("OutsideAttribute")
  self.Popup = self.ParentSubModule:GetOtherSubModule("Popup")
  self.trainingModule = self.ParentSubModule:GetTrainingModule()
  self.MotiveLocked = false
  self.Tag = Index and tostring(Index) or "Default"
  self.IconLoader = _SP.UIManager:CreateIconLoader("It_CSM_CM_MotiveInfo" .. self.Tag)
  self.isShowCompare = false
  self.MotiveConfig = {}
  self.MotiveData = {}
  local curCharacterData = self.ParentSubModule:GetCurrentCharacterData()
  if curCharacterData and not curCharacterData:IsServerData() then
    self.Widget.HorizontalBox_2:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.Widget.ItemState:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.bindLockClicked then
      _SP.DelegateEntry:UnRegisterMulticastCPPDelegate(self.bindLockClicked)
      self.bindLockClicked = nil
    end
    self.bindLockClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.Widget.ItemState.ButtonClickedEvent, self, self.OnClickedLockButton)
    self.bindMotiveLocked = self.PlayerDetailDataModule:RegisterMotiveLockDelegate(self, self.OnShowLocked)
  end
end

function It_CSM_CM_MotiveInfo:SetMotiveUID(MotiveUID, IsShowCompare)
  if not MotiveUID or 0 == MotiveUID then
    _SP.Logger.LogError("It_CSM_CM_MotiveInfo:SetMotiveUID MotiveUID is nil or 0")
    return
  end
  self.MotiveUID = MotiveUID
  self.Widget.SPScrollBox:SetScrollOffset(0)
  self.isShowCompare = IsShowCompare or false
  local curCharacterData = self.ParentSubModule:GetCurrentCharacterData()
  if curCharacterData and not curCharacterData:IsServerData() then
    self.Widget.ItemState:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    local ShowLock = self.isShowCompare and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
    self.Widget.ItemState:SetVisibility(ShowLock)
  end
  self:OnShowMotiveInfo()
end

function It_CSM_CM_MotiveInfo:OnShowLocked(UID, LockState)
  if self.MotiveUID == UID then
    self.MotiveLocked = LockState
    self.Widget.ItemState:WBPSetActive(self.MotiveLocked)
    local Tips = LockState and 1010900124 or 1010900123
    if self.Popup then
      self.Popup:ShowToastWidgetByID(Tips)
    end
  end
end

function It_CSM_CM_MotiveInfo:OnShowMotiveInfo()
  self.MotiveData = self.PlayerDetailDataModule:GetMotiveData(self.MotiveUID)
  if not self.MotiveData then
    _SP.Logger.LogError("It_CSM_CM_MotiveInfo:OnShowMotiveInfo MotiveData is nil, MotiveUID: %d", self.MotiveUID)
    return
  end
  self.MotiveLocked = 1 == self.MotiveData.LockState
  self.Widget.ItemState:WBPSetActive(self.MotiveLocked)
  self.Widget.CharShow_IntroductionTitle_1.Text_Introduction:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900095))
  self.Widget.CharShow_IntroductionTitle_2.Text_Introduction:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900096))
  self:ShowMotiveItemInfo()
  self:ShowMotiveAttrInfo()
  self:ShowMotiveOwner()
end

function It_CSM_CM_MotiveInfo:ShowMotiveItemInfo()
  local motiveName = self.PlayerDetailDataModule:GetMotiveName(self.MotiveData.UniqueID)
  self.Widget.Text_Name:SetText(-1 ~= motiveName and _SP.MultiLanguageManager:GetLanguageTransData(motiveName) or "")
  local motiveDesc = self.PlayerDetailDataModule:GetMotiveDesc(self.MotiveData.UniqueID)
  self.Widget.CharShow_PropDescription.Text_PropDescription:SetText(-1 ~= motiveDesc and _SP.MultiLanguageManager:GetLanguageTransData(motiveDesc) or "")
  local motiveEffecetName = self.PlayerDetailDataModule:GetMotiveEffectName(self.MotiveUID)
  local motiveEffecetDesc, DescNums = self.PlayerDetailDataModule:GetMotiveEffectDesc(self.MotiveUID)
  if -1 ~= motiveEffecetName and -1 ~= motiveEffecetDesc then
    self.Widget.Text_EffectName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveEffecetName))
    local motiveEffecetDescText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(motiveEffecetDesc), table.unpack(DescNums))
    self.Widget.Text_EffectDescription:SetText(motiveEffecetDescText)
  end
  local motiveRefine = self.MotiveData.Refine
  self.Widget.UMG_CharacterMotive_Stack.Text_MotiveStar:SetText(motiveRefine)
  local refineText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010700079), motiveRefine)
  self.Widget.Text_MotiveEffect:SetText(refineText)
  local motiveIdentityData = self.ParentSubModule:OnGetIdentityData(self.MotiveData.Identity)
  if not motiveIdentityData then
    _SP.Logger.LogError("It_CSM_CM_MotiveInfo:ShowMotiveItemInfo motiveIdentityData is nil, IdentityID: %d", self.MotiveData.Identity)
    return
  end
  local characterBaseInfo = self.trainingModule:GetCurrentCharacterData()
  local identityText
  if self.MotiveData.Identity == characterBaseInfo.Identity_Type then
    identityText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010900037), _SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.Name))
  else
    identityText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010900038), _SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.Name))
  end
  if identityText then
    self.Widget.Text_Target:SetText(identityText)
  end
  self.Widget.Text_CharacterType:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.RichName))
  local motiveLevel = self.MotiveData.Level
  local motiveCurMaxLevel = self.PlayerDetailDataModule:GetMotiveCurrentMaxLevel(self.MotiveUID)
  local CurLevelText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1010900128), motiveLevel)
  self.Widget.Text_MotiveLevel:SetText(CurLevelText .. "/" .. _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. motiveCurMaxLevel)
  local motiveMaxBreak = self.PlayerDetailDataModule:GetMotiveBreakLevelShowMax()
  if self.bindBreak then
    local entryLen = self.Widget.UniFallView_Star:GetListItems()
    self.Widget.UniFallView_Star:ResetAllItems()
  else
    self.bindBreak = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.UniFallView_Star.BP_OnEntryInitialized, self, self.OnBreakEntryInitialized)
    self.Widget.UniFallView_Star:BP_SetListItems(motiveMaxBreak)
  end
end

function It_CSM_CM_MotiveInfo:OnBreakEntryInitialized(DeleID, i, Widget)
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

function It_CSM_CM_MotiveInfo:OnLoadHeadIcon(Image)
  if Image and self.Widget then
    local headMaterial = self.Widget.CharShow_EquipState.Icon_Head:GetDynamicMaterial()
    headMaterial:SetTextureParameterValue("BaseTexture", Image)
  end
end

function It_CSM_CM_MotiveInfo:SetCompareVis(isShowCompare)
  if isShowCompare then
    self.Widget.UniFallView_SecondaryAttr:ResetAllItems()
    self.Widget.UniFallView_Star:ResetAllItems()
  end
end

function It_CSM_CM_MotiveInfo:ShowMotiveAttrInfo()
  self.MainAttr = {}
  local MainAttrEnum = self.MotiveData.MainAttribute
  self.MotiveSubAttr = {}
  local MotiveAttr = self.PlayerDetailDataModule:GetMotiveLevelUpAttribute(self.MotiveData.UniqueID)
  if not MotiveAttr then
    _SP.Logger.LogError("It_CSM_CM_MotiveInfo:ShowMotiveAttrInfo MotiveAttr is nil, MotiveItemID: %d", self.MotiveData.ItemID)
    return
  end
  for _, Attr in ipairs(MotiveAttr) do
    if 101 == MainAttrEnum or 102 == MainAttrEnum then
      table.insert(self.MotiveSubAttr, Attr)
    end
  end
  self:ShowMainAttrInfo()
  self:ShowSubAttrInfo()
end

function It_CSM_CM_MotiveInfo:ShowMainAttrInfo()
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

function It_CSM_CM_MotiveInfo:OnLoadMainAttrIcon(Image)
  if Image and self.Widget then
    self.Widget.CharShow_PrimaryAttr.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function It_CSM_CM_MotiveInfo:ShowSubAttrInfo()
  local equipDataLen = self.MotiveSubAttr and _SP.SPUtil.CountTableNum(self.MotiveSubAttr) or 0
  if 0 == equipDataLen then
    _SP.Logger.LogWarn(" It_CSM_CM_MotiveInfo:ShowSubAttrInfo() MotiveSubAttr is nil, MotiveUID: %d", self.MotiveUID)
    return
  end
  if self.bindSubAttr then
    self.Widget.UniFallView_SecondaryAttr:BP_ResetItems(equipDataLen)
  else
    self.bindSubAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.Widget.UniFallView_SecondaryAttr.BP_OnEntryInitialized, self, self.OnSubAttrEntryInitialized)
    self.Widget.UniFallView_SecondaryAttr:BP_SetListItems(equipDataLen)
  end
end

function It_CSM_CM_MotiveInfo:OnSubAttrEntryInitialized(DeleID, i, Widget)
  if not Widget then
    return
  end
  i = i + 1
  local MotiveSubAttr = self.MotiveSubAttr[i]
  if not MotiveSubAttr then
    _SP.Logger.LogWarn("It_CSM_CM_MotiveInfo:OnSubAttrEntryInitialized MotiveSubAttr is nil, Index: %d", i)
    return
  end
  local MotiveSubAttrConfig = MotiveSubAttr
  if not MotiveSubAttrConfig or not MotiveSubAttrConfig.ShowName then
    _SP.Logger.LogError("It_CSM_CM_MotiveInfo:OnSubAttrEntryInitialized MotiveSubAttrConfig is nil, AttributeType: %d", MotiveSubAttr.AttributeData.Type)
    return
  end
  Widget.Text_Attribute:SetText(MotiveSubAttrConfig.ShowName)
  Widget.WidgetSwitcher_Text:SetActiveWidgetIndex(0)
  Widget.Text_AttributeValue:SetText(MotiveSubAttrConfig.ValueBefore)
  local attributeIconPath = self.OutsideAttributeModule:GetAttributeIconPath(MotiveSubAttrConfig.ID)
  self.IconLoader:LoadIcon(attributeIconPath, self, self.OnLoadSubAttrIcon, i)
end

function It_CSM_CM_MotiveInfo:OnLoadSubAttrIcon(Image, Index)
  local Widget = self.Widget.UniFallView_SecondaryAttr:GetEntryWidgetFromItem(Index - 1)
  if Image and Widget then
    Widget.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function It_CSM_CM_MotiveInfo:OnClickedLockButton()
  local motiveState = self.MotiveLocked and 0 or 1
  self.PlayerDetailDataModule:Request_MotiveLock(self.MotiveUID, motiveState)
end

function It_CSM_CM_MotiveInfo:ShowMotiveOwner()
  if self.MotiveData.OwnerInstID and 0 ~= self.MotiveData.OwnerInstID then
    self.Widget.CharShow_EquipState:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.isShowCompare then
      self.Widget.CharShow_EquipState.Text_Equipped:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900118))
      self.Widget.CharShow_EquipState.Icon_Head:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.Widget.CharShow_EquipState.Text_Equipped:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010900117))
      self.Widget.CharShow_EquipState.Icon_Head:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local OwnerIconName = self.PlayerDetailDataModule:GetCharacterHeadIcon(self.MotiveData.OwnerInstID)
      local headIconPath = OwnerIconName
      self.IconLoader:LoadIcon(headIconPath, self, self.OnLoadHeadIcon)
    end
  else
    self.Widget.CharShow_EquipState:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function It_CSM_CM_MotiveInfo:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.bindBreak then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindBreak)
    self.bindBreak = nil
  end
  if self.bindMotiveLocked then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.bindMotiveLocked)
  end
  self.bindMotiveLocked = nil
  if self.bindLockClicked then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindLockClicked)
    self.bindLockClicked = nil
  end
  if self.bindSubAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindSubAttr)
    self.bindSubAttr = nil
  end
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
  self.OutsideAttributeModule = nil
end

return It_CSM_CM_MotiveInfo
