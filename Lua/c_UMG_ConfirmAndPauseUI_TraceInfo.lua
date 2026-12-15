local c_UMG_ConfirmAndPauseUI_TraceInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_TraceInfo:OnInitialize()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.IconLoader:LoadIcon("")
  local TraceInfoIconTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TraceInfoIconTable)
  if TraceInfoIconTable then
    for _, v in pairs(TraceInfoIconTable) do
      if v.Key == "Fight" then
        self.IconLoader:LoadIcon(v.Value, self, self.OnIconLoaded)
        break
      end
    end
  end
end

function c_UMG_ConfirmAndPauseUI_TraceInfo:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_ConfirmAndPauseUI_TraceInfo:OnShow()
  local CurKilledMonsterNum = self:GetKilledMonsterNumOfCurrentBattleLevel()
  local TotalMonsterNum = self:GetMonsterNumOfCurrentBattleLevel()
  if CurKilledMonsterNum and TotalMonsterNum and TotalMonsterNum > 0 then
    local Text = UE.USPFunctionLibrary.FormatText_CPP(_SP.MultiLanguageManager:GetLanguageTransData(1010600051), CurKilledMonsterNum, TotalMonsterNum)
    self.WidgetBP.SPRichTextBlock_Tip:SetText(Text)
    self.WidgetBP.CanvasPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.CanvasPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ConfirmAndPauseUI_TraceInfo:OnHidden()
end

function c_UMG_ConfirmAndPauseUI_TraceInfo:OnIconLoaded(Texture)
  if Texture then
    self.WidgetBP.Img_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_ConfirmAndPauseUI_TraceInfo:GetMonsterNumOfCurrentBattleLevel()
  local MonsterNum
  local BattleFieldSubModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if BattleFieldSubModule then
    MonsterNum = BattleFieldSubModule:GetMonsterNumOfCurrentBattleLevel()
  end
  return MonsterNum
end

function c_UMG_ConfirmAndPauseUI_TraceInfo:GetKilledMonsterNumOfCurrentBattleLevel()
  local MonsterNum
  local BattleFieldSubModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if BattleFieldSubModule then
    MonsterNum = BattleFieldSubModule:GetKilledMonsterNumOfCurrentBattleLevel()
  end
  return MonsterNum
end

return c_UMG_ConfirmAndPauseUI_TraceInfo
