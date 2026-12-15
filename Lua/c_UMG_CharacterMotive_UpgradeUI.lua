local c_UMG_CharacterMotive_UpgradeUI = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")
local LoadMotiveWidgetName = {
  Slot_Enhance = "UMG_CharacterMotive_Enhance",
  Slot_Asscend = "UMG_CharacterMotive_Ascend",
  Slot_SpecialTraining = "UMG_CharacterMotive_SpecialTraining",
  Slot_EmpathyLink = "UMG_CharacterMotive_EmpathyLink"
}
local MotiveCultivationStage = {
  LevelUp = 1,
  Break = 2,
  ExtraBreak = 3,
  Complete = 4,
  Invalid = 5
}

function c_UMG_CharacterMotive_UpgradeUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Slot_EmpathyLink_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Asscend_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Enhance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharMotive_Card_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharrMotive_TabList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Panel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.TrainingModule = self.ParentSubModule:GetTrainingModule()
  self.Popup = self:GetOtherSubModule("Popup")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.UMG_Common_Top = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if self.UMG_Common_Top then
    self.UMG_Common_Top:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  end
  self.CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if not self.CurrencyController then
    _SP.Logger.LogError("c_UMG_CharacterMotive_UpgradeUI:OnInitialize CurrencyController is nil")
  end
  self.bindTabClick = {}
end

function c_UMG_CharacterMotive_UpgradeUI:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.CurrencyController = nil
  self.UMG_Common_Top = nil
end

function c_UMG_CharacterMotive_UpgradeUI:OnCurrentFunctionChanged(training_func_current, training_func_before, params)
  if nil == params then
    return
  end
  self.ParentSubModule:OnSetCurMotiveUID(params)
end

function c_UMG_CharacterMotive_UpgradeUI:OnShow()
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900085)
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.MultiLanguageManager:GetLanguageTransData(1010900085)
  self.curTab = 1
  self:OnAddWidget()
  self:OnShowTitle()
  self:OnShowMotiveUpgrade()
  self:OnShowMotiveCard()
  self:OnShowChangeMotiveUpgrade()
  self:OnSetListVis(false, true)
end

function c_UMG_CharacterMotive_UpgradeUI:OnShowTitle()
  local training_func_cfg = self.TrainingModule:GetCurrentTrainingFuncConfig()
  if nil == training_func_cfg then
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
    return
  end
  if nil ~= training_func_cfg.Title then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", training_func_cfg.Title)
  else
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_UpgradeUI:OnShowTitle: Title not found in C_CharacterTrainingFuncTable at row with ID = %s", tostring(training_func_cfg.ID))
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", "")
  end
end

function c_UMG_CharacterMotive_UpgradeUI:_OnTitleIconLoaded(icon_texture)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture", icon_texture)
end

function c_UMG_CharacterMotive_UpgradeUI:OnAddWidget()
  for k, v in pairs(LoadMotiveWidgetName) do
    local controller = self.ViewModel:GetWidgetLuaObject(v)
    if controller then
      _SP.UIUtil.AddChildToPanel(self.WidgetBP[k], self.WidgetBP, self.ControllerID, controller.WidgetBP, controller.ControllerID)
      self:SetWidgetLuaBindingValue(k .. "_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  local PropListController = self.TrainingModule.ViewModel:GetWidgetLuaObject("UMG_CharacterShow_PropList")
  if PropListController then
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_List, self.WidgetBP, self.ControllerID, PropListController.WidgetBP, PropListController.ControllerID)
    self.WidgetBinding.Slot_List_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  self:OnShowCurrencyWidget()
  local UMG_CharacterMotive_Enhance = self.ViewModel:GetWidgetBlueprintObject("UMG_CharacterMotive_Enhance")
  _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.Slot_List, UMG_CharacterMotive_Enhance.Btn_Deepen)
end

