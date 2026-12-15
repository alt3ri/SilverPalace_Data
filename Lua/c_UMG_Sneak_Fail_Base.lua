local c_UMG_Sneak_Fail_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Sneak_Fail_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_BattleResults_Title_Defeated_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TitleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonExit_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnExitText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonReChallenge_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnRechangeText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TipsTitleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_BattleResults_ClaimPrompt_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TipsText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Sneak_Fail_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Sneak_Fail_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Sneak_Fail_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Sneak_Fail_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Sneak_Fail_Base:OnShow Please override this function on Controller")
end

function c_UMG_Sneak_Fail_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Sneak_Fail_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Sneak_Fail_Base:BindEvent_ButtonExit_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Sneak_Fail_Base:BindEvent_ButtonExit_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Sneak_Fail_Base:BindEvent_ButtonReChallenge_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Sneak_Fail_Base:BindEvent_ButtonReChallenge_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Sneak_Fail_Base
