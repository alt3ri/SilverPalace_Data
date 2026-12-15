local c_UMG_GachaUI_Ceremony_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GachaUI_Ceremony_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Ceremony_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Prompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Prompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_Prompt_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_GachaUI_Ceremony_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GachaUI_Ceremony_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GachaUI_Ceremony_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GachaUI_Ceremony_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GachaUI_Ceremony_Base:OnShow Please override this function on Controller")
end

function c_UMG_GachaUI_Ceremony_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GachaUI_Ceremony_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GachaUI_Ceremony_Base:BindEvent_Btn_Ceremony_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GachaUI_Ceremony_Base:BindEvent_Btn_Ceremony_OnClicked Please override this function on Controller")
end

return c_UMG_GachaUI_Ceremony_Base
