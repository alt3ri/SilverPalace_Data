local c_UMG_CharacterMotive = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")

function c_UMG_CharacterMotive:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharMotive_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyMotive_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyMotive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ButtonChangeText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShowWeapon = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deepen_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HasMotive = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharMotive_Card_WidgetSwitcher_WeaponState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharMotive_Card_Icon_Motive_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharMotive_Card_Text_MotiveName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharMotive_Card_Text_CharacterName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ViewPortrait_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Switch_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ViewPortrait_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharMotive_Info_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Deepen_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ViewPortrait_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_SwitchCard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_SwitchCard_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TrainingModule = self.ParentSubModule:GetTrainingModule()
  self.curCharacterData = {}
  self:SetMotiveObserver()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Switch, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Deepen, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.CharMotive_Info, 2, false)
end

function c_UMG_CharacterMotive:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:DestoryMotiveObserver()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:UnRegisterContent(self, true)
  end
  if nil ~= training_module and nil ~= training_module.RedDotUI and nil ~= self.canWearRedDotRegisterId then
    training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self.canWearRedDotRegisterId)
  end
end

function c_UMG_CharacterMotive:OnShow()
  if not self.TrainingModule then
    _SP.Logger.LogWarn("c_UMG_CharacterIdentity:OnShow() training_module is nil")
    return
  end
  self.TrainingModule:RegisterContent(self)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("UMGNoMotiveText", 1010900019)
  if self._training_func_before == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveSelect or self._training_func_before == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveLevelUp or self._training_func_before == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveLevelBreak then
    self:PlayAnimation("Start_In")
    self.WidgetBP.CharMotive_Info:StopAllAnimations()
    self.WidgetBP.CharMotive_Info:PlayAnimation(self.WidgetBP.CharMotive_Info.Start_In)
  else
    self:PlayAnimation("Delay_In")
    self.WidgetBP.CharMotive_Info:PlayAnimation(self.WidgetBP.CharMotive_Info.Delay_In)
  end
  self.WidgetBP.HorizontalBox_235:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.curCharacterData = self.TrainingModule:GetCurrentCharacterData()
  if not self.curCharacterData or 0 == _SP.SPUtil.CountTableNum(self.curCharacterData) then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive:OnShow() GetCurrentCharacterData is nil")
    return
  end
  self:OnShowTempCharacter(true)
  self.MotiveInfo = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.MotiveInfoClass).New(self.ParentSubModule, self.WidgetBP.CharMotive_Info)
  self.MotiveCard = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.MotiveCardClass).New(self.ParentSubModule, self.WidgetBP.CharMotive_Card)
  self:OnShowMotive()
  self:SetWidgetLuaBindingLocalizedText("Btn_ViewPortrait_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_Switch_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_Deepen_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("CharMotive_Info_UMG_InputPrompt_Txt_Key_Text", 1000001026)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_SwitchCard_WBPText", 1000001009)
end

function c_UMG_CharacterMotive:OnCurrentCharacterChanged(curCharacterData, beforeCharacterData)
  self.curCharacterData = {}
  self.curCharacterData = curCharacterData
  self:OnShowTempCharacter()
  self:OnShowMotive()
  self:PlayAnimation("Switch_In")
  if self.WidgetBP.CharMotive_Info:IsAnimationPlaying(self.WidgetBP.CharMotive_Info.Start_In) then
    self.WidgetBP.CharMotive_Info:StopAnimation(self.WidgetBP.CharMotive_Info.Start_In)
  end
  if self.WidgetBP.CharMotive_Info:IsAnimationPlaying(self.WidgetBP.CharMotive_Info.Delay_In) then
    self.WidgetBP.CharMotive_Info:StopAnimation(self.WidgetBP.CharMotive_Info.Delay_In)
  end
  self.WidgetBP.CharMotive_Info:PlayAnimation(self.WidgetBP.CharMotive_Info.Switch_In)
end

function c_UMG_CharacterMotive:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
  if training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Motive then
    self._training_func_before = training_func_before
  end
end

