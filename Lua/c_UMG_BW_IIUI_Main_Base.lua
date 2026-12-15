local c_UMG_BW_IIUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TopButtonList_HorizontalBox_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_Btn_Close_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TopButtonList_RichText_Visibility_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TopButtonList_RichText_Skip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TopButtonList_RichText_Visibility_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BW_IIUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BW_IIUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_BW_IIUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BW_IIUI_Main_Base:BindEvent_TopButtonList_Button_Skip_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Main_Base:BindEvent_TopButtonList_Button_Skip_OnClicked Please override this function on Controller")
end

function c_UMG_BW_IIUI_Main_Base:BindEvent_TopButtonList_Button_ShowUI_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Main_Base:BindEvent_TopButtonList_Button_ShowUI_OnClicked Please override this function on Controller")
end

function c_UMG_BW_IIUI_Main_Base:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_IIUI_Main_Base:BindEvent_TopButtonList_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BW_IIUI_Main_Base
