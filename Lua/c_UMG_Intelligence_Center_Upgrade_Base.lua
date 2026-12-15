local c_UMG_Intelligence_Center_Upgrade_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Upgrade_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_BattleResults_VictoryFrame_SPTxt_Lv_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_BattleResults_VictoryFrame_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_BattleResults_VictoryFrame_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Upgrade_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Upgrade_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Upgrade_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Upgrade_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Upgrade_Base:OnShow Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Upgrade_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Upgrade_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Upgrade_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Upgrade_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Upgrade_Base:BindEvent_Btn_Details_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Upgrade_Base:BindEvent_Btn_Details_OnClicked Please override this function on Controller")
end

return c_UMG_Intelligence_Center_Upgrade_Base
