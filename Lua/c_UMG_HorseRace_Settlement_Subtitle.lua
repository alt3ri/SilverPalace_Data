local c_UMG_HorseRace_Settlement_Subtitle = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementStepControllerBase")

function c_UMG_HorseRace_Settlement_Subtitle:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Name_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Name_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_TimeScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_TimeScore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_NewRecord_Txt_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_NewRecord_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Name_Best_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Name_Best_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_BestScore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  local loc_ids = self.ParentSubModule.SubModuleConfig.LocIDs
  self:SetWidgetLuaBindingLocalizedText("Txt_Name_Time_Text", loc_ids.Settlement_Time)
  self:SetWidgetLuaBindingLocalizedText("Txt_Name_Best_Text", loc_ids.Settlement_Best)
  self:SetWidgetLuaBindingLocalizedText("UMG_NewRecord_Txt_New_Text", loc_ids.Settlement_NewRecord)
end

function c_UMG_HorseRace_Settlement_Subtitle:OnUnInitialize()
end

function c_UMG_HorseRace_Settlement_Subtitle:OnShow()
  local step = self:GetSettlementStep()
  if nil == step then
    return
  end
  local current_cost_time = step:GetCurCostTime()
  local previous_best = step:GetLastBestCostTime()
  self:SetWidgetLuaBindingValue("Txt_TimeScore_Text", self:ConvertSecondsToHorseRaceTimeStr(current_cost_time))
  self:SetWidgetLuaBindingValue("Txt_BestScore_Text", self:ConvertSecondsToHorseRaceTimeStr(nil ~= previous_best and previous_best > 0 and previous_best or current_cost_time))
  self:SetWidgetLuaBindingValue("UMG_NewRecord_Visibility", step:IsNewRecord() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_HorseRace_Settlement_Subtitle:OnHidden()
end

function c_UMG_HorseRace_Settlement_Subtitle:ConvertSecondsToHorseRaceTimeStr(in_milli_seconds)
  if type(in_milli_seconds) ~= "number" or in_milli_seconds < 0 then
    _SP.Logger.LogWarn("c_UMG_HorseRace_Settlement_Subtitle: invalid time")
    return "--:--.---"
  end
  local seconds_value = in_milli_seconds / 1000
  local minute = math.floor(seconds_value / 60)
  local second = math.floor(seconds_value % 60)
  local milli_second = math.floor(in_milli_seconds % 1000)
  return string.format("%02d:%02d.%03d", minute, second, milli_second)
end

return c_UMG_HorseRace_Settlement_Subtitle
