local c_UMG_SpecialTop_SkipUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SpecialTop_SkipUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Skip_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skip_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_SpecialTop_SkipUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SpecialTop_SkipUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SpecialTop_SkipUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SpecialTop_SkipUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SpecialTop_SkipUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_SpecialTop_SkipUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SpecialTop_SkipUI_Base:OnHidden Please override this function on Controller")
end

function c_UMG_SpecialTop_SkipUI_Base:BindEvent_Btn_Skip_Btn_Skip_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SpecialTop_SkipUI_Base:BindEvent_Btn_Skip_Btn_Skip_OnClicked Please override this function on Controller")
end

return c_UMG_SpecialTop_SkipUI_Base