function c_UMG_CharacterMotive:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
  self._training_func_before = nil
end

function c_UMG_CharacterMotive:OnShowTempCharacter(IsFromOnShow)
  if self.curCharacterData:IsServerData() then
    self.WidgetBinding.Btn_ViewPortrait_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.HorizontalBox_Btn_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.CharMotive_Card.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
    local motiveUID = self.curCharacterData.motive_uniq_id
    if motiveUID and 0 ~= motiveUID then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, false, false, false, false, true)
    else
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, false, false, false, true)
    end
  else
    self.WidgetBinding.Btn_ViewPortrait_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.CharMotive_Card.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
    self.WidgetBinding.Btn_ViewPortrait_Text_Info_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900122)
    self.WidgetBinding.HorizontalBox_Btn_Visibility = UE.ESlateVisibility.Collapsed
    local motiveUID = self.curCharacterData.motive_uniq_id
    if motiveUID and 0 ~= motiveUID then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 3, false, false, false, false, true)
    else
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false, false, false, true)
    end
  end
end

function c_UMG_CharacterMotive:OnShowMotive()
  local motiveUID = self.curCharacterData.motive_uniq_id
  if motiveUID and 0 ~= motiveUID then
    self.WidgetBinding.CharMotive_Info_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.EmptyMotive_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMGNoMotiveVis = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.BtnView_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.HasMotive = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CharMotive_Card_WidgetSwitcher_WeaponState_ActiveWidgetIndex = 1
    self.WidgetBinding.ButtonChangeText = _SP.MultiLanguageManager:GetLanguageTransData(1010900016)
    local motiveData = self.PlayerDetailDataModule:GetMotiveData(motiveUID)
    if motiveData then
      local hasExtraBreak = motiveData:IsBreakSkinClaimed()
      local isShowSwitch = hasExtraBreak and motiveData.Rare ~= _SP.DataManager.DataEnumTypeConfig.ItemRare.Blue and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
      self.WidgetBP.HorizontalBox_235:SetVisibility(isShowSwitch)
    end
    self.ParentSubModule:OnSetCurMotiveUID(motiveUID)
    self.MotiveInfo:SetMotiveUID(motiveUID)
    self.MotiveCard:SetMotiveUID(motiveUID)
    self:OnShowButtonState()
  else
    self.MotiveCard:SetMotiveUID()
    self.WidgetBinding.CharMotive_Info_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.EmptyMotive_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.UMGNoMotiveVis = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.BtnView_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.HasMotive = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CharMotive_Card_WidgetSwitcher_WeaponState_ActiveWidgetIndex = 0
    self.WidgetBinding.EmptyMotive_TextBlock_NoItemTips_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900019)
    self.WidgetBinding.ButtonChangeText = _SP.MultiLanguageManager:GetLanguageTransData(1010900010)
  end
  local training_module = self:GetTrainingModule()
  if nil ~= training_module and nil ~= training_module.RedDotUI then
    if nil ~= self.canWearRedDotRegisterId then
      training_module.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self.canWearRedDotRegisterId)
    end
    self.canWearRedDotRegisterId = training_module.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Character_Motive_CanWear, self.WidgetBP.Btn_Switch.UMG_Common_RedDot, self.curCharacterData.inst_id)
  end
end

function c_UMG_CharacterMotive:OnShowButtonState()
  local motiveUID = self.curCharacterData.motive_uniq_id
  local motiveLevel = self.PlayerDetailDataModule:GetMotiveLevel(motiveUID)
  local curMotiveMaxLevel = self.PlayerDetailDataModule:GetMotiveCurrentMaxLevel(motiveUID)
  local maxLevel = self.PlayerDetailDataModule:GetMotiveMaxLevel(motiveUID)
  local needBreak = motiveLevel == curMotiveMaxLevel and motiveLevel < maxLevel
  local buttonDeepText = needBreak and 1010900079 or 1010900018
  self.WidgetBinding.Btn_Deepen_WBPText = _SP.MultiLanguageManager:GetLanguageTransData(buttonDeepText)
end

