local c_UMG_CharacterIdentity_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterIdentity_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_CharLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enhance_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enhance_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Txt_Title_R_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Exp_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    CharIdentity_Element_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CharacterType_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_BattlePosition_SW_Number_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharIdentity_BattlePosition_Text_Attribute_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_BattlePosition_Text_Attribute_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_BattlePosition_Text_Attribute_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_BattlePosition_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Motive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharIdentity_Motive_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_ViewSkill_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ViewSkills_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enhance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharIdentity_Motive_SW_Motive_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharIdentity_Motive_Text_Identity_Satisfied_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_Motive_Text_Identity_NotSatisfied_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_ViewSkills_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_Motive_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_AttrList_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_AffinityEntry_SW_Deco_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharIdentity_AffinityEntry_Text_AffinityProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_AffinityEntry_Text_AffinityEntry_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CharLevelTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharIdentity_AffinityEntry_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Tutorial_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_CharacterGuideBook_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharIdentity_Motive_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharIdentity_Motive_SW_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharIdentity_Motive_UniFallView_Star_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CharMaxLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Skin_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharIdentity_Element_NameReveal_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetIdentityObserver()
  self.breakMax = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.curCharacterData = nil
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.isLevelUp = false
  self.battlePositionIconHandle = {}
  self.skinEntryRedDotHandles = {}
  self:SetWidgetLuaBindingLocalizedText("Btn_Preview_Txt_Title_Text", 1010900120)
  self:SetWidgetLuaBindingLocalizedText("Btn_Preview_Txt_Title_R_Text", 1010900121)
  self:SetWidgetLuaBindingLocalizedText("Text_CharLevelTips_Text", 1010900144)
  self:SetWidgetLuaBindingLocalizedText("CharIdentity_Motive_UMG_InputPrompt_Txt_Key_Text", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("CharIdentity_AffinityEntry_Text_AffinityEntry_Text", 1951000001)
  self:SetWidgetLuaBindingLocalizedText("Btn_Enhance_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Text_ViewSkills_Text", 1010900146)
  self:SetWidgetLuaBindingLocalizedText("CharIdentity_BattlePosition_UMG_InputPrompt_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("CharIdentity_ViewSkill_UMG_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("CharIdentity_AttrList_UMG_InputPrompt_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("CharIdentity_Element_NameReveal_UMG_InputPrompt_WBPText", 1000001008)
  self.NameMaskCOntroller = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.CharIdentity_Element.NameReveal)
end

function c_UMG_CharacterIdentity_V2:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:DestoryIdentityObserver()
  local training_module = self:GetTrainingModule()
  if not training_module then
    return
  end
  training_module:UnRegisterContent(self, true)
  if nil ~= training_module.RedDotUI then
    if nil ~= self.canBreakRedDotRegisterId then
      training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self.canBreakRedDotRegisterId)
      self.canBreakRedDotRegisterId = nil
    end
    for _, redDotRegisterId in pairs(self.skinEntryRedDotHandles) do
      training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(redDotRegisterId)
    end
    _SP.SPUtil.ResetTable(self.skinEntryRedDotHandles)
  end
end

function c_UMG_CharacterIdentity_V2:OnShow()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.BindCharacterAttrChange = self.PlayerDetailDataModule:RegisterCharacterAttributeChangedDelegate(self, self.OnShowCharacterAttribute)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:RegisterContent(self)
  local curCharacterTraningMode = training_module:GetCurrentTrainingModeConfig()
  if not curCharacterTraningMode then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity_V2:OnShow() GetCurrentTrainingModeConfig is nil")
    return
  end
  self.curCharacterData = training_module:GetCurrentCharacterData()
  local bIsPreview = false
  if self.curCharacterData:IsPreviewData() then
    self:OnShowPreviewCharacterIdentity()
    self:InitPreviewBtnState()
    bIsPreview = true
  elseif not self.curCharacterData:IsServerData() then
    self:OnShowTmpCharacterIdentity()
  else
    self:OnShowCharacterIdentity()
  end
  self:OnShowCharacterInfo()
  self:CheckTrainingFunctionVisibility()
  if not bIsPreview then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Enhance, 1, false)
    local viewModel = training_module:GetViewModel()
    if nil ~= viewModel then
      local UMG_CharacterShow_Main = viewModel:GetWidgetLuaObject("UMG_CharacterShow_Main")
      if UMG_CharacterShow_Main and UMG_CharacterShow_Main.WidgetBP and UMG_CharacterShow_Main.WidgetBP.UMG_Common_Top_Character and UMG_CharacterShow_Main.WidgetBP.UMG_Common_Top_Character.UMG_Common_Character_Tab_PC then
        _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.HorizontalBox_1, UMG_CharacterShow_Main.WidgetBP.UMG_Common_Top_Character, UMG_CharacterShow_Main.WidgetBP.UMG_Common_Top_Character.UMG_Common_Character_Tab_PC)
      end
    end
  end
