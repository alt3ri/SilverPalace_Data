local c_UMG_ConfirmAndPauseUI_Balatry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_Balatry:OnInitialize()
end

function c_UMG_ConfirmAndPauseUI_Balatry:OnUnInitialize()
end

function c_UMG_ConfirmAndPauseUI_Balatry:OnShow()
  local BalatroSM = self.ParentSubModule:GetOtherSubModule("Balatro")
  if not BalatroSM then
    _SP.Logger.LogError("c_UMG_ConfirmAndPauseUI_Balatry:OnShow: BalatroSM is nil")
    return
  end
  local CurGameController = BalatroSM:GetCurGameController()
  if not CurGameController then
    _SP.Logger.LogError("c_UMG_ConfirmAndPauseUI_Balatry:OnShow: CurGameController is nil")
    return
  end
  local CurRound = CurGameController:GetRound() or 0
  local LastRound = CurGameController:GetLastRound() or 0
  local CurMoney = CurGameController:GetMoney() or 0
  self.WidgetBP.Text_CurrentProgressTitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000172))
  self.WidgetBP.Text_CurrentProgress:SetText(CurRound .. "/" .. LastRound)
  self.WidgetBP.Text_CurrentCurrencyTitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000173))
  self.WidgetBP.Text_CurrentCurrency:SetText(CurMoney)
  self.WidgetBP.Text_PauseTip:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000157))
end

function c_UMG_ConfirmAndPauseUI_Balatry:OnHidden()
end

return c_UMG_ConfirmAndPauseUI_Balatry
