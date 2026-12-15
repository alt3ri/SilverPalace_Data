local c_UMG_CompendiumUI_Gossip_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CompendiumUI_Gossip_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_Explain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_InfoState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Remove_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Track_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Gossip_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CompendiumUI_Gossip_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Gossip_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CompendiumUI_Gossip_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Gossip_Base:OnShow Please override this function on Controller")
end

function c_UMG_CompendiumUI_Gossip_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Gossip_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CompendiumUI_Gossip_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Gossip_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CompendiumUI_Gossip_Base
