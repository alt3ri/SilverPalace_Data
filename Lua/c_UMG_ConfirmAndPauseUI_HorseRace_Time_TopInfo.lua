local c_UMG_ConfirmAndPauseUI_HorseRace_Time_TopInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_TopInfo:OnInitialize()
  if self.WidgetBP.UniFallView_Player then
    self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Player.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  end
  self.HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
  if not self:CheckShouldOpenUI() then
    self.WidgetBP:SetRenderOpacity(0)
    return
  else
    self.WidgetBP:SetRenderOpacity(1)
  end
end

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_TopInfo:OnUnInitialize()
  if self.OnEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle)
    self.OnEntryInitializedHandle = nil
  end
end

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_TopInfo:OnShow()
  if not self.HorseRaceHudSystemModule then
    return
  end
  self.ParticipantIDList = self.HorseRaceHudSystemModule:GetAllRank()
  if self.WidgetBP.UniFallView_Player then
    self.WidgetBP.UniFallView_Player:BP_ResetItems(4)
  end
end

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_TopInfo:OnHidden()
end

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_TopInfo:CheckShouldOpenUI()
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

function c_UMG_ConfirmAndPauseUI_HorseRace_Time_TopInfo:OnEntryInitialized(DelegateID, index, Widget)
  if not self.HorseRaceHudSystemModule then
    return
  end
  index = index + 1
  local ParticipantID = self.ParticipantIDList[index]
  if not ParticipantID then
    return
  end
  local ParticipantInfo = self.HorseRaceHudSystemModule:GetParticipantInfoByID(ParticipantID)
  if ParticipantInfo then
    Widget.Txt_Ranking:SetText(index)
    Widget.Txt_Name:SetText(ParticipantInfo.Name)
    Widget:SetIsPlayer(ParticipantInfo.bCurrentPlayer)
  end
end

return c_UMG_ConfirmAndPauseUI_HorseRace_Time_TopInfo
