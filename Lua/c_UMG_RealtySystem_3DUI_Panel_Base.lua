local c_UMG_RealtySystem_3DUI_Panel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_3DUI_Panel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_RS_3DUI_Reward_Open_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Open_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Purchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Conditions_Text_Conditions_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_MouseTooltip_Text_Purchase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_MouseTooltip_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RS_3DUI_Price_Text_PriceHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Require_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Require_Text_Require_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Earnings_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_EnhanceAttr_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_EnhanceAttr_Text_EnhanceAttr_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Reward_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NotPurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_BasicInfo_Text_Property_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_BasicInfo_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Reward_Open_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Earnings_Open_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Conditions_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Purchased_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Earnings_Text_Earnings_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Earnings_Open_Text_Earnings_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_BasicInfo_PrimaryEstate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_BasicInfo_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Earnings_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Price_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Earnings_Open_Text_YieldPerUnit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_MouseTooltip_Text_Purchase_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_3DUI_MouseTooltip_Mouse_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_BasicInfo_SW_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_CornerTag_Size_Text_Size_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CornerTag_Size_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Cohabitant_Text_Cohabitant_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Cohabitant_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Cohabitant_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_StewardSkills_Text_StewardSkills_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StewardSkills_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StewardSkills_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Requirement_Text_RequirementTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Requirement_Text_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Requirement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Cohabitant_1_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_Cohabitant_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_StewardSkills_1_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StewardSkills_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_Cohabitant_1_Text_Cohabitant_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StewardSkills_1_Text_StewardSkills_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StaffInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_3DUI_StaffInfo_Text_StaffInfo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_3DUI_StaffInfo_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_3DUI_Panel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_3DUI_Panel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_3DUI_Panel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_3DUI_Panel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_3DUI_Panel_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_3DUI_Panel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_3DUI_Panel_Base:OnHidden Please override this function on Controller")
end

return c_UMG_RealtySystem_3DUI_Panel_Base
