local c_UMG_RealtySystem_Popup_Settlement_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Popup_Settlement_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_BattleResults_Title_Victory_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_CollectPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Popup_Settlement_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Popup_Settlement_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_Popup_Settlement_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_Popup_Settlement_Base:BindEvent_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement_Base:BindEvent_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_Popup_Settlement_Base:BindEvent_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement_Base:BindEvent_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_RealtySystem_Popup_Settlement_Base
