local c_UMG_Balatro_HandRecord_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_HandRecord_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Chips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_PlayCountTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LevelTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_HandRankTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MultiplyTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_HandRecord_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_HandRecord_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandRecord_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_HandRecord_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandRecord_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_HandRecord_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandRecord_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Balatro_HandRecord_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandRecord_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_Balatro_HandRecord_Base
