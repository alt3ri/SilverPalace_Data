local c_UMG_HorseRace_Finish = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Finish:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_Ranking_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_NewRecord_Txt_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_NewRecord_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Ranking_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.WidgetBinding.Panel_Ranking_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_NewRecord_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.UMG_NewRecord_Txt_New_Text = ""
  self.WidgetBinding.Txt_BestScore_Text = ""
  self:SetWidgetLuaBindingLocalizedText("UMG_NewRecord_Txt_New_Text", 1830900019)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.HorseRaceGameplayModule = self:GetOtherSubModule("HorseRaceGameplay")
  self.HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
  self.CostTimeInSeconds = 0
end

function c_UMG_HorseRace_Finish:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_HorseRace_Finish:OnShow()
  if not self.HorseRaceGameplayModule or not self.HorseRaceHudSystemModule then
    return
  end
  local LastCostTime = self.HorseRaceGameplayModule:GetLastPersonalBest()
  self.CostTimeInSeconds = self.HorseRaceGameplayModule:GetCurProcessTime()
  local bIsNewRecord = false
  if 0 == LastCostTime or LastCostTime > self.CostTimeInSeconds then
    bIsNewRecord = true
  end
  if bIsNewRecord then
    self.WidgetBinding.UMG_NewRecord_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.UMG_NewRecord_Visibility = UE.ESlateVisibility.Collapsed
  end
  local TempVal = self.CostTimeInSeconds / 1000
  local m = math.floor(TempVal / 60)
  local s = math.floor(TempVal % 60)
  local ms = math.floor(self.CostTimeInSeconds % 1000)
  local CountdownText = string.format("%02d:%02d.%03d", m, s, ms)
  self.WidgetBinding.Txt_BestScore_Text = CountdownText
  local Rank = -1
  local AllRankList = self.HorseRaceHudSystemModule:GetAllRank()
  for index, ParticipantID in pairs(AllRankList) do
    local ParticipantInfo = self.HorseRaceHudSystemModule:GetParticipantInfoByID(ParticipantID)
    if ParticipantInfo and ParticipantInfo.bCurrentPlayer then
      Rank = ParticipantInfo.Rank
      break
    end
  end
  local RankIconPath = self.ParentSubModule.SubModuleConfig.RankIconPath[Rank]
  if RankIconPath then
    self.WidgetBinding.Panel_Ranking_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.IconLoader:LoadIcon(RankIconPath, self, self.OnMedalIconLoadedFinish)
  else
    self.WidgetBinding.Panel_Ranking_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_HorseRace_Finish:OnHidden()
end

function c_UMG_HorseRace_Finish:OnMedalIconLoadedFinish(Texture)
  if not Texture then
    return
  end
  self.WidgetBinding.Img_Ranking_SetBrushFromTexture = Texture
end

return c_UMG_HorseRace_Finish
