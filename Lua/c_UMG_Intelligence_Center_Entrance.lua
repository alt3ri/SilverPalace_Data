local c_UMG_Intelligence_Center_Entrance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Entrance:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Level_Txt_Level_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Level_Txt_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SecuritiesFraud_Btn_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Universal_Thing_Entrance_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Relationship_Web_Entrance_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Traveling_Salon_Entrance_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SecuritiesFraud_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.SysEntranceUI = self:GetSubModuleSystem("SysEntranceUI")
  self.Data_Module = self:GetOtherSubModule("IntelCenter")
  self.Handle_UpdateCurLv = self.Data_Module:RegisterIntelUpgradeRspDelegate(self, self.UpdateCurLv)
  self:InitTrans()
  self.CurrencyController = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  self._gameplay_entry_red_dot_register_id = self.ParentSubModule.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.IntelCenter_GameplayEntry_Tab, self.WidgetBP.Universal_Thing_Entrance.UMG_Common_RedDot)
  self._level_up_red_dot_register_id = self.ParentSubModule.RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.IntelCenter_Main_CanLevelUp, self.WidgetBP.UMG_Level.UMG_Common_RedDot)
  self:SetWidgetLuaBindingValue("SecuritiesFraud_Btn_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Intelligence_Center_Entrance:OnUnInitialize()
  if self.Handle_UpdateCurLv then
    self.Data_Module:UnRegisterIntelUpgradeRspDelegate(self.Handle_UpdateCurLv)
  end
  self.CurrencyController = nil
  if nil ~= self._gameplay_entry_red_dot_register_id then
    self.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self._gameplay_entry_red_dot_register_id)
    self._gameplay_entry_red_dot_register_id = nil
  end
  if nil ~= self._level_up_red_dot_register_id then
    self.ParentSubModule.RedDotUI:UnRegisterRedDotWidgetByRegisterID(self._level_up_red_dot_register_id)
    self._level_up_red_dot_register_id = nil
  end
end

function c_UMG_Intelligence_Center_Entrance:OnShow()
  local AnimName = self.SysEntranceUI.bIsFirstOpen and "First_In" or "Normal_In"
  self:PlayAnimation(AnimName)
  self.CurrencyController:SetFeatureKey("IntelligenceCenter")
  self.CurrencyController:SetCurrencyInfoList({
    {
      ItemID = self.Data_Module:GetStaminaRestoreItemID(),
      bShowAddButton = false,
      LuaObject = self,
      ButtonCallback = self.OnClickCurrency
    }
  })
  self:UpdateCurLv()
end

function c_UMG_Intelligence_Center_Entrance:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1890000053)
  self:SetWidgetLuaBindingLocalizedText("UMG_Level_Txt_Level_Title_Text", 1890000063)
  self:SetWidgetLuaBindingLocalizedText("Universal_Thing_Entrance_Txt_Name_Text", 1890000055)
  self:SetWidgetLuaBindingLocalizedText("Relationship_Web_Entrance_Txt_Name_Text", 1890000060)
  self:SetWidgetLuaBindingLocalizedText("Traveling_Salon_Entrance_Txt_Name_Text", 1010100017)
end

function c_UMG_Intelligence_Center_Entrance:Common_In_OnAnimationEnd()
  self.Super.Super.Common_In_OnAnimationEnd(self)
  self.WidgetBP.Universal_Thing_Entrance:PlayAnimation(self.WidgetBP.Universal_Thing_Entrance.Item_Loop, 0, 0)
  self.WidgetBP.Relationship_Web_Entrance:PlayAnimation(self.WidgetBP.Relationship_Web_Entrance.Item_Loop, 0, 0)
  self.WidgetBP.Traveling_Salon_Entrance:PlayAnimation(self.WidgetBP.Traveling_Salon_Entrance.Item_Loop, 0, 0)
end

function c_UMG_Intelligence_Center_Entrance:UpdateCurLv()
  local LvNum = self.Data_Module:GetIntelLevel()
  local IsMaxLevel = self.Data_Module:IsMaxLevel()
  local CurrentExp = self.Data_Module:GetCurrentExp()
  local UpgradeRequiredExp = self.Data_Module:GetUpgradeRequiredExp()
  local CanUpgrade = not IsMaxLevel and UpgradeRequiredExp > 0 and CurrentExp >= UpgradeRequiredExp
  local LvStr = CanUpgrade and "UP" or "LV." .. tostring(LvNum)
  self:SetWidgetLuaBindingValue("UMG_Level_Txt_Level_Text", LvStr)
  local ExpPercent = 1
  if not IsMaxLevel and UpgradeRequiredExp > 0 then
    ExpPercent = CurrentExp / UpgradeRequiredExp
  end
  self.WidgetBP.UMG_Level.Cp_Upgrade:SetVisibility(CanUpgrade and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local CDBarMaterial = self.WidgetBP.UMG_Level.Img_CDBar:GetDynamicMaterial()
  if CDBarMaterial then
    CDBarMaterial:SetScalarParameterValue("Percent", ExpPercent)
  end
end

function c_UMG_Intelligence_Center_Entrance:OnClickCurrency(args)
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
    StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.IntelCenter
  }, "StaminaExchangeUI")
end

function c_UMG_Intelligence_Center_Entrance:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.Log("c_UMG_Intelligence_Center_Entrance:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent")
  self.SysEntranceUI:TryExitSystem()
end

function c_UMG_Intelligence_Center_Entrance:BindEvent_UMG_Level_Btn_Level_OnClicked()
  _SP.Logger.Log("c_UMG_Intelligence_Center_Entrance:BindEvent_UMG_Level_Btn_Level_OnClicked")
  local Re = self.Data_Module:Req_IntelUpgrade()
  if not Re then
    self.ViewModel:OpenWidget("UMG_Intelligence_Center_Reward_Preview")
  end
end

function c_UMG_Intelligence_Center_Entrance:BindEvent_Universal_Thing_Entrance_Btn_Entrance_OnClicked()
  _SP.Logger.Log("c_UMG_Intelligence_Center_Entrance:BindEvent_Universal_Thing_Entrance_Btn_Entrance_OnClicked")
  self.SysEntranceUI:EnterGameMainUI()
end

function c_UMG_Intelligence_Center_Entrance:BindEvent_Relationship_Web_Entrance_Btn_Entrance_OnClicked()
  _SP.Logger.Log("c_UMG_Intelligence_Center_Entrance:BindEvent_Relationship_Web_Entrance_Btn_Entrance_OnClicked")
  self.SysEntranceUI:EnterIntelShopUI()
end

function c_UMG_Intelligence_Center_Entrance:BindEvent_Traveling_Salon_Entrance_Btn_Entrance_OnClicked()
  _SP.Logger.Log("c_UMG_Intelligence_Center_Entrance:BindEvent_Traveling_Salon_Entrance_Btn_Entrance_OnClicked")
  self.SysEntranceUI:EnterIntelRealtyUI()
end

return c_UMG_Intelligence_Center_Entrance
