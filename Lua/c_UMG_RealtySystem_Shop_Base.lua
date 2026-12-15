local c_UMG_RealtySystem_Shop_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Shop_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Currency_Cell_Btn_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Currency_Cell_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_ShopBtn_Icon_Currency_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_RS_ShopBtn_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_ShopBtn_Text_Currency_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_RS_ShopBtn_Img_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_ShopBtn_Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Currency_Cell_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Shop_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Shop_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_Shop_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_Common_Currency_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_Common_Currency_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_RS_ShopBtn_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_RS_ShopBtn_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_RS_ShopBtn_Btn_Click_OnPressed()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_RS_ShopBtn_Btn_Click_OnPressed Please override this function on Controller")
end

function c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_RS_ShopBtn_Btn_Click_OnReleased()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Base:BindEvent_UMG_RS_ShopBtn_Btn_Click_OnReleased Please override this function on Controller")
end

return c_UMG_RealtySystem_Shop_Base
