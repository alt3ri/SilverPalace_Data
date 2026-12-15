local c_UMG_HorseRace_Settlement_Rank = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementStepControllerBase")

function c_UMG_HorseRace_Settlement_Rank:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_Player_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Player_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self._rank_info_list = {}
end

function c_UMG_HorseRace_Settlement_Rank:OnUnInitialize()
end

function c_UMG_HorseRace_Settlement_Rank:OnShow()
  local step = self:GetSettlementStep()
  if nil == step then
    return
  end
  self:SetWidgetLuaBindingValue("Panel_Player_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self._rank_info_list = step:GetCurRankInfoList() or {}
  if nil ~= self.WidgetBP.List_Player then
    self.WidgetBP.List_Player:BP_ResetItems(#self._rank_info_list)
    self.WidgetBP.List_Player:BP_SetListItems(#self._rank_info_list)
  end
end

function c_UMG_HorseRace_Settlement_Rank:BindEvent_List_Player_BP_OnEntryInitialized(index, widget)
  local rank_info = self._rank_info_list[index + 1]
  if nil == rank_info then
    return
  end
  widget.Txt_Ranking:SetText(index + 1)
  widget.Txt_Name:SetText(tostring(rank_info.Name or ""))
  if nil ~= rank_info.FinishTime then
    widget.Switcher_Score:SetActiveWidgetIndex(0)
    widget.Txt_BestScore:SetText(self:ConvertSecondsToHorseRaceTimeStr(rank_info.FinishTime))
  else
    widget.Switcher_Score:SetActiveWidgetIndex(1)
  end
  widget:SetIsPlayer(rank_info.bCurrentPlayer == true)
end

function c_UMG_HorseRace_Settlement_Rank:BindEvent_List_Player_BP_OnEntryReleased(index, widget)
end

function c_UMG_HorseRace_Settlement_Rank:BindEvent_List_Player_BP_OnListInitFinished()
end

function c_UMG_HorseRace_Settlement_Rank:ConvertSecondsToHorseRaceTimeStr(in_milli_seconds)
  if type(in_milli_seconds) ~= "number" or in_milli_seconds < 0 then
    _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Rank: invalid time")
    return "--:--.---"
  end
  local seconds_value = in_milli_seconds / 1000
  local minute = math.floor(seconds_value / 60)
  local second = math.floor(seconds_value % 60)
  local milli_second = math.floor(in_milli_seconds % 1000)
  return string.format("%02d:%02d.%03d", minute, second, milli_second)
end

function c_UMG_HorseRace_Settlement_Rank:OnHidden()
end

return c_UMG_HorseRace_Settlement_Rank
