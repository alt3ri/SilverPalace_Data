local c_UMG_VehicleUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_VehicleUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Tab_Primary_Moblie_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Primary_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TalentTree_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Left_Shadow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Right_Shadow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_VehicleUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_VehicleUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_VehicleUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_VehicleUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_VehicleUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_VehicleUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_VehicleUI_Main_Base:OnHidden Please override this function on Controller")
end

return c_UMG_VehicleUI_Main_Base
