local c_UMG_HorseRace_Lap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Lap:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Num_Cur_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Num_Cur_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Num_Cur_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Num_Cur_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Num_Cur_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Num_Cur_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Num_Cur_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Num_Prev_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Num_Prev_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Num_Prev_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Num_Prev_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Num_Prev_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Num_Prev_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Num_Prev_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Total_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Total_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Total_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Total_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Total_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Total_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Total_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Lap_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Lap_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Lap_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Lap_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Lap_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Lap_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Lap_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.WidgetBinding.Txt_Num_Cur_Text = "0"
  self.WidgetBinding.Txt_Num_Prev_Text = "0"
  self.WidgetBinding.Txt_Total_Text = "/03"
  self.WidgetBinding.Txt_Lap_Text = ""
  self.WidgetBinding.Txt_Num_Prev_Text_Visibility = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingLocalizedText("Txt_Lap_Text", 1830900041)
  self.TotalLap = 0
  self.CurLap = 0
  self.HorseRaceGameplayModule = self:GetOtherSubModule("HorseRaceGameplay")
  self.HorseRaceHudSystem = self:GetSubModuleSystem("HorseRaceHUD")
  self.HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
  if self.HorseRaceHudSystemModule then
    self.OnLapChangedHandle = self.HorseRaceHudSystemModule:RegisterOnLapChanged(self, self.OnLapChanged)
  end
  self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if self.CommonUISubModule then
    self.HUDHandle = self.CommonUISubModule:AddWidgetToHUD(self.WidgetBP, "HUD_Overlay", UE.EHorizontalAlignment.HAlign_Fill, UE.EVerticalAlignment.VAlign_Fill)
  end
  self.OnInitDataFinishHandle = self.HorseRaceHudSystem:RegisterInitDataFinish(self, self.OnInitDataFinish)
end

function c_UMG_HorseRace_Lap:OnUnInitialize()
  if self.OnLapChangedHandle then
    self.HorseRaceHudSystemModule:UnRegisterOnLapChanged(self.OnLapChangedHandle)
    self.OnLapChangedHandle = nil
  end
  if self.OnInitDataFinishHandle then
    self.HorseRaceHudSystem:UnRegisterInitDataFinish(self.OnInitDataFinishHandle)
    self.OnInitDataFinishHandle = nil
  end
  if self.HUDHandle then
    self.CommonUISubModule:RemoveWidgetFromHUDByHandle(self.HUDHandle)
    self.HUDHandle = nil
  end
end

function c_UMG_HorseRace_Lap:OnShow()
end

function c_UMG_HorseRace_Lap:OnHidden()
end

function c_UMG_HorseRace_Lap:OnLapChanged(CurLap)
  if 0 == CurLap or CurLap >= self.TotalLap then
    return
  end
  self.WidgetBinding.Txt_Num_Cur_Text = string.format("%02d", CurLap)
  self.CurLap = CurLap
  if 1 == CurLap then
    self:PlayAnimation("First_In")
  else
    self:PlayAnimation("Next_In")
  end
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_HorseRace_Lap:OnInitDataFinish()
  if not self.HorseRaceGameplayModule then
    return
  end
  local TrackID = self.HorseRaceGameplayModule:GetTrackID()
  local CurTrackInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack, TrackID)
  if not CurTrackInfo or not CurTrackInfo.ruleID then
    return
  end
  local CurTrackRule = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HorseRacingTable, CurTrackInfo.ruleID)
  if CurTrackRule then
    self.TotalLap = CurTrackRule.TargetLaps or 0
  end
  local CurLap = self.HorseRaceGameplayModule:GetCurCircle()
  self.WidgetBinding.Txt_Num_Cur_Text = string.format("%02d", CurLap)
  self.WidgetBinding.Txt_Total_Text = string.format("/%02d", self.TotalLap)
end

function c_UMG_HorseRace_Lap:First_In_OnAnimationEnd()
  self.WidgetBinding.Txt_Num_Prev_Text = string.format("%02d", self.CurLap)
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_HorseRace_Lap:Next_In_OnAnimationEnd()
  self.WidgetBinding.Txt_Num_Prev_Text = string.format("%02d", self.CurLap)
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_HorseRace_Lap
