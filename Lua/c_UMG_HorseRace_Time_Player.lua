local c_UMG_HorseRace_Time_Player = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Time_Player:OnInitialize()
  self.ParticipantIDToDataIndexMap = {}
  if self.WidgetBP.UniFallView_Player then
    self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Player.BP_OnEntryInitialized, self, self.OnEntryInitialized)
    self.OnEntryInitializedFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Player.BP_OnListInitFinished, self, self.OnEntryInitializedFinished)
  end
  self.HorseRaceHudSystem = self:GetSubModuleSystem("HorseRaceHUD")
  if self.HorseRaceHudSystem then
    self.OnInitDataFinishHandle = self.HorseRaceHudSystem:RegisterInitDataFinish(self, self.OnInitDataFinish)
  end
  self.HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
  if self.HorseRaceHudSystemModule then
    self.OnRankChangedHandle = self.HorseRaceHudSystemModule:RegisterOnRankChanged(self, self.OnRankChanged)
  end
end

function c_UMG_HorseRace_Time_Player:OnUnInitialize()
  if self.OnInitDataFinishHandle then
    self.HorseRaceHudSystem:UnRegisterInitDataFinish(self.OnInitDataFinishHandle)
    self.OnInitDataFinishHandle = nil
  end
  if self.OnRankChangedHandle then
    self.HorseRaceHudSystemModule:UnRegisterOnRankChanged(self.OnRankChangedHandle)
    self.OnRankChangedHandle = nil
  end
  if self.OnEntryInitializedFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedFinishedHandle)
    self.OnEntryInitializedFinishedHandle = nil
  end
  if self.OnEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle)
    self.OnEntryInitializedHandle = nil
  end
end

function c_UMG_HorseRace_Time_Player:OnShow()
end

function c_UMG_HorseRace_Time_Player:OnHidden()
end

function c_UMG_HorseRace_Time_Player:OnInitDataFinish()
  self.bInitFinished = false
  if not self.HorseRaceHudSystemModule then
    return
  end
  self.ParticipantIDToDataIndexMap = {}
  self.RankList = self.HorseRaceHudSystemModule:GetAllRank()
  if self.WidgetBP.UniFallView_Player then
    self.WidgetBP.UniFallView_Player:BP_ResetItems(4)
  end
end

function c_UMG_HorseRace_Time_Player:OnRankChanged(ChangeList)
  if not self.WidgetBP.UniFallView_Player or not self.bInitFinished then
    return
  end
  for _, Info in pairs(ChangeList) do
    local ParticipantID = Info.ID
    local Rank = Info.NewRank
    local ParticipantDataIndex = self.ParticipantIDToDataIndexMap[ParticipantID]
    if ParticipantDataIndex then
      self.WidgetBP.UniFallView_Player:MoveItemToIndex(ParticipantDataIndex - 1, Rank - 1)
      local Widget = self.WidgetBP.UniFallView_Player:GetEntryWidgetFromItem(ParticipantDataIndex - 1)
      if Widget then
        Widget.Txt_Ranking:SetText(Rank)
      end
    end
  end
end

function c_UMG_HorseRace_Time_Player:OnEntryInitializedFinished()
  self.bInitFinished = true
end

function c_UMG_HorseRace_Time_Player:OnEntryInitialized(DelegateID, index, Widget)
  if not self.HorseRaceHudSystemModule then
    return
  end
  index = index + 1
  local ParticipantID = self.RankList[index]
  if not ParticipantID then
    return
  end
  local ParticipantInfo = self.HorseRaceHudSystemModule:GetParticipantInfoByID(ParticipantID)
  if ParticipantInfo then
    Widget.Txt_Ranking:SetText(index)
    Widget.Txt_Name:SetText(ParticipantInfo.Name)
    Widget:SetIsPlayer(ParticipantInfo.bCurrentPlayer)
    self.ParticipantIDToDataIndexMap[ParticipantID] = index
  end
end

return c_UMG_HorseRace_Time_Player
