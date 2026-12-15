local It_CSM_CM_MotiveCard = {}

function It_CSM_CM_MotiveCard:OnConstruct(ParentSubModule, Widget, NotPlayCommonIn)
  self.Widget = Widget
  self.ParentSubModule = ParentSubModule
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  self.TrainingModule = self.ParentSubModule:GetTrainingModule()
  self.IconLoader = _SP.UIManager:CreateIconLoader("It_CSM_CM_MotiveCard")
  self.bindClickEvent = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnAddMotiveClicked)
  if not NotPlayCommonIn then
    self.Widget:PlayAnimation(self.Widget.Common_In)
  end
  self.isPlayCommonIn = true
end

function It_CSM_CM_MotiveCard:SetMotiveUID(MotiveID)
  if not MotiveID or 0 == MotiveID then
    _SP.Logger.Log("It_CSM_CM_MotiveCard:SetMotiveUID MotiveID is nil ")
    self.Widget.WidgetSwitcher_WeaponState:SetActiveWidgetIndex(0)
    return
  end
  self.MotiveID = MotiveID
  self.Widget.WidgetSwitcher_WeaponState:SetActiveWidgetIndex(1)
  self:ShowMotiveInfo()
  if self.isPlayCommonIn then
    self.isPlayCommonIn = false
  else
    self.Widget:PlayAnimation(self.Widget.Switch_In)
  end
end

function It_CSM_CM_MotiveCard:OnMotiveSkinChanged(MotiveID, IsExtraBreak)
  local curSkinID = self.PlayerDetailDataModule:GetMotiveSkinID(MotiveID)
  if 0 ~= curSkinID then
    self.Widget.Panel_Before:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.Panel_After:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if IsExtraBreak then
      local MotiveRare = self.PlayerDetailDataModule:GetMotiveRare(MotiveID)
      local AnimationName = "Training_Star" .. MotiveRare
      self.Widget:PlayAnimation(self.Widget[AnimationName])
      self.Widget.Img_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:OnSetMotiveIcon(self.CurrentImage)
      self:OnSetNewMotiveIcon()
      self.Widget:PlayAnimation(self.Widget.Card_Switch_Max)
    end
  else
    self:OnSetMotiveIcon(self.CurrentImage)
    self:OnSetNewMotiveIcon()
    self.Widget.Panel_Before:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.Panel_After:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget:PlayAnimation(self.Widget.Card_Switch_Normal)
  end
  local motiveSurfacePath = self.PlayerDetailDataModule:GetMotiveSurfacePath(MotiveID)
  if motiveSurfacePath then
    self.IconLoader:LoadIcon(motiveSurfacePath, self, self.OnLoadNewMotiveIcon)
  end
end

function It_CSM_CM_MotiveCard:ShowMotiveInfo()
  local motiveData = self.PlayerDetailDataModule:GetMotiveData(self.MotiveID)
  if not motiveData then
    _SP.Logger.LogWarn("It_CSM_CM_MotiveCard:ShowMotiveInfo motiveData is nil ")
    return
  end
  local motiveName = self.PlayerDetailDataModule:GetMotiveName(self.MotiveID)
  if not motiveName or -1 == motiveName then
    _SP.Logger.LogWarn("It_CSM_CM_MotiveCard:ShowMotiveInfo motiveName is nil ")
    return
  end
  self.Widget.Text_MotiveName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveName))
  local motiveIdentityData = self.ParentSubModule:OnGetIdentityData(motiveData.Identity)
  if not motiveIdentityData then
    _SP.Logger.LogWarn("It_CSM_CM_MotiveCard:ShowMotiveInfo motiveIdentityData is nil ")
    return
  end
  self.Widget.Text_CharacterName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(motiveIdentityData.RichName))
  local motiveSurfacePath = self.PlayerDetailDataModule:GetMotiveSurfacePath(self.MotiveID)
  if motiveSurfacePath then
    self.IconLoader:LoadIcon(motiveSurfacePath, self, self.OnLoadMotiveIcon, true)
  end
  local motiveRare = motiveData.Rare
  for i = 1, 5 do
    local star = self.Widget["WidgetSwitcher_Star_" .. i]
    if star then
      star:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  for i = 1, motiveRare do
    local star = self.Widget["WidgetSwitcher_Star_" .. i]
    if star then
      star:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  local hasExtraBreak = motiveData:IsBreakSkinClaimed()
  local isShowExtraBreak = hasExtraBreak and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.Widget.Img_CornerTag:SetVisibility(isShowExtraBreak)
  local curSkinID = self.PlayerDetailDataModule:GetMotiveSkinID(self.MotiveID)
  if 0 ~= curSkinID then
    self.Widget.Panel_Before:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Widget.Panel_After:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.Widget.Panel_Before:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.Widget.Panel_After:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function It_CSM_CM_MotiveCard:OnLoadMotiveIcon(Image, bIsAll)
  if Image and self.Widget then
    if bIsAll then
      self:OnSetMotiveIcon(Image)
      self:OnSetNewMotiveIcon(Image)
    else
      self:OnSetMotiveIcon(Image)
    end
  end