end

function c_UMG_CharacterIdentity_V2:OnInputDeviceChanged(InputDeviceType)
  if self.curCharacterData and self.curCharacterData:IsPreviewData() then
    self:OnPreviewModeInputDeviceChanged(InputDeviceType)
  elseif 2 == InputDeviceType then
    self.WidgetBP.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterIdentity_V2:OnPreviewModeInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.WidgetBP.Btn_Preview.Key_L:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.Btn_Preview.Key_L:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterIdentity_V2:OnHidden()
  if self.bindBreak then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindBreak)
    self.bindBreak = nil
  end
  self.breakMax = nil
  if self.BindCharacterAttrChange then
    self.PlayerDetailDataModule:UnRegisterCharacterAttributeChangedDelegate(self.BindCharacterAttrChange)
    self.BindCharacterAttrChange = nil
  end
  if self.bindMotiveRare then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindMotiveRare)
    self.bindMotiveRare = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  for _, icon_handle in pairs(self.battlePositionIconHandle) do
    self.IconLoader:ReleaseHandle(icon_handle)
  end
  _SP.SPUtil.ResetTable(self.battlePositionIconHandle)
  if self.BindAttr then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindAttr)
    self.BindAttr = nil
  end
  local training_module = self:GetTrainingModule()
  if training_module then
    local viewModel = training_module:GetViewModel()
    if nil ~= viewModel then
      local UMG_CharacterShow_Main = viewModel:GetWidgetLuaObject("UMG_CharacterShow_Main")
      if UMG_CharacterShow_Main and UMG_CharacterShow_Main.WidgetBP and UMG_CharacterShow_Main.WidgetBP.UMG_Common_Top_Character and UMG_CharacterShow_Main.WidgetBP.UMG_Common_Top_Character.UMG_Common_Character_Tab_PC then
        _SP.UIManager:RemoveSelfFocusObserverView(self.WidgetBP.HorizontalBox_85, UMG_CharacterShow_Main.WidgetBP.UMG_Common_Top_Character, UMG_CharacterShow_Main.WidgetBP.UMG_Common_Top_Character.UMG_Common_Character_Tab_PC)
      end
    end
  end
end

function c_UMG_CharacterIdentity_V2:Common_Out_OnAnimationEnd()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:UnRegisterContent(self)
  end
  c_UMG_CharacterIdentity_V2.Super.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_CharacterIdentity_V2:OnShowCharacterIdentity()
  self.WidgetBinding.Btn_Enhance_Visibility = UE.ESlateVisibility.Visible
  self.WidgetBinding.Motive_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Btn_Preview_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HorizontalBox_Tutorial_Visibility = UE.ESlateVisibility.Visible
  self.WidgetBinding.CharIdentity_AffinityEntry_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Btn_Tutorial_Visibility = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.DetectiveGuide_CharacterTutorial) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_CharacterGuideBook_Visibility = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterGuideBook) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Skin_Visibility = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterSkin) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_CharacterIdentity_V2:OnShowTmpCharacterIdentity()
  self.WidgetBinding.Btn_Enhance_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Motive_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Btn_Preview_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HorizontalBox_Tutorial_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CharIdentity_AffinityEntry_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Tutorial_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_CharacterGuideBook_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Skin_Visibility = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterSkin) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_CharacterIdentity_V2:OnShowPreviewCharacterIdentity()
  self.WidgetBinding.Btn_Enhance_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Motive_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Preview_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBP.Btn_Preview.Key_L:WBPSetText("<img id=\"Gamepad_FaceButton_Top\"/>")
  self.WidgetBinding.HorizontalBox_Tutorial_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CharIdentity_AffinityEntry_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_CharacterGuideBook_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Tutorial_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Btn_Skin_Visibility = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterSkin) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_CharacterIdentity_V2:InitPreviewBtnState()
  local bIsPreviewMaxLevel = self.ParentSubModule:GetIsPreviewMaxLevel()
  if bIsPreviewMaxLevel then
    self.WidgetBP.Btn_Preview:PlayAnimationTimeRange(self.WidgetBP.Btn_Preview.Switch, self.WidgetBP.Btn_Preview.Switch:GetEndTime() - 0.02, 1, 1, UE.EUMGSequencePlayMode.Forward)
  else
    self.WidgetBP.Btn_Preview:PlayAnimationTimeRange(self.WidgetBP.Btn_Preview.Switch, self.WidgetBP.Btn_Preview.Switch:GetEndTime() - 0.02, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_CharacterIdentity_V2:CheckTrainingFunctionVisibility()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  if not training_module:IsValidTrainingFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveSelect) then
    self.WidgetBinding.Motive_Visibility = UE.ESlateVisibility.Collapsed
  end
  if not training_module:IsValidTrainingFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.LevelUp) and not training_module:IsValidTrainingFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.LevelBreak) then
    self.WidgetBinding.Btn_Enhance_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_CharacterIdentity_V2:OnCurrentCharacterChanged(curCharacterData, beforeCharacterData)
  self.curCharacterData = curCharacterData
  self:PlayAnimation("Switch_In")
  self.WidgetBP.CharIdentity_Motive:PlayAnimation(self.WidgetBP.CharIdentity_Motive.Switch_In)
  self.WidgetBP.CharIdentity_AffinityEntry:PlayAnimation(self.WidgetBP.CharIdentity_AffinityEntry.Switch_In)
  self.WidgetBP.CharIdentity_Element:PlayAnimation(self.WidgetBP.CharIdentity_Element.Switch_In)
  if self.curCharacterData:IsPreviewData() then
    self:OnShowPreviewCharacterIdentity()
  elseif not self.curCharacterData:IsServerData() then
    self:OnShowTmpCharacterIdentity()
  else
    self:OnShowCharacterIdentity()
  end
  self:OnShowCharacterInfo()
  self:CheckTrainingFunctionVisibility()
