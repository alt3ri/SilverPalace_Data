local c_UMG_BigMap_Popup_HorseRace_BestScore = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")

local function GetFormatTimeStr(msTime)
  if not msTime or 0 == msTime then
    return "--:--:---"
  end
  local sTime = msTime // 1000
  local mTime = sTime // 60
  sTime = sTime % 60
  msTime = msTime % 1000
  return string.format("%02d:%02d:%03d", mTime, sTime, msTime)
end

function c_UMG_BigMap_Popup_HorseRace_BestScore:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_HorseRaceUI_Ranking_Txt_Best_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRaceUI_Ranking_Txt_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRaceUI_Ranking_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRaceUI_Achievement_Txt_Best_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRaceUI_Achievement_Txt_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("UMG_HorseRaceUI_Ranking_Txt_Best_Text", 1830900032)
  self:SetWidgetLuaBindingLocalizedText("UMG_HorseRaceUI_Achievement_Txt_Best_Text", 1830900005)
end

function c_UMG_BigMap_Popup_HorseRace_BestScore:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BigMap_Popup_HorseRace_BestScore:OnLoadData(TagInfo, WaitingList)
  if not TagInfo then
    return
  end
  local HorseRaceSubModule = self:GetOtherSubModule("HorseRace")
  local NPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  local HorseRacingNPCTemplate = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRacingNPCTemplate)
  local HorseRaceTrackTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack)
  if not (HorseRaceSubModule and NPCTable and HorseRacingNPCTemplate) or not HorseRaceTrackTable then
    return
  end
  local TemplateID = NPCTable[TagInfo.TagID] and NPCTable[TagInfo.TagID].TemplateID
  local TemplateRow = TemplateID and HorseRacingNPCTemplate[TemplateID] or nil
  if not TemplateRow then
    return
  end
  local RacingTrackID = TemplateRow.RacingTrackID
  local RaceData = HorseRaceSubModule.GetTrackInfoConst and HorseRaceSubModule:GetTrackInfoConst(RacingTrackID) or nil
  if not RaceData then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_HorseRaceUI_Achievement_Txt_BestScore_Text", GetFormatTimeStr(RaceData.personal_best))
  local BestRank = HorseRaceSubModule:GetTrackBestRank(RacingTrackID)
  local BestRankStr = ""
  if 1 == BestRank then
    BestRankStr = _SP.MultiLanguageManager:GetLanguageTransData(1830900037)
  elseif 2 == BestRank then
    BestRankStr = _SP.MultiLanguageManager:GetLanguageTransData(1830900038)
  elseif 3 == BestRank then
    BestRankStr = _SP.MultiLanguageManager:GetLanguageTransData(1830900039)
  else
    self:SetWidgetLuaBindingValue("UMG_HorseRaceUI_Ranking_Visibility", UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetWidgetLuaBindingValue("UMG_HorseRaceUI_Ranking_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_HorseRaceUI_Ranking_Txt_BestScore_Text", BestRankStr)
end

return c_UMG_BigMap_Popup_HorseRace_BestScore
