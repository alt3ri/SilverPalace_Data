local c_UMG_HorseRace_Time_Lap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Time_Lap:OnInitialize()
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
  self:SetWidgetLuaBindingLocalizedText("Txt_Lap_Text", 1830900041)
  self:SetWidgetLuaBindingLocalizedText("HorseRace_Time_Txt_Best_Text", 1830900040)
  self:SetWidgetLuaBindingLocalizedText("HorseRace_Best_Txt_Best_Text", 1830900017)
  self.HorseRaceGameplayModule = self:GetOtherSubModule("HorseRaceGameplay")
  self.HorseRaceHudSystem = self:GetSubModuleSystem("HorseRaceHUD")
  self.HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
  if self.HorseRaceHudSystemModule then
    self.OnLapChangedHandle = self.HorseRaceHudSystemModule:RegisterOnLapChanged(self, self.OnLapChanged)
  end
  self.OnInitDataFinishHandle = self.HorseRaceHudSystem.MultiDelegate_InitDataFinish:Register(self, self.OnInitDataFinish)
end

function c_UMG_HorseRace_Time_Lap:OnUnInitialize()
  if self.OnInitDataFinishHandle then
    self.HorseRaceHudSystem.MultiDelegate_InitDataFinish:UnRegister(self.OnInitDataFinishHandle)
  end
  if self.OnLapChangedHandle then
    self.HorseRaceHudSystemModule:UnRegisterOnLapChanged(self.OnLapChangedHandle)
    self.OnLapChangedHandle = nil
  end
end

function c_UMG_HorseRace_Time_Lap:OnInitDataFinish()
  if not self.HorseRaceGameplayModule then
    return
  end
  local PersonalBest = self.HorseRaceGameplayModule:GetPersonalBest()
  if PersonalBest and PersonalBest > 0 then
    self.WidgetBinding.HorseRace_Best_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.HorseRace_Best_Txt_BestScore_Text = self.ParentSubModule:ConvertSecondsToHorseRaceTimeStr(PersonalBest)
  end
  local TrackID = self.HorseRaceGameplayModule:GetTrackID()
  local CurTrackInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack, TrackID)
  if not CurTrackInfo or not CurTrackInfo.ruleID then
    return
  end
  local CurTrackRule = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HorseRacingTable, CurTrackInfo.ruleID)
  if CurTrackRule then
    self.MaxCircle = CurTrackRule.TargetLaps
  end
  self:SetWidgetLuaBindingValue("Txt_Lap_Num_Text", string.format("%02d/%02d", self.HorseRaceGameplayModule:GetCurCircle(), self.MaxCircle))
end

function c_UMG_HorseRace_Time_Lap:OnShow()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function c_UMG_HorseRace_Time_Lap:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_HorseRace_Time_Lap:OnFastCoreTick(DeltaTime)
  if self.HorseRaceGameplayModule then
    local PathProgress = self.HorseRaceGameplayModule:GetCurPlayerRacePathProcess()
    local ProcessTime = self.HorseRaceGameplayModule:GetCurProcessTime()
    self:SetWidgetLuaBindingValue("Txt_Percentage_Text", tostring(math.floor(PathProgress * 100)) .. "%")
    self:SetWidgetLuaBindingValue("HorseRace_Time_Txt_BestScore_Text", self.ParentSubModule:ConvertSecondsToHorseRaceTimeStr(ProcessTime))
  end
end

function c_UMG_HorseRace_Time_Lap:OnLapChanged(CurLerp)
  self:SetWidgetLuaBindingValue("Txt_Lap_Num_Text", string.format("%02d/%02d", CurLerp, self.MaxCircle))
end

return c_UMG_HorseRace_Time_Lap