end

function c_UMG_CharacterIdentity_V2:OnShowCharacterInfo()
  if not self.curCharacterData then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity_V2:OnShowCharacterInfo() curCharacterData is nil")
    return
  end
  self:OnShowCharacterMotive()
  self:OnShowCharacterLevel()
  self:OnShowCharacterRare()
  self:OnShowCharacterBreakLevel()
  self:OnShowCharacterAttribute()
  self:OnShowBattlePosition()
  local characterElement = self.ParentSubModule:OnGetElementData(self.curCharacterData.Element_Type)
  if not characterElement then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_V2:OnShowCharacterInfo() characterElement is nil")
    return
  end
  local elementIcon = characterElement.BigElementIcon
  local elementBG = characterElement.ElementBubble
  self.IconLoader:LoadIcon(elementIcon, self, self.OnLoadEleIcon, self.WidgetBP.CharIdentity_Element.Icon_Element)
  self.IconLoader:LoadIcon(elementBG, self, self.OnLoadIcon, self.WidgetBP.CharIdentity_Element.Icon_Element_Hover)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local CharacterNameTransID = training_module:GetCurrentCharacterNameTransID()
  local characterJobName = self.ParentSubModule:OnGetCharacterNameWithJop(self.curCharacterData.character_id)
  if not characterJobName then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_V2:OnShowCharacterInfo() characterJobName is nil")
    return
  end
  local bHasTranslated, TransContent = _SP.UIUtil.GetStaticNameMaskText(self.WidgetBP.CharIdentity_Element.Text_Name, CharacterNameTransID)
  if not bHasTranslated then
    local curCharacterJobName = training_module:GetCurrentCharacterName()
    if curCharacterJobName then
      self:SetWidgetLuaBindingValue("CharIdentity_Element_Text_Name_Text", curCharacterJobName)
    end
    local NameMaskInfo = {NameMaskTransID = nil}
    self.NameMaskCOntroller:SetNameMaskInfo(NameMaskInfo)
    self.WidgetBP.CharIdentity_Element.NameReveal:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.CharIdentity_Element.Text_Name:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.CharIdentity_Element.NameReveal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local NameMaskInfo = {
      Controller = self,
      NameMaskTransID = CharacterNameTransID,
      ControllerName = self.WidgetName,
      USPRichTextBlock = self.WidgetBP.CharIdentity_Element.Text_Name,
      ConfirmUnlockLuaObj = self,
      ConfirmUnlockCallback = self.PlayUnlockAnim
    }
    self.NameMaskCOntroller:SetNameMaskInfo(NameMaskInfo)
  end
  local characterIdentityData = self.ParentSubModule:OnGetIdentityData(self.curCharacterData.Identity_Type)
  if not characterIdentityData then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_V2:OnShowCharacterInfo() characterIdentityData is nil")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Text_CharacterType_Text", characterIdentityData.Name)
  if characterIdentityData.IconPath then
    self.IconLoader:LoadIcon(characterIdentityData.IconPath, self, self.OnLoadIcon, self.WidgetBP.CharIdentity_Element.Icon_Identity)
  end
  if nil ~= training_module.RedDotUI then
    if nil ~= self.canBreakRedDotRegisterId then
      training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self.canBreakRedDotRegisterId)
    end
    self.canBreakRedDotRegisterId = training_module.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Identity_CanBreak, self.WidgetBP.Btn_Enhance.UMG_Common_RedDot, self.curCharacterData.inst_id)
    for _, redDotRegisterId in pairs(self.skinEntryRedDotHandles) do
      training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(redDotRegisterId)
    end
    _SP.SPUtil.ResetTable(self.skinEntryRedDotHandles)
    if self.curCharacterData:IsServerData() then
      local skin_id_list = training_module.PlayerDetailData:GetCharacterSkinIDList(self.curCharacterData.inst_id)
      for _, skin_id in pairs(skin_id_list) do
        self.skinEntryRedDotHandles[#self.skinEntryRedDotHandles + 1] = training_module.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Identity_SkinEntry, self.WidgetBP.Btn_Skin.UMG_Common_RedDot, skin_id)
      end
    end
  end
  self:OnShowCharacterAffinity()
end

function c_UMG_CharacterIdentity_V2:PlayUnlockAnim()
  local args = {
    WidgetBP = self.WidgetBP.CharIdentity_Element,
    AnimationName = "Unlock_Txt_Move_in"
  }
  return self:PlayUserWidgetAnimation(args)
end

function c_UMG_CharacterIdentity_V2:OnShowCharacterAffinity()
  self.WidgetBinding.CharIdentity_AffinityEntry_Visibility = UE.ESlateVisibility.Collapsed
  if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.AffinityMainUI) or not _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.SystemFunctionController.Config.SystemFunctionType.AffinityMainUI) then
    return
  end
  local AffinitySM = self.ParentSubModule:GetOtherSubModule("Affinity")
  if not AffinitySM then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_V2:OnShowCharacterAffinity() AffinitySM is nil")
    return
  end
  local hasAffinity = not AffinitySM:IsAffinitySupported(self.curCharacterData.character_id)
  local isMainCharacter = self.curCharacterData:IsMainCharacter()
  if hasAffinity or isMainCharacter then
    _SP.Logger.Log("c_UMG_CharacterIdentity_V2:OnShowCharacterAffinity() hasAffinity is false or self.curCharacterData:IsMainCharacter() is true")
    return
  end
  local AffinitySystem = AffinitySM:GetAffinitySystem()
  if not AffinitySystem then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_V2:OnShowCharacterAffinity() AffinitySystem is nil")
    return
  end
  local characterAffinityData = AffinitySystem:GetAffinityData(self.curCharacterData.inst_id)
  if not characterAffinityData then
    _SP.Logger.Log("c_UMG_CharacterIdentity_V2:OnShowCharacterAffinity() characterAffinityData is nil")
    return
  end
  self.WidgetBinding.CharIdentity_AffinityEntry_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local MaxIndex = characterAffinityData.bMaxLevel and 0 or 1
  self.WidgetBinding.CharIdentity_AffinityEntry_SW_Deco_ActiveWidgetIndex = MaxIndex
  local Level = characterAffinityData.Level or 1
  self.WidgetBinding.CharIdentity_AffinityEntry_Text_AffinityProgress_Text = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. Level