end

function It_CSM_CM_MotiveCard:OnSetMotiveIcon(Image)
  local material = self.Widget.Icon_Motive_1:GetDynamicMaterial()
  if material then
    material:SetTextureParameterValue("BaseColorTexture", Image)
  end
  local material1 = self.Widget.Icon_Motive_2:GetDynamicMaterial()
  if material1 then
    material1:SetTextureParameterValue("BaseColorTexture", Image)
  end
  local material2 = self.Widget.Icon_Motive:GetDynamicMaterial()
  if material2 then
    material2:SetTextureParameterValue("BaseTexture", Image)
  end
end

function It_CSM_CM_MotiveCard:OnSetNewMotiveIcon(Image)
  if nil ~= Image then
    self.CurrentImage = Image
  end
  local material = self.Widget.Icon_Motive_New:GetDynamicMaterial()
  if material then
    material:SetTextureParameterValue("BaseColorTexture", Image)
  end
  local material1 = self.Widget.Icon_Motive_New_1:GetDynamicMaterial()
  if material1 then
    material1:SetTextureParameterValue("BaseColorTexture", Image)
  end
  local material2 = self.Widget.Icon_Motive_New_2:GetDynamicMaterial()
  if material2 then
    material2:SetTextureParameterValue("BaseTexture", Image)
  end
end

function It_CSM_CM_MotiveCard:OnLoadNewMotiveIcon(Image)
  if Image and self.Widget then
    self:OnSetNewMotiveIcon(Image)
  end
end

function It_CSM_CM_MotiveCard:OnAddMotiveClicked()
  local curCharacterData = self.ParentSubModule:GetCurrentCharacterData()
  if not curCharacterData then
    _SP.Logger.LogWarn("It_CSM_CM_MotiveCard:OnAddMotiveClicked curCharacterData is nil ")
    return
  end
  if not curCharacterData:IsServerData() then
    return
  end
  local isSwitchFunction = self.TrainingModule:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveSelect)
  if not isSwitchFunction then
    _SP.Logger.LogWarn("It_CSM_CM_MotiveCard:OnAddMotiveClicked Can't SwitchFunction MotiveSelect")
  end
end

function It_CSM_CM_MotiveCard:PlayChangeMotiveCardAnim()
  self:OnMotiveSkinChanged(self.MotiveID)
end

function It_CSM_CM_MotiveCard:OnDestroy()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.bindClickEvent then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindClickEvent)
    self.bindClickEvent = nil
  end
  self.Widget:PlayAnimation(self.Widget.Common_Out)
  self.Widget = nil
  self.ParentSubModule = nil
  self.PlayerDetailDataModule = nil
  self.CurrentImage = nil
end

return It_CSM_CM_MotiveCard
