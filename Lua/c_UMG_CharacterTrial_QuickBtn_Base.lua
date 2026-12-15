local c_UMG_CharacterTrial_QuickBtn_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterTrial_QuickBtn_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Handle_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Handle_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterTrial_QuickBtn_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTrial_QuickBtn_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterTrial_QuickBtn_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTrial_QuickBtn_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterTrial_QuickBtn_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterTrial_QuickBtn_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterTrial_QuickBtn_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterTrial_QuickBtn_Base:BindEvent_Button_Quit_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterTrial_QuickBtn_Base:BindEvent_Button_Quit_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterTrial_QuickBtn_Base
