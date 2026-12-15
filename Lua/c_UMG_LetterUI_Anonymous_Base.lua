local c_UMG_LetterUI_Anonymous_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_LetterUI_Anonymous_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tex_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_LetterUI_Anonymous_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_LetterUI_Anonymous_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Anonymous_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_LetterUI_Anonymous_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Anonymous_Base:OnShow Please override this function on Controller")
end

function c_UMG_LetterUI_Anonymous_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Anonymous_Base:OnHidden Please override this function on Controller")
end

function c_UMG_LetterUI_Anonymous_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Anonymous_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_LetterUI_Anonymous_Base
