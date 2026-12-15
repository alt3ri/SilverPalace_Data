local c_UMG_CharacterIdentity_UpgradeUI = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingControllerBase")
local LoadWidgetName = {
  Slot_Enhance = "UMG_CharacterIdentity_Enhance",
  Slot_Ascend = "UMG_CharacterIdentity_Ascend"
}

function c_UMG_CharacterIdentity_UpgradeUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_Enhance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Ascend_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.UMG_Common_Top = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if self.UMG_Common_Top then
    self.UMG_Common_Top:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  end
  self.CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if not self.CurrencyController then
    _SP.Logger.LogError("c_UMG_CharacterIdentity_UpgradeUI:OnInitialize CurrencyController is nil")
  end
end

function c_UMG_CharacterIdentity_UpgradeUI:OnUnInitialize()
  self.CurrencyController = nil
  self.UMG_Common_Top = nil
end

function c_UMG_CharacterIdentity_UpgradeUI:OnShow()
  self:ReportCharacterLevelUp(true)
  self:AddWidget()
  self:OnShowLevelOrBreak()
end

function c_UMG_CharacterIdentity_UpgradeUI:AddWidget()
  for k, v in pairs(LoadWidgetName) do
    local LoadWidgetBP = self.ViewModel:GetWidgetLuaObject(v)
    if LoadWidgetBP then
      _SP.UIUtil.AddChildToPanel(self.WidgetBP[k], self.WidgetBP, self.ControllerID, LoadWidgetBP.WidgetBP, LoadWidgetBP.ControllerID)
    end
  end
  self:OnShowCurrencyWidget()
end

function c_UMG_CharacterIdentity_UpgradeUI:OnShowCurrencyWidget()
  self.CurrencyController:SetFeatureKey(nil)
  self.CurrencyController:SetTag_SPNamedSlot_Custom1(nil)
  local CurrencyInfoList = {
    [1] = {
      ItemID = _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
    }
  }
  self.CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_CharacterIdentity_UpgradeUI:OnShowLevelOrBreak()
  local curInstID = self:GetCurrentCharacterInstID()
  local curLevel = self.PlayerDetailDataModule:GetCharacterLevel(curInstID)
  local fiMaxLevel = self.PlayerDetailDataModule:GetCharacterMaxLevel(curInstID)
  if curLevel == fiMaxLevel then
    return
  end
  local IsNeedBreak = self.PlayerDetailDataModule:IsCharacterNeedBreak(curInstID)
  local training_module = self:GetTrainingModule()
  if nil ~= training_module then
    local training_func_cfg = training_module:GetTrainingFuncConfig(IsNeedBreak and _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.LevelBreak or _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.LevelUp)
    if nil ~= training_func_cfg and nil ~= training_func_cfg.Title then
      self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", training_func_cfg.Title)
    end
  end
  if IsNeedBreak then
    self.WidgetBinding.Slot_Ascend_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Slot_Enhance_Visibility = UE.ESlateVisibility.Collapsed
    local Break = self.ViewModel:GetWidgetLuaObject(LoadWidgetName.Slot_Ascend)
    if Break then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, false)
      self.ViewModel:OpenWidget(LoadWidgetName.Slot_Ascend)
      Break:ShowCharacterBreak()
    end
  else
    self.WidgetBinding.Slot_Ascend_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Slot_Enhance_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local LevelUp = self.ViewModel:GetWidgetLuaObject(LoadWidgetName.Slot_Enhance)
    if LevelUp then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
      self.ViewModel:OpenWidget(LoadWidgetName.Slot_Enhance)
      LevelUp:ShowCharacterLevelUp()
    end
  end
end

function c_UMG_CharacterIdentity_UpgradeUI:OnHidden()
  self:ReportCharacterLevelUp(false)
end

function c_UMG_CharacterIdentity_UpgradeUI:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnExitKeyExecute(false)
end

function c_UMG_CharacterIdentity_UpgradeUI:ReportCharacterLevelUp(is_enter)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    return
  end
  training_module:ReportCharacterTraining("Click", "Character", is_enter and "Character_Enter" or "Character_Leave")
end

return c_UMG_CharacterIdentity_UpgradeUI
