local c_UMG_Balatro_OpponentScore_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_OpponentScore_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_ChallengeObjective_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_OpponentName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Score_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ScoreTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_OpponentScore_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_OpponentScore_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_OpponentScore_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_OpponentScore_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_OpponentScore_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_OpponentScore_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_OpponentScore_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Balatro_OpponentScore_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_OpponentScore_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_Balatro_OpponentScore_Base
