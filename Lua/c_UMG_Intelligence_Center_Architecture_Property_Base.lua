local c_UMG_Intelligence_Center_Architecture_Property_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Architecture_Property_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_RS_Show_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Show_Text_Property_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Item_Require_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Item_Price_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Item_Price_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Show_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_Item_Require_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Go_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_Property_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Architecture_Property_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_Property_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Architecture_Property_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_Property_Base:OnShow Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Architecture_Property_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_Property_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Architecture_Property_Base:BindEvent_Btn_Go_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Architecture_Property_Base:BindEvent_Btn_Go_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Intelligence_Center_Architecture_Property_Base