function c_UMG_CharacterMotive:OnHidden()
  if self.MotiveInfo then
    self.MotiveInfo:OnDestroy()
    self.MotiveInfo = nil
  end
  if self.MotiveCard then
    self.MotiveCard:OnDestroy()
    self.MotiveCard = nil
  end
end

function c_UMG_CharacterMotive:Common_Out_OnAnimationEnd()
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    training_module:UnRegisterContent(self)
  end
  c_UMG_CharacterMotive.Super.Super.Common_Out_OnAnimationEnd(self)
end

function c_UMG_CharacterMotive:BindEvent_Btn_Switch_ButtonClickedEvent()
  local isSwitchFunction = self.TrainingModule:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveSelect)
  if not isSwitchFunction then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive:BindEvent_Btn_Switch_ButtonClickedEvent Can't SwitchFunction MotiveSelect")
  end
end

function c_UMG_CharacterMotive:BindEvent_Btn_Deepen_ButtonClickedEvent()
  local isSwitchFunction = self:SwitchFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveLevelUp, self.curCharacterData.motive_uniq_id)
  if not isSwitchFunction then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive:BindEvent_Btn_Deepen_ButtonClickedEvent Can't SwitchFunction MotiveLevelUp")
  end
end

function c_UMG_CharacterMotive:BindEvent_BtnView_ButtonClickedEvent()
  self.ViewModel:OpenWidget("UMG_CharacterMotive_ShowCard")
end

function c_UMG_CharacterMotive:BindEvent_Btn_ViewPortrait_ButtonClickedEvent()
  self.ViewModel:OpenWidget("UMG_CharacterMotive_ShowCard")
end

function c_UMG_CharacterMotive:BindEvent_Btn_SwitchCard_Btn_Click_OnClicked()
  local MotiveData = self.PlayerDetailDataModule:GetMotiveData(self.curCharacterData.motive_uniq_id)
  if not MotiveData then
    _SP.Logger.LogError("c_UMG_CharacterMotive:BindEvent_Btn_SwitchCard_Btn_Click_OnClicked(): MotiveData is nil")
    return
  end
  local isSkin = MotiveData:IsSkinApplying()
  local skinID = isSkin and 0 or self.ParentSubModule:OnGetMotiveSkinID(MotiveData.ID)
  self.ParentSubModule:EnterChangeSkinFlow(self, self.curCharacterData.motive_uniq_id, skinID)
end

function c_UMG_CharacterMotive:PlayChangeMotiveCardAnim(MotiveID)
  self.MotiveCard:OnMotiveSkinChanged(MotiveID, false)
end

function c_UMG_CharacterMotive:SetMotiveObserver()
  local CharacterTrainingModule = self:GetOtherSubModule("CharacterTraining")
  if CharacterTrainingModule then
    local CharacterTrainingModel = CharacterTrainingModule:GetViewModel()
    if CharacterTrainingModel then
      local CharacterShowController = CharacterTrainingModel:GetWidgetLuaObject("UMG_CharacterShow_Main")
      if CharacterShowController then
        self.CharacterShowWidget = CharacterShowController.WidgetBP
        if self.CharacterShowWidget and self.CharacterShowWidget.UMG_CharacterShow_Tab then
          _SP.UIManager:AddSelfFocusObserverView(self.CharacterShowWidget.UMG_CharacterShow_Tab, self.WidgetBP.Btn_Switch, self.WidgetBP.Btn_Deepen, self.WidgetBP.UMG_InputPrompt, self.WidgetBP.CharMotive_Info)
        end
      end
    end
  end
end

function c_UMG_CharacterMotive:DestoryMotiveObserver()
  if self.CharacterShowWidget and self.CharacterShowWidget.UMG_CharacterShow_Tab then
    _SP.UIManager:RemoveSelfFocusObserverView(self.CharacterShowWidget.UMG_CharacterShow_Tab, self.WidgetBP.Btn_Switch, self.WidgetBP.Btn_Deepen, self.WidgetBP.UMG_InputPrompt, self.WidgetBP.CharMotive_Info)
  end
end

return c_UMG_CharacterMotive
