local c_UMG_ConfirmAndPauseUI_HorseRace_Time_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Percentage_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Lap_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Lap_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseRace_Time_Txt_Best_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseRace_Time_Txt_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseRace_Best_Txt_Best_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseRace_Best_Txt_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorseRace_Best_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Txt_Percentage_Text = ""
  self.WidgetBinding.Txt_Lap_Text = ""
  self.WidgetBinding.Txt_Lap_Num_Text = ""
  self.WidgetBinding.HorseRace_Time_Txt_Best_Text = ""
  self.WidgetBinding.HorseRace_Time_Txt_BestScore_Text = "--:--:---"
  self.WidgetBinding.HorseRace_Best_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HorseRace_Best_Txt_Best_Text = ""
  self.WidgetBinding.HorseRace_Best_Txt_BestScore_Text = "--:--:---"
  if not self:CheckShouldOpenUI() then
    self.WidgetBP:SetRenderOpacity(0)
    return
  else
    self.WidgetBP:SetRenderOpacity(1)
  end
  local WidgetBindingNameList = {
    "Txt_Percentage_Text",
    "Txt_Lap_Text",
    "Txt_Lap_Num_Text",
    "HorseRace_Time_Txt_Best_Text",
    "HorseRace_Time_Txt_BestScore_Text",
    "HorseRace_Best_Visibility",
    "HorseRace_Best_Txt_Best_Text",
    "HorseRace_Best_Txt_BestScore_Text"
  }
  local HorseRaceHUDSubModule = self:GetOtherSubModule("HorseRaceHUD")
  if HorseRaceHUDSubModule then
    local HorseRace_Time_Lap_Lua = HorseRaceHUDSubModule:GetViewModel():GetWidgetLuaObject("UMG_HorseRace_Time_Lap")
    if HorseRace_Time_Lap_Lua then
      for _, WidgetBindingName in pairs(WidgetBindingNameList) do
        self:SetWidgetLuaBindingValue(WidgetBindingName, HorseRace_Time_Lap_Lua.WidgetBinding[WidgetBindingName])
      end
    end
  end
end

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_List:OnUnInitialize()
end

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_List:OnShow()
end

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_List:OnHidden()
end

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_List:CheckShouldOpenUI()
  local HorseRaceGameplayModule = self:GetOtherSubModule("HorseRaceGameplay")
  if not HorseRaceGameplayModule then
    return false
  end
  local TrackID = HorseRaceGameplayModule:GetTrackID()
  local CurTrackInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack, TrackID)
  if not CurTrackInfo or not CurTrackInfo.TrackType then
    return false
  end
  if CurTrackInfo.TrackType == _SP.DataManager.DataEnumTypeConfig.ETrackType.Task then
    return false
  end
  return true
end

return c_UMG_ConfirmAndPauseUI_HorseRace_Time_List
