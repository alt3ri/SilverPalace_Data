local c_UMG_BigMonthCard_Reward_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_Reward_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Lock_HighRank_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Lock_HighRank_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Lock_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_BgNormal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BgTen_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighRankItem_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_HighRankFocusShadow_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_HighRank_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighRankItem_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_HighRankFocusShadow_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_HighRank_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NormalItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_NormalFocusShadow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Reward_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Reward_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Reward_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Reward_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Reward_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMonthCard_Reward_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Reward_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BigMonthCard_Reward_Base