end

function c_UMG_CharacterIdentity_V2:OnShowCharacterLevel()
  local level = self.curCharacterData.level or 1
  local LevelText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134)
  local CurLevelText = level
  if not self.curCharacterData.inst_id then
    self.WidgetBinding.Text_CharLevel_Text = CurLevelText
    self.WidgetBinding.Text_CharMaxLevel_Text = "/" .. level
    self.WidgetBinding.ProgressBar_Exp_Percent = 1
    return
  end
  local maxLevel = self.PlayerDetailDataModule:GetCharacterMaxLevel(self.curCharacterData.inst_id)
  local curCharacterMaxLevel = self.PlayerDetailDataModule:GetCharacterCurrentMaxLevel(self.curCharacterData.inst_id)
  if self.ParentSubModule:GetIsPreviewMaxLevel() and self.curCharacterData:IsPreviewData() then
    level = maxLevel
    curCharacterMaxLevel = maxLevel
    CurLevelText = level
  end
  if level == maxLevel then
    self.WidgetBinding.Btn_Enhance_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.ProgressBar_Exp_Percent = 1
  elseif level == curCharacterMaxLevel then
    self.isLevelUp = false
    self:SetWidgetLuaBindingLocalizedText("Btn_Enhance_WBPText", 1010900017)
  else
    self.isLevelUp = true
    self:SetWidgetLuaBindingLocalizedText("Btn_Enhance_WBPText", 1010900015)
  end
  self.WidgetBinding.Text_CharLevel_Text = CurLevelText
  self.WidgetBinding.Text_CharMaxLevel_Text = "/" .. curCharacterMaxLevel
  local curExp = self.curCharacterData.exp or 0
  local curMaxExp = self.PlayerDetailDataModule:GetCharacterMaxExp(self.curCharacterData.inst_id)
  if curMaxExp <= 0 then
    self.WidgetBinding.ProgressBar_Exp_Percent = 1
    return
  end
  self.WidgetBinding.ProgressBar_Exp_Percent = curExp / curMaxExp
