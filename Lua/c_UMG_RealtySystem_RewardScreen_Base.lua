local c_UMG_RealtySystem_RewardScreen_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_RewardScreen_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_BattleResults_Title_LevelUp_Text_Subtitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_LevelUp_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_LevelUp_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_LevelUp_Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_RewardScreen_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_RewardScreen_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_RewardScreen_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_RewardScreen_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_RewardScreen_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_RewardScreen_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_RewardScreen_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_RewardScreen_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_RewardScreen_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_RealtySystem_RewardScreen_Base
