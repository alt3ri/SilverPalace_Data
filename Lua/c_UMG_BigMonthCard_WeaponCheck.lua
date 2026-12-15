local c_UMG_BigMonthCard_WeaponCheck = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local MotiveIconListControllerPath = "Module/CommonSubModule/SubModule_BigMonthCardUI/Controller/lt_BigMonthCard_MotiveIconList"

function c_UMG_BigMonthCard_WeaponCheck:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Preview_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ViewPortrait_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharMotive_Info_CharShow_EquipState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Preview_Txt_Title_R_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ViewPortrait_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self:GetSubModuleSystem("System")
  self.OnSwitchMotiveDeleID = self.UISystem:RegisterSwitchMotiveDelegate(self, self.OnSwitchMotive)
end

function c_UMG_BigMonthCard_WeaponCheck:OnUnInitialize()
  if self.OnSwitchMotiveDeleID then
    self.UISystem:UnRegisterSwitchMotiveDelegate(self.OnSwitchMotiveDeleID)
    self.OnSwitchMotiveDeleID = nil
  end
end

function c_UMG_BigMonthCard_WeaponCheck:OnShow()
  self.UISystem:TrackDataReport_BigMonthCard_ExtraReward()
  self:InitBaseState()
  self:CreateMotiveControllers()
  self:CreateMotiveIconListHandle()
  if self.MotiveIconListHandle then
    self.MotiveIconListHandle:UpdateDefaultState()
    self.MotiveIconListHandle:RefreshMotiveIconList()
  end
  local DefaultMotiveID = self.UISystem:GetDefaultMotiveID()
  if DefaultMotiveID and self.MotiveIconListHandle then
    local DefaultMotiveIndex = self.UISystem:GetCheckMotiveIconIndex(DefaultMotiveID)
    self.MotiveIconListHandle:OnMotiveIconClicked(_, DefaultMotiveIndex, true)
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.Switch_In)
end

function c_UMG_BigMonthCard_WeaponCheck:OnHidden()
  self:ClearMotiveIconListHandle()
end

function c_UMG_BigMonthCard_WeaponCheck:OnSwitchMotive(MotiveID)
  self.WidgetBP.CharMotive_Info:PlayAnimation(self.WidgetBP.CharMotive_Info.Switch_In)
  self:UpdateContent()
end

function c_UMG_BigMonthCard_WeaponCheck:InitBaseState()
  self:InitTransText()
  self:SetWidgetLuaBindingValue("CharMotive_Info_CharShow_EquipState_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BigMonthCard_WeaponCheck:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("Btn_Preview_Txt_Title_Text", 1010900120)
  self:SetWidgetLuaBindingLocalizedText("Btn_Preview_Txt_Title_R_Text", 1010900121)
  self:SetWidgetLuaBindingLocalizedText("Btn_ViewPortrait_Text_Info_Text", 1010900122)
  self:SetWidgetLuaBindingLocalizedText("Btn_Preview_Key_L_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_ViewPortrait_Key_Console_WBPText", 1000001003)
end

function c_UMG_BigMonthCard_WeaponCheck:UpdateContent()
  if not self.UISystem then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck UpdateContent UISystem is nil")
    return
  end
  local MotiveID = self.UISystem:GetCurrCheckMotiveID()
  if not MotiveID or MotiveID <= 0 then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck UpdateContent MotiveID is invalid!")
    return
  end
  local Level, Refine
  local bPreviewMaxLevel = self.UISystem:GetIsPreviewMaxLevel()
  if bPreviewMaxLevel then
    Level = self.UISystem:GetMotiveMaxLevelByTableID(MotiveID)
    Refine = self.UISystem:GetMotiveMaxRefineByTableID(MotiveID)
  end
  if self.MotiveInfoController then
    self.MotiveInfoController:SetMotiveTableID(MotiveID, Level, Refine, bPreviewMaxLevel)
  end
  if self.MotiveCardController then
    self.MotiveCardController:SetMotiveTableID(MotiveID, Level, Refine, bPreviewMaxLevel)
  end
end

function c_UMG_BigMonthCard_WeaponCheck:ClearMotiveIconListHandle()
  if self.MotiveIconListHandle then
    self.MotiveIconListHandle:OnDestruct()
    self.MotiveIconListHandle = nil
  end
end

function c_UMG_BigMonthCard_WeaponCheck:CreateMotiveIconListHandle()
  self:ClearMotiveIconListHandle()
  local UMG_BigMonthCard = self.ViewModel:GetWidgetBlueprintObject("UMG_BigMonthCard")
  if UMG_BigMonthCard then
    self.MotiveIconListHandle = _SP.MakeClass(MotiveIconListControllerPath).New(self.ViewModel, self, UMG_BigMonthCard.UMG_Common_Tab_Character_Mobile)
  end
end

function c_UMG_BigMonthCard_WeaponCheck:GetBoundSubController(Widget, ControllerName)
  if nil == Widget then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck:GetBoundSubController Widget is nil, ControllerName: %s", tostring(ControllerName))
    return nil
  end
  local Controller = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  if nil == Controller then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck:GetBoundSubController %s is not bound on this Widget", tostring(ControllerName))
  end
  return Controller
end

function c_UMG_BigMonthCard_WeaponCheck:CreateMotiveControllers()
  self.MotiveInfoController = self:GetBoundSubController(self.WidgetBP.CharMotive_Info, "UMG_CharacterMotive_Info")
  self.MotiveCardController = self:GetBoundSubController(self.WidgetBP.CharMotive_Card, "UMG_CharacterMotive_Card")
end

function c_UMG_BigMonthCard_WeaponCheck:BindEvent_Btn_Preview_Btn_ClickArea_OnClicked()
  if not self.UISystem then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck BindEvent_Btn_Preview_Btn_ClickArea_OnClicked UISystem is nil")
    return
  end
  local bPreviewMaxLevel = not self.UISystem:GetIsPreviewMaxLevel()
  self.UISystem:SetIsPreviewMaxLevel(bPreviewMaxLevel)
  self.WidgetBP.Btn_Preview:PlayAnimation(self.WidgetBP.Btn_Preview.Switch, 0, 1, bPreviewMaxLevel and UE.EUMGSequencePlayMode.Forward or UE.EUMGSequencePlayMode.Reverse)
  self:OnSwitchMotive()
end

function c_UMG_BigMonthCard_WeaponCheck:BindEvent_Btn_ViewPortrait_ButtonClickedEvent()
  self.ViewModel:OpenWidget("UMG_CharacterMotive_BigMonthCardShowCard")
end

return c_UMG_BigMonthCard_WeaponCheck
