local c_UMG_GachaUI_Bg_LimitCharacter_Common_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GachaUI_Bg_LimitCharacter_Common_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_GachaUI_Title_Common_Text_TagName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Title_Common_Text_TagName_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_GachaUI_Title_Common_Text_PoolName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Title_Common_UMG_Common_Countdown_Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Title_Common_Text_PoolDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameBoard_01_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MoviePlayerPanel_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameBoard_01_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameBoard_01_Txt_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameBoard_01_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NameBoard_01_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NameBoard_01_Img_ElementIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MustObtain_Item_Txt_MustObtain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_MustObtain_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_LimitCharacter_Common_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GachaUI_Bg_LimitCharacter_Common_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_LimitCharacter_Common_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GachaUI_Bg_LimitCharacter_Common_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_LimitCharacter_Common_Base:OnShow Please override this function on Controller")
end

function c_UMG_GachaUI_Bg_LimitCharacter_Common_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_LimitCharacter_Common_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GachaUI_Bg_LimitCharacter_Common_Base:BindEvent_UMG_GachaUI_Title_Common_Btn_Preview_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_GachaUI_Bg_LimitCharacter_Common_Base:BindEvent_UMG_GachaUI_Title_Common_Btn_Preview_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_GachaUI_Bg_LimitCharacter_Common_Base