end

function c_UMG_CharacterIdentity_V2:OnShowCharacterBreakLevel()
  if not self.WidgetBP.UniFallView_StarList then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_V2:OnShowCharacterBreakLevel() self.WidgetBP.UniFallView_StarList is nil")
    return
  end
  local breakMax = 0
  if self.curCharacterData.inst_id then
    breakMax = self.PlayerDetailDataModule:GetCharacterMaxBreakLevel(self.curCharacterData.inst_id)
  else
    breakMax = self.PlayerDetailDataModule:GetCharacterMaxBreakLevelFromTable(self.curCharacterData.character_id)
  end
  if not breakMax or breakMax <= 0 then
    _SP.Logger.LogError("c_UMG_Character_Personality:OnShowCharacterBreakLevel() breakMax is nil")
    return
  end
  if not self.breakMax then
    self.breakMax = breakMax
    if self.bindBreak then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindBreak)
      self.bindBreak = nil
    end
    self.bindBreak = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_StarList.BP_OnEntryInitialized, self, self.OnEntryStarInitialized)
    self.WidgetBP.UniFallView_StarList:BP_SetListItems(breakMax)
  elseif self.breakMax == breakMax then
    self.WidgetBP.UniFallView_StarList:ResetAllItems()
  else
    self.WidgetBP.UniFallView_StarList:BP_ResetItems(breakMax)
    self.breakMax = breakMax
  end
end

function c_UMG_CharacterIdentity_V2:OnEntryStarInitialized(DeleID, i, Widget)
  i = i + 1
  if not Widget then
    _SP.Logger.LogError(":OnEntryStarInitialized() widget is nil")
    return
  end
  Widget:StopAllAnimations()
  local breakLevel = self.curCharacterData.break_level or 1
  if self.ParentSubModule:GetIsPreviewMaxLevel() and self.curCharacterData:IsPreviewData() then
    if self.curCharacterData.inst_id then
      breakLevel = self.PlayerDetailDataModule:GetCharacterMaxBreakLevel(self.curCharacterData.inst_id)
    else
      breakLevel = self.PlayerDetailDataModule:GetCharacterMaxBreakLevelFromTable(self.curCharacterData.character_id)
    end
  end
  if i <= breakLevel then
    Widget.Grey:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Grey:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bright:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_CharacterIdentity_V2:OnShowCharacterRare()
  local CharacterRare = self.curCharacterData.Rare_Type or _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple
  if self.WidgetBP.CharIdentity_Element and self.WidgetBP.CharIdentity_Element.UniFallView_Star then
    self.WidgetBP.CharIdentity_Element.UniFallView_Star:BP_SetListItems(CharacterRare)
  end
end

