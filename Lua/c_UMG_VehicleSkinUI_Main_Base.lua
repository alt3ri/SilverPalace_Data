local c_UMG_VehicleSkinUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_VehicleSkinUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_VehicleSkinUI_Deailt_Panel_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_VehicleSkinUI_Deailt_Panel_Equipped_Text_Equipped_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_Text_Deailt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Hide_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Show_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_VehicleSkinUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_VehicleSkinUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_VehicleSkinUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_VehicleSkinUI_Main_Base:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main_Base:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Equip_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_VehicleSkinUI_Main_Base:BindEvent_Btn_Show_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main_Base:BindEvent_Btn_Show_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_VehicleSkinUI_Main_Base:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main_Base:BindEvent_UMG_VehicleSkinUI_Deailt_Panel_Btn_Jump_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_VehicleSkinUI_Main_Base:BindEvent_UniFallView_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main_Base:BindEvent_UniFallView_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_VehicleSkinUI_Main_Base:BindEvent_Btn_Hide_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_VehicleSkinUI_Main_Base:BindEvent_Btn_Hide_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_VehicleSkinUI_Main_Base
