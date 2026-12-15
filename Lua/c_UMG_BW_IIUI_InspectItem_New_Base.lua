local c_UMG_BW_IIUI_InspectItem_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_InspectItem_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Toast_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Toast_RichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TopButtonList_HorizontalBox_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_RichText_Visibility_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Fininsh_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TopButtonList_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_Btn_Close_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Fininsh_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_RichText_Skip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TopButtonList_RichText_Visibility_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_InspectItem_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BW_IIUI_InspectItem_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_InspectItem_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BW_IIUI_InspectItem_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_InspectItem_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_BW_IIUI_InspectItem_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_InspectItem_New_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BW_IIUI_InspectItem_New_Base:BindEvent_TopButtonList_Button_ShowUI_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_InspectItem_New_Base:BindEvent_TopButtonList_Button_ShowUI_OnClicked Please override this function on Controller")
end

function c_UMG_BW_IIUI_InspectItem_New_Base:BindEvent_Btn_Fininsh_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_InspectItem_New_Base:BindEvent_Btn_Fininsh_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BW_IIUI_InspectItem_New_Base:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_InspectItem_New_Base:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BW_IIUI_InspectItem_New_Base