function c_UMG_CharacterIdentity_V2:OnShowCharacterMotive()
  if self.curCharacterData.motive_uniq_id and 0 ~= self.curCharacterData.motive_uniq_id then
    self.WidgetBinding.CharIdentity_Motive_SW_Motive_ActiveWidgetIndex = 1
    self.WidgetBinding.CharIdentity_Motive_SW_State_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CharIdentity_Motive_UniFallView_Star_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local motiveData = self.PlayerDetailDataModule:GetMotiveData(self.curCharacterData.motive_uniq_id)
    if not motiveData then
      _SP.Logger.LogError("c_UMG_CharacterIdentity_V2:OnShowCharacterMotive() motiveData is nil")
      return
    end
    local motiveIconPath = self.PlayerDetailDataModule:GetMotiveIconPath(self.curCharacterData.motive_uniq_id)
    self.IconLoader:LoadIcon(motiveIconPath, self, self.OnLoadIcon, self.WidgetBP.CharIdentity_Motive.Icon_Motive)
    local motiveRare = motiveData.Rare
    local IdentityInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, motiveData.Identity)
    if not IdentityInfo or not IdentityInfo.Name then
      _SP.Logger.LogError("c_UMG_CharacterIdentity_V2:OnShowCharacterMotive() IdentityInfo is nil")
      return
    end
    local SWIndex = motiveData.Identity ~= self.curCharacterData.Identity_Type and 1 or 0
    self.WidgetBinding.CharIdentity_Motive_SW_State_ActiveWidgetIndex = SWIndex
    self:SetWidgetLuaBindingLocalizedText("CharIdentity_Motive_Text_Identity_NotSatisfied_Text", IdentityInfo.Name)
    self:SetWidgetLuaBindingLocalizedText("CharIdentity_Motive_Text_Identity_Satisfied_Text", IdentityInfo.Name)
    local IconPath = IdentityInfo.IconPath
    if IconPath then
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.CharIdentity_Motive.Icon_Identity)
    end
    if self.bindMotiveRare then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.bindMotiveRare)
      self.bindMotiveRare = nil
    end
    self.bindMotiveRare = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.CharIdentity_Motive.UniFallView_Star.BP_OnEntryInitialized, self, self.OnEntryMotiveRareInitialized)
    self.WidgetBP.CharIdentity_Motive.UniFallView_Star:BP_SetListItems(motiveRare)
    local isShowExtraBreak = motiveData:IsBreakSkinClaimed() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    self.WidgetBP.CharIdentity_Motive.Img_CornerTag:SetVisibility(isShowExtraBreak)
  else
    self.WidgetBinding.CharIdentity_Motive_SW_Motive_ActiveWidgetIndex = 0
    self.WidgetBinding.CharIdentity_Motive_SW_State_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CharIdentity_Motive_UniFallView_Star_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_CharacterIdentity_V2:OnLoadEleIcon(Image, WidgetBind)
  if Image and WidgetBind then
    local material = WidgetBind:GetDynamicMaterial()
    if material then
      material:SetTextureParameterValue("BaseColorTexture", Image)
    end
  end
end

function c_UMG_CharacterIdentity_V2:OnLoadIcon(Image, WidgetBind)
  if Image and WidgetBind then
    WidgetBind:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterIdentity_V2:OnEntryMotiveRareInitialized(DeleID, i, Widget)
  if Widget then
    Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_CharacterIdentity_V2:OnShowCharacterAttribute()
  self.CharacterAttributeData = self.PlayerDetailDataModule:GetCharacterShowAttributes(self.curCharacterData.inst_id)
  if self.curCharacterData:IsPreviewData() then
    self.CharacterAttributeData = self.PlayerDetailDataModule:GetCharacterShowAttributesAtLevel(self.curCharacterData.inst_id, self.ParentSubModule:GetIsPreviewMaxLevel() and self.PlayerDetailDataModule:GetCharacterMaxLevel(self.curCharacterData.inst_id) or 1)
  else
    self.CharacterAttributeData = self.PlayerDetailDataModule:GetCharacterShowAttributes(self.curCharacterData.inst_id)
  end
  if self.CharacterAttributeData and #self.CharacterAttributeData > 0 and self.WidgetBP.CharIdentity_AttrList and self.WidgetBP.CharIdentity_AttrList.UniFallView_Attr then
    if self.BindAttr then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.BindAttr)
      self.BindAttr = nil
    end
    self.BindAttr = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.CharIdentity_AttrList.UniFallView_Attr.BP_OnEntryInitialized, self, self.OnEntryAttributeInitialized)
    self.WidgetBP.CharIdentity_AttrList.UniFallView_Attr:BP_SetListItems(5)
  end
end

function c_UMG_CharacterIdentity_V2:OnEntryAttributeInitialized(DeleID, i, Widget)
  i = i + 1
  local AttributeData = self.CharacterAttributeData[i]
  local isNumber = tonumber(AttributeData.Value)
  local Value = ""
  if isNumber then
    Value = AttributeData.Value
  else
    Value = AttributeData.Value:match("^(%-?%d+%.%d)") .. "%"
  end
  if Widget and AttributeData then
    Widget.Text_Attribute:SetText(AttributeData.ShowName)
    Widget.Text_AttributeValue:SetText(Value)
    self.IconLoader:LoadIcon(AttributeData:GetIconPath(), self, self.OnLoadAttrIcon, Widget)
  end
end