function c_UMG_CharacterMotive_UpgradeUI:OnShowCurrencyWidget()
  self.CurrencyController:SetFeatureKey(nil)
  self.CurrencyController:SetTag_SPNamedSlot_Custom1(nil)
  local CurrencyInfoList = {
    [1] = {
      ItemID = _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
    }
  }
  self.CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_CharacterMotive_UpgradeUI:OnShowMotiveUpgrade()
  self.MotiveUID = self.ParentSubModule:OnGetCurMotiveUID()
  if not self.MotiveUID then
    _SP.Logger.LogWarn(" c_UMG_CharacterMotive_UpgradeUI:OnShowMotiveUpgrade() MotiveUID is nil")
    return
  end
  if 1 == self.curTab then
    local curCultivationStage = self.PlayerDetailDataModule:GetMotiveCultivationStage(self.MotiveUID)
    if MotiveCultivationStage[curCultivationStage] == MotiveCultivationStage.Break then
      local AsscenLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Ascend")
      if AsscenLuaObject then
        self.ViewModel:OpenWidget("UMG_CharacterMotive_Ascend")
        AsscenLuaObject:OnShowMotiveInfo()
        AsscenLuaObject:PlayAnimation("Switch_In")
        _SP.UIManager:SwitchFocus(AsscenLuaObject.WidgetBP)
      end
      self.ViewModel:CloseWidget("UMG_CharacterMotive_SpecialTraining")
    elseif MotiveCultivationStage[curCultivationStage] == MotiveCultivationStage.LevelUp or MotiveCultivationStage[curCultivationStage] == MotiveCultivationStage.Complete then
      local EnhanceLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Enhance")
      if EnhanceLuaObject then
        self.ViewModel:OpenWidget("UMG_CharacterMotive_Enhance")
        EnhanceLuaObject:OnShowMotiveInfo()
        EnhanceLuaObject:PlayAnimation("Switch_In")
        _SP.UIManager:SwitchFocus(EnhanceLuaObject.WidgetBP)
      end
      if self.BindMotiveLvUp then
        self.ParentSubModule:UnRegisterMotiveLvVisChangedDelegate(self.BindMotiveLvUp)
        self.BindMotiveLvUp = nil
      end
      self.BindMotiveLvUp = self.ParentSubModule:RegisterMotiveLvVisChangedDelegate(self, self.OnSetListVis)
      self.ViewModel:CloseWidget("UMG_CharacterMotive_Ascend")
      self.ViewModel:CloseWidget("UMG_CharacterMotive_SpecialTraining")
    elseif MotiveCultivationStage[curCultivationStage] == MotiveCultivationStage.ExtraBreak then
      local ExtraBreakLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_SpecialTraining")
      if ExtraBreakLuaObject then
        self.ViewModel:OpenWidget("UMG_CharacterMotive_SpecialTraining")
        ExtraBreakLuaObject:OnShowMotiveInfo()
        ExtraBreakLuaObject:PlayAnimation("Switch_In")
        _SP.UIManager:SwitchFocus(ExtraBreakLuaObject.WidgetBP)
      end
      self.ViewModel:CloseWidget("UMG_CharacterMotive_Ascend")
    end
    self.ViewModel:CloseWidget("UMG_CharacterMotive_EmpathyLink")
  else
    local EmpathyLinkLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_EmpathyLink")
    if EmpathyLinkLuaObject then
      self.ViewModel:OpenWidget("UMG_CharacterMotive_EmpathyLink")
      EmpathyLinkLuaObject:OnShowMotiveInfo()
      EmpathyLinkLuaObject:PlayAnimation("Switch_In")
      _SP.UIManager:SwitchFocus(EmpathyLinkLuaObject.WidgetBP)
    end
    if self.BindMotiveRefine then
      self.ParentSubModule:UnRegisterMotiveRefineListVisChangedDelegate(self.BindMotiveRefine)
      self.BindMotiveRefine = nil
    end
    self.BindMotiveRefine = self.ParentSubModule:RegisterMotiveRefineListVisChangedDelegate(self, self.OnSetListVis)
    self.ViewModel:CloseWidget("UMG_CharacterMotive_Enhance")
    self.ViewModel:CloseWidget("UMG_CharacterMotive_Ascend")
    self.ViewModel:CloseWidget("UMG_CharacterMotive_SpecialTraining")
  end
  local tab_config = self.ParentSubModule.SubModuleConfig.MotiveUpgradeTabConfig
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", _SP.MultiLanguageManager:GetLanguageTransData(tab_config[self.curTab].LocalizationKey))
end

function c_UMG_CharacterMotive_UpgradeUI:OnChangeMotiveCard(MotiveUID)
  if self.MotiveCard then
    self.MotiveCard:OnMotiveSkinChanged(MotiveUID, true)
  end
end

function c_UMG_CharacterMotive_UpgradeUI:GetNavigationCustomDefaultFocus()
  if 1 == self.curTab then
    local curCultivationStage = self.PlayerDetailDataModule:GetMotiveCultivationStage(self.MotiveUID)
    if MotiveCultivationStage[curCultivationStage] == MotiveCultivationStage.Break then
      return self.ViewModel:GetWidgetBlueprintObject("UMG_CharacterMotive_Ascend")
    elseif MotiveCultivationStage[curCultivationStage] == MotiveCultivationStage.LevelUp then
      return self.ViewModel:GetWidgetBlueprintObject("UMG_CharacterMotive_Enhance")
    elseif MotiveCultivationStage[curCultivationStage] == MotiveCultivationStage.ExtraBreak then
      return self.ViewModel:GetWidgetBlueprintObject("UMG_CharacterMotive_SpecialTraining")
    end
  else
    return self.ViewModel:GetWidgetBlueprintObject("UMG_CharacterMotive_EmpathyLink")
  end
  return nil
end

