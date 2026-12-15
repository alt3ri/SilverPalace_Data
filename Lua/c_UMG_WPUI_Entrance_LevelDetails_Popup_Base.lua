local c_UMG_WPUI_Entrance_LevelDetails_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_LevelDetails_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ItemInfo_Text_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_LevelDetails_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_LevelDetails_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_LevelDetails_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_LevelDetails_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_LevelDetails_Popup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_LevelDetails_Popup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_WPUI_Entrance_LevelDetails_Popup_Base
