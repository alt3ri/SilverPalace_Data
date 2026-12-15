local c_UMG_GachaUI_ResultShow_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GachaUI_ResultShow_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MoviePlayerPanel_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_Quality_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_Start_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultShow_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GachaUI_ResultShow_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultShow_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GachaUI_ResultShow_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultShow_Base:OnShow Please override this function on Controller")
end

function c_UMG_GachaUI_ResultShow_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultShow_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GachaUI_ResultShow_Base:BindEvent_Btn_Skip_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_GachaUI_ResultShow_Base:BindEvent_Btn_Skip_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_GachaUI_ResultShow_Base
