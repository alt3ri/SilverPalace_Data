local c_UMG_Sneak_Fail = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Sneak_Fail:OnInitialize()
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
end

function c_UMG_Sneak_Fail:OnUnInitialize()
end

function c_UMG_Sneak_Fail:OnShow()
  self:InitTrans()
end

function c_UMG_Sneak_Fail:OnHidden()
end

function c_UMG_Sneak_Fail:InitTrans()
  self:SetWidgetLuaBindingLocalizedText("BtnExitText", 1940100004)
  self:SetWidgetLuaBindingLocalizedText("BtnRechangeText", 1940100005)
  self:SetWidgetLuaBindingLocalizedText("TipsTitleText", 1940100003)
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Defeated_VX_Text_Title_Gow_Text", self.ParentSubModule.BattleFailedTitleID)
  self:SetWidgetLuaBindingLocalizedText("TitleText", self.ParentSubModule.BattleFailedTitleID)
  self:SetWidgetLuaBindingLocalizedText("TipsText", self.ParentSubModule.BattleFailedTipsID)
  self.WidgetBP.ButtonExit.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001002))
  self.WidgetBP.ButtonReChallenge.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
end

function c_UMG_Sneak_Fail:OnKeyEventA()
  self:BtnReChallenge_OnButtonClicked()
end

function c_UMG_Sneak_Fail:OnKeyEventB()
  self:BtnExit_OnButtonClicked()
end

function c_UMG_Sneak_Fail:BtnExit_OnButtonClicked()
  self.ParentSubModule:TryExitSystem(1)
end

function c_UMG_Sneak_Fail:BtnReChallenge_OnButtonClicked()
  self.ParentSubModule:TryExitSystem(2)
end

return c_UMG_Sneak_Fail