function c_UMG_CharacterIdentity_V2:OnLoadAttrIcon(Image, Widget)
  if Widget and Image then
    Widget.Image_AttributeIcon:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterIdentity_V2:OnShowBattlePosition()
  local C_CharacterBattlePositionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterBattlePositionTable)
  if self.PlayerDetailDataModule ~= nil and nil ~= self.curCharacterData and nil ~= C_CharacterBattlePositionTable then
    local battle_position_list = self.PlayerDetailDataModule:GetCharacterBattlePositionFromTable(self.curCharacterData.character_id)
    if nil ~= battle_position_list then
      local battle_position_count = #battle_position_list
      local SWIndex = battle_position_count > 1 and 1 or 0
      self.WidgetBinding.CharIdentity_BattlePosition_SW_Number_ActiveWidgetIndex = SWIndex
      if 1 == SWIndex then
        local config1 = C_CharacterBattlePositionTable[battle_position_list[1]]
        local config2 = C_CharacterBattlePositionTable[battle_position_list[2]]
        if nil == config1 or nil == config2 then
          _SP.Logger.LogWarn("c_UMG_CharacterIdentity_V2:OnShowBattlePosition: C_CharacterBattlePositionTable row not found by ID = %s", tostring(battle_position_list[1]))
          return
        end
        self.IconLoader:LoadIcon(config1.IconPath, self, self.OnBattlePositionIconLoaded, 2)
        self.IconLoader:LoadIcon(config2.IconPath, self, self.OnBattlePositionIconLoaded, 3)
        self:SetWidgetLuaBindingLocalizedText("CharIdentity_BattlePosition_Text_Attribute_2_Text", config1.Name)
        self:SetWidgetLuaBindingLocalizedText("CharIdentity_BattlePosition_Text_Attribute_3_Text", config2.Name)
      else
        local config = C_CharacterBattlePositionTable[battle_position_list[1]]
        if nil == config then
          _SP.Logger.LogWarn("c_UMG_CharacterIdentity_V2:OnShowBattlePosition: C_CharacterBattlePositionTable row not found by ID = %s", 1)
          return
        end
        self.IconLoader:LoadIcon(config.IconPath, self, self.OnBattlePositionIconLoaded, 1)
        self:SetWidgetLuaBindingLocalizedText("CharIdentity_BattlePosition_Text_Attribute_1_Text", config.Name)
      end
    end
  end
end

function c_UMG_CharacterIdentity_V2:OnBattlePositionIconLoaded(Image, Index)
  local Widget = self.WidgetBP.CharIdentity_BattlePosition[string.format("Icon_Attribute_%d", Index)]
  if Widget and Image then
    Widget:SetBrushFromTexture(Image)
  end
end

function c_UMG_CharacterIdentity_V2:BindEvent_Btn_Enhance_ButtonClickedEvent()
  local trainingFunction = self.isLevelUp and _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.LevelUp or _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.LevelBreak
  self:SwitchFunction(trainingFunction)
end

function c_UMG_CharacterIdentity_V2:BindEvent_Btn_Preview_Btn_ClickArea_OnClicked()
  local bIsPreviewMaxLevel = self.ParentSubModule:GetIsPreviewMaxLevel()
  self.ParentSubModule:SetIsPreviewMaxLevel(not bIsPreviewMaxLevel)
  if self.ParentSubModule:GetIsPreviewMaxLevel() then
    self.WidgetBP.Btn_Preview:PlayAnimation(self.WidgetBP.Btn_Preview.Switch)
  else
    self.WidgetBP.Btn_Preview:PlayAnimationReverse(self.WidgetBP.Btn_Preview.Switch)
  end
  self:OnShowCharacterLevel()
  self:OnShowCharacterBreakLevel()
  self:OnShowCharacterAttribute()
end

function c_UMG_CharacterIdentity_V2:BindEvent_CharIdentity_Element_Btn_Click_OnClicked()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:GetViewModel():OpenWidget("UMG_CharacterShow_Profile")
  local Widget = training_module:GetViewModel():GetWidgetLuaObject("UMG_CharacterShow_Profile")
  if Widget then
    Widget:OnShowIndex(2)
  end
end

function c_UMG_CharacterIdentity_V2:BindEvent_CharIdentity_BattlePosition_Btn_Click_OnClicked()
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:GetViewModel():OpenWidget("UMG_CharacterShow_Profile")
  local Widget = training_module:GetViewModel():GetWidgetLuaObject("UMG_CharacterShow_Profile")
  if Widget then
    Widget:OnShowIndex(1)
  end
end

