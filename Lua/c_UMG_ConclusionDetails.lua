local c_UMG_ConclusionDetails = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConclusionDetails:OnInitialize()
end

function c_UMG_ConclusionDetails:OnUnInitialize()
end

function c_UMG_ConclusionDetails:OnShow()
  self:UpdateGamepadTip(true)
end

function c_UMG_ConclusionDetails:OnHidden()
  self:UpdateGamepadTip(false)
end

function c_UMG_ConclusionDetails:SetConclusionID(ConclusionID)
  self.ConclusionID = ConclusionID
  if self.ConclusionID then
    local conclusionData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable, self.ConclusionID)
    if conclusionData then
      self.ConclusionData = conclusionData
    else
      self.ConclusionData = nil
      _SP.Logger.LogCfgError("C_CaseConclusionUITable", self.ConclusionID, nil, "\230\156\170\230\137\190\229\136\176\229\175\185\229\186\148\231\154\132\231\187\147\232\174\186\230\149\176\230\141\174\239\188\140ConclusionID=%s", tostring(self.ConclusionID))
    end
    self.WidgetBP.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ConclusionData.CardNameID))
    self.WidgetBP.RichTxt_describe:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ConclusionData.DetailDescID))
  end
end

function c_UMG_ConclusionDetails:UpdateGamepadTip(bOpen)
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

return c_UMG_ConclusionDetails
