local c_UMG_HorseRace_Loading = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Loading:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorseRace_BestScore_Image_Medal_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    HorseRace_BestScore_Image_GLine_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HorseRace_BestScore_Image_GLight_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    HorseRace_BestScore_SPTextBlock_BestScoreTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseRace_BestScore_SPTextBlock_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseRace_BestScore_SPTextBlock_BestScore_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Txt_Name_Text = ""
  self.WidgetBinding.HorseRace_BestScore_SPTextBlock_BestScoreTips_Text = ""
  self.WidgetBinding.HorseRace_BestScore_SPTextBlock_BestScore_Text = ""
  self.BestScore = 0
  self.TrackID = 1
  self.ScoreColorList = self.WidgetBP.HorseRace_BestScore.ScoreColor:ToTable()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("HorseRace_BestScore_SPTextBlock_BestScoreTips_Text", 1830900016)
  self.HorseRaceGameplayModule = self:GetOtherSubModule("HorseRaceGameplay")
  self.HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
end

function c_UMG_HorseRace_Loading:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_HorseRace_Loading:OnShow()
  self.BestScore = self.HorseRaceGameplayModule:GetPersonalBest()
  self.TrackID = self.HorseRaceGameplayModule:GetTrackID()
  local TrackUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HorseRaceTrack, self.TrackID)
  if TrackUIConfig and TrackUIConfig.TrackName then
    self:SetWidgetLuaBindingLocalizedText("Txt_Name_Text", TrackUIConfig.TrackName)
  end
  self:InitBestScore()
end

function c_UMG_HorseRace_Loading:OnHidden()
end

function c_UMG_HorseRace_Loading:InitBestScore()
  if self.BestScore and self.BestScore > 0 then
    local TempVal = self.BestScore / 1000
    local m = math.floor(TempVal / 60)
    local s = math.floor(TempVal % 60)
    local ms = math.floor(self.BestScore % 1000)
    local CountdownText = string.format("%02d:%02d.%03d", m, s, ms)
    self.WidgetBinding.HorseRace_BestScore_SPTextBlock_BestScore_Text = CountdownText
  else
    self:SetWidgetLuaBindingLocalizedText("HorseRace_BestScore_SPTextBlock_BestScore_Text", 1830900026)
  end
  local CurMedalType = self:GetTrackMedalType()
  local MedalUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HorseRaceUI_MedalTable, CurMedalType)
  if MedalUIConfig and MedalUIConfig.BigMedalIconPath then
    self.IconLoader:LoadIcon(MedalUIConfig.BigMedalIconPath, self, self.OnMedalIconLoadedFinish)
  end
  local ColorIndex = 3
  if CurMedalType == _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.Gold then
    ColorIndex = 1
  elseif CurMedalType == _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.Silver then
    ColorIndex = 2
  elseif CurMedalType == _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.Copper then
    ColorIndex = 3
  elseif CurMedalType == _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.NoMedal then
    ColorIndex = 4
  end
  if self.ScoreColorList and self.ScoreColorList[ColorIndex] then
    self.WidgetBinding.HorseRace_BestScore_Image_GLight_ColorAndOpacity = self.ScoreColorList[ColorIndex]
    self.WidgetBinding.HorseRace_BestScore_Image_GLine_ColorAndOpacity = self.ScoreColorList[ColorIndex]
    self.WidgetBinding.HorseRace_BestScore_SPTextBlock_BestScore_ColorAndOpacity = self.ScoreColorList[ColorIndex]
  end
end

function c_UMG_HorseRace_Loading:GetTrackMedalType()
  if not self.HorseRaceHudSystemModule then
    return _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.NoMedal
  end
  local index = self.HorseRaceHudSystemModule:GetPlayerBestRank()
  if not index then
    return _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.NoMedal
  end
  if 1 == index then
    return _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.Gold
  elseif 2 == index then
    return _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.Silver
  elseif 3 == index then
    return _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.Copper
  end
  return _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.NoMedal
end

function c_UMG_HorseRace_Loading:OnMedalIconLoadedFinish(Texture)
  if not Texture then
    return
  end
  self.WidgetBinding.HorseRace_BestScore_Image_Medal_SetBrushFromTexture = Texture
end

return c_UMG_HorseRace_Loading