function c_UMG_CharacterIdentity_V2:BindEvent_CharIdentity_AttrList_Btn_Click_OnClicked()
  local training_module = self:GetTrainingModule()
  local ActiveParams = {
    DisplayEntry = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry.CharacterTotal,
    UID = self.curCharacterData.inst_id,
    TID = self.curCharacterData.character_id,
    IsFull = 1,
    RequestDetails = true,
    CharacterTrainingMode = nil ~= training_module and training_module:GetCurrentTrainingMode() or nil
  }
  local Reason = "Character"
  local character_data = self:GetCurrentCharacterData()
  if nil ~= character_data then
    if character_data:IsPreviewData() then
      Reason = "PreviewCharacter"
      local level = 1
      if self.ParentSubModule:GetIsPreviewMaxLevel() then
        level = self.PlayerDetailDataModule:GetCharacterMaxLevel(self.curCharacterData.inst_id)
      end
      ActiveParams.BriefDataMap = self.PlayerDetailDataModule:GetCharacterAttributesAtLevel(self.curCharacterData.character_id, level)
      ActiveParams.RequestDetails = false
    elseif character_data:IsTempData() then
      Reason = "TempCharacter"
    end
  end
  _SP.SystemFunctionController:SwitchGroupByUserOperation("OutsideAttributeDisplayList", ActiveParams, Reason)
end

function c_UMG_CharacterIdentity_V2:BindEvent_CharIdentity_ViewSkill_Btn_Click_OnClicked()
  self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.SkillDetails)
end

function c_UMG_CharacterIdentity_V2:BindEvent_CharIdentity_Motive_Btn_Click_OnClicked()
  if not self.curCharacterData:IsServerData() then
    self:GetTrainingModule():ShowToastWidgetByID(1000100047)
    return
  end
  self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveSelect)
end

function c_UMG_CharacterIdentity_V2:BindEvent_Btn_Tutorial_Btn_ClickArea_OnClicked()
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(1010610014)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  local CharacterClientConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, self.curCharacterData.character_id)
  if CharacterClientConfig then
    local Name = CharacterClientConfig.Name
    if Name then
      args.content = _SP.LocalizeUtil.FormatText(tips, _SP.MultiLanguageManager:GetLanguageTransData(Name))
      args.isNotShowClose = true
      
      function args.confirmCallBack()
        self.ParentSubModule:OpenCharacterTutorial()
      end
      
      function args.cancelCallBack()
      end
      
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):OnOpenDialog(args)
    end
  end
end

function c_UMG_CharacterIdentity_V2:BindEvent_Btn_ViewPortrait_Btn_ClickArea_OnClicked()
  self.ParentSubModule:OpenCharacterViewPortrait()
end

function c_UMG_CharacterIdentity_V2:BindEvent_CharIdentity_AffinityEntry_Btn_ClickArea_OnClicked()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("AffinityMainUI", {
    CharacterUID = self.curCharacterData.inst_id
  }, "CharacterParams")
end

function c_UMG_CharacterIdentity_V2:BindEvent_Btn_CharacterGuideBook_Btn_ClickArea_OnClicked()
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterGuideBook", {
    CharacterID = self.curCharacterData.character_id,
    TabIndex = 1
  })
end

function c_UMG_CharacterIdentity_V2:BindEvent_Btn_Skin_Btn_ClickArea_OnClicked()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:ReportCharacterTraining("Click", "Character_Skin", "Character_Skin")
  end
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CharacterSkin", {
    CharacterID = self.curCharacterData.character_id,
    CharacterInstID = self.curCharacterData.inst_id
  })
end

function c_UMG_CharacterIdentity_V2:SetIdentityObserver()
  local CharacterTrainingModule = self:GetOtherSubModule("CharacterTraining")
  if CharacterTrainingModule then
    local CharacterTrainingModel = CharacterTrainingModule:GetViewModel()
    if CharacterTrainingModel then
      local CharacterShowController = CharacterTrainingModel:GetWidgetLuaObject("UMG_CharacterShow_Main")
      if CharacterShowController then
        self.CharacterShowWidget = CharacterShowController.WidgetBP
        if self.CharacterShowWidget and self.CharacterShowWidget.UMG_CharacterShow_Tab then
          _SP.UIManager:AddSelfFocusObserverView(self.CharacterShowWidget.UMG_CharacterShow_Tab, self.WidgetBP, self.WidgetBP.CharIdentity_Motive, self.WidgetBP.CharIdentity_BattlePosition, self.WidgetBP.CharIdentity_AttrList)
        end
      end
    end
  end
end

function c_UMG_CharacterIdentity_V2:DestoryIdentityObserver()
  if self.CharacterShowWidget and self.CharacterShowWidget.UMG_CharacterShow_Tab then
    _SP.UIManager:RemoveSelfFocusObserverView(self.CharacterShowWidget.UMG_CharacterShow_Tab, self.WidgetBP, self.WidgetBP.CharIdentity_Motive, self.WidgetBP.CharIdentity_BattlePosition, self.WidgetBP.CharIdentity_AttrList)
  end
end

return c_UMG_CharacterIdentity_V2
