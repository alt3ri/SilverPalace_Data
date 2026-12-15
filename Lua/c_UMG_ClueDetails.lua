local c_UMG_ClueDetails = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueDetails:OnInitialize()
end

function c_UMG_ClueDetails:OnUnInitialize()
end

function c_UMG_ClueDetails:OnShow()
  self:UpdateGamepadTip(true)
end

function c_UMG_ClueDetails:OnHidden()
  self:UpdateGamepadTip(false)
end

function c_UMG_ClueDetails:SetClueID(ClueID)
  self.ClueID = ClueID
  local CaseClueUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable)
  local ClueUIConfig = CaseClueUITable[ClueID]
  if not ClueUIConfig then
    _SP.Logger.LogCfgError("C_CaseClueUITable", nil, nil, "c_UMG_ClueDetails:SetClueID - \230\156\170\230\137\190\229\136\176\231\186\191\231\180\162UI\233\133\141\231\189\174\239\188\140ClueID: %d", ClueID)
    return
  end
  local CardNameID = ClueUIConfig.CardNameID
  local DetailDescID = ClueUIConfig.DetailDescID
  local TitleText = _SP.MultiLanguageManager:GetLanguageTransData(CardNameID)
  local DescText = _SP.MultiLanguageManager:GetLanguageTransData(DetailDescID)
  self.WidgetBP.Txt_Title:SetText(TitleText)
  self.WidgetBP.RichTxt_describe:SetText(DescText)
end

function c_UMG_ClueDetails:UpdateGamepadTip(bOpen)
  local UMG_ClueBoardMain = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardMain")
  if not UMG_ClueBoardMain or not UMG_ClueBoardMain.OperationController then
    return
  end
  local OperationListGamepad = {}
  local bIsScrollable = self.WidgetBP.SPScrollBox_Content:GetViewFraction() < 1
  if bOpen then
    if bIsScrollable then
      OperationListGamepad = {
        {DescID = 1010700144},
        {DescID = 1080100011}
      }
    else
      OperationListGamepad = {
        {DescID = 1080100011}
      }
    end
    UMG_ClueBoardMain.OperationController:SetOperationOnGamepad(OperationListGamepad)
  else
    UMG_ClueBoardMain:InitGamepadTip()
  end
end

return c_UMG_ClueDetails