function c_UMG_CharacterMotive_UpgradeUI:OnShowMotiveCard()
  local curMotiveID = self.ParentSubModule:OnGetCurMotiveUID()
  if not self.MotiveCard then
    self.MotiveCard = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.MotiveCardClass).New(self.ParentSubModule, self.WidgetBP.CharMotive_Card, true)
  end
  self.MotiveCard:SetMotiveUID(curMotiveID)
  self.WidgetBP.CharMotive_Card.Btn_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_CharacterMotive_UpgradeUI:OnShowChangeMotiveUpgrade()
  self.TabList = self.WidgetBP.CharrMotive_TabList.UniFallView_CraftTab
  local tab_config = self.ParentSubModule.SubModuleConfig.MotiveUpgradeTabConfig
  self.TabList:BP_SetListItems(#tab_config)
  self.bindTapInit = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.TabList.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
end

function c_UMG_CharacterMotive_UpgradeUI:OnTabEntryInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if not Widget then
    return
  end
  local tab_config = self.ParentSubModule.SubModuleConfig.MotiveUpgradeTabConfig
  local tab_info = tab_config[Index]
  if not tab_info then
    return
  end
  Widget.Text_Tab:SetText(_SP.MultiLanguageManager:GetLanguageTransData(tab_info.LocalizationKey))
  self.IconLoader:LoadIcon(tab_info.IconPath, self, self.OnLoadTabIcon, Widget.Icon_Tab)
  Widget:WBPSetSelect(Index == self.curTab)
  if self.bindTabClick[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindTabClick[Index])
  end
  self.bindTabClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTabClicked, Index, Widget)
end

function c_UMG_CharacterMotive_UpgradeUI:OnLoadTabIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_CharacterMotive_UpgradeUI:OnTabClicked(DeleID, Index, Widget)
  if not Widget then
    return
  end
  if self.curTab == Index then
    return
  end
  local lastWidget = self.TabList:GetEntryWidgetFromItem(self.curTab - 1)
  if lastWidget then
    lastWidget:WBPSetSelect(false)
  end
  Widget:WBPSetSelect(true)
  self.curTab = Index
  self:OnShowMotiveUpgrade()
  self.ParentSubModule:ClearAutoMotiveLVItemList()
  self.ParentSubModule:ClearAutoMotiveRefineItemList()
end

function c_UMG_CharacterMotive_UpgradeUI:OnSetListVis(ShowList, IsInit)
  if false == ShowList then
    self.TrainingModule.ViewModel:CloseWidget("UMG_CharacterShow_PropList")
    self.WidgetBinding.CharMotive_Card_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.CharMotive_Card:PlayAnimation(IsInit and self.WidgetBP.CharMotive_Card.Common_In or self.WidgetBP.CharMotive_Card.Switch_In)
    self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CharrMotive_TabList_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    _SP.UIManager:SwitchFocus(self:GetNavigationCustomDefaultFocus())
  else
    self.TrainingModule.ViewModel:OpenWidget("UMG_CharacterShow_PropList")
    self.WidgetBinding.CharMotive_Card_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.CharrMotive_TabList_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_CharacterMotive_UpgradeUI:PlayCardAnimation(Type)
  if 1 == Type then
    self.WidgetBP.CharMotive_Card:PlayAnimation(self.WidgetBP.CharMotive_Card.Card_Up)
  elseif 2 == Type then
    self.WidgetBP.CharMotive_Card:PlayAnimation(self.WidgetBP.CharMotive_Card.Card_StarUp)
  elseif 3 == Type then
    self.WidgetBP.CharMotive_Card:PlayAnimation(self.WidgetBP.CharMotive_Card.Card_Ascension)
  end
end

function c_UMG_CharacterMotive_UpgradeUI:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnExitKeyEvent()
end

function c_UMG_CharacterMotive_UpgradeUI:OnExitKeyExecute()
  self.bExitFromKey = true
  self:OnExitKeyEvent()
  return true
end

function c_UMG_CharacterMotive_UpgradeUI:OnExitKeyEvent()
  local PropListController = self.TrainingModule.ViewModel:GetWidgetLuaObject("UMG_CharacterShow_PropList")
  if nil ~= PropListController and PropListController.bIsShow then
    self.WidgetBinding.CharMotive_Card_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.CharMotive_Card:PlayAnimation(self.WidgetBP.CharMotive_Card.Switch_In)
    self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.CharrMotive_TabList_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    local training_module = self:GetTrainingModule()
    if nil ~= training_module then
      if training_module:GetCurrentTrainingMode() ~= _SP.DataManager.DataEnumTypeConfig.CharacterTrainingMode.Motive then
        training_module:SwitchLastFunction(_SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.MotiveSelect)
      else
        training_module:TryExitSystem()
      end
    end
  end
end

function c_UMG_CharacterMotive_UpgradeUI:OnHidden()
  for _, v in pairs(self.bindTabClick) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.bindTabClick = {}
  if self.bindTapInit then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindTapInit)
    self.bindTapInit = nil
  end
  if self.MotiveCard then
    self.MotiveCard:OnDestroy()
    self.MotiveCard = nil
  end
  if self.BindMotiveLvUp then
    self.ParentSubModule:UnRegisterMotiveLvVisChangedDelegate(self.BindMotiveLvUp)
    self.BindMotiveLvUp = nil
  end
  if self.BindMotiveRefine then
    self.ParentSubModule:UnRegisterMotiveRefineListVisChangedDelegate(self.BindMotiveRefine)
    self.BindMotiveRefine = nil
  end
  for k, v in pairs(LoadMotiveWidgetName) do
    self.WidgetBP[k]:ClearChildren()
  end
end

return c_UMG_CharacterMotive_UpgradeUI
