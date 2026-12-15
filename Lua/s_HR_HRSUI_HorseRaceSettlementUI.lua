local s_HR_HRSUI_HorseRaceSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_HR_HRSUI_HorseRaceSettlementUI:OnConstruct(waitingList)
  self.TrackID = 1
  self.CurCostTime = 0
  self.LastBestCostTime = 0
  self.CurRankInfoList = {}
end

function s_HR_HRSUI_HorseRaceSettlementUI:OnInitialize(waitingList)
  self.HorseRaceGameplayModule = self:GetOtherSubModule("HorseRaceGameplay")
  self.HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
  self:InitializeIconLoader()
  self:InitData()
end

function s_HR_HRSUI_HorseRaceSettlementUI:OnUnInitialize()
  self:UnInitializeIconLoader()
end

function s_HR_HRSUI_HorseRaceSettlementUI:OnInitializeNetworkData(waitingList)
end

function s_HR_HRSUI_HorseRaceSettlementUI:OnActive()
end

function s_HR_HRSUI_HorseRaceSettlementUI:OnClear(waitingList)
end

function s_HR_HRSUI_HorseRaceSettlementUI:InitData()
  self.TrackID = self.HorseRaceGameplayModule:GetTrackID()
  self.CurCostTime = self.HorseRaceGameplayModule:GetCurProcessTime()
  self.LastBestCostTime = self.HorseRaceGameplayModule:GetLastPersonalBest()
  if self.HorseRaceHudSystemModule then
    local RankList = self.HorseRaceHudSystemModule:GetAllRank()
    for Rank, ParticipantID in pairs(RankList) do
      local ParticipantInfo = self.HorseRaceHudSystemModule:GetParticipantInfoByID(ParticipantID)
      if ParticipantInfo then
        local Info = {
          bCurrentPlayer = ParticipantInfo.bCurrentPlayer,
          Name = ParticipantInfo.Name
        }
        if ParticipantInfo.FinishTime then
          Info.FinishTime = ParticipantInfo.FinishTime * 1000
        end
        self.CurRankInfoList[#self.CurRankInfoList + 1] = Info
      end
    end
  end
end

function s_HR_HRSUI_HorseRaceSettlementUI:GetRewardInfoList()
  local RewardInfoList = {}
  local ResultMsg = self.HorseRaceGameplayModule:GetGameRewardMsg()
  if ResultMsg and ResultMsg.items and type(ResultMsg.items) == "table" then
    for _, itemInfo in pairs(ResultMsg.items) do
      local RewardInfo = {}
      RewardInfo.ID = itemInfo.item_id
      RewardInfo.Num = itemInfo.count
      table.insert(RewardInfoList, RewardInfo)
    end
  end
  return RewardInfoList
end

function s_HR_HRSUI_HorseRaceSettlementUI:GetCurTrackID()
  return self.TrackID
end

function s_HR_HRSUI_HorseRaceSettlementUI:GetCurCostTime()
  return self.CurCostTime
end

function s_HR_HRSUI_HorseRaceSettlementUI:GetLastBestCostTime()
  return self.LastBestCostTime
end

function s_HR_HRSUI_HorseRaceSettlementUI:GetCurRankInfoList()
  return self.CurRankInfoList
end

function s_HR_HRSUI_HorseRaceSettlementUI:IsNewRecord()
  if not self.LastBestCostTime or self.LastBestCostTime <= 0 then
    return true
  end
  return self.CurCostTime < self.LastBestCostTime
end

function s_HR_HRSUI_HorseRaceSettlementUI:TryExitHorseRace()
  if self.HorseRaceGameplayModule then
    self.HorseRaceGameplayModule:ExitGame()
  end
end

function s_HR_HRSUI_HorseRaceSettlementUI:ReChallengeHorseRace()
  if self.HorseRaceGameplayModule then
    self.HorseRaceGameplayModule:RestartRace()
  end
end

function s_HR_HRSUI_HorseRaceSettlementUI:InitializeIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader("s_HR_HRSUI_HorseRaceSettlementUI")
end

function s_HR_HRSUI_HorseRaceSettlementUI:UnInitializeIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_HR_HRSUI_HorseRaceSettlementUI:LoadIcon(IconPath, LuaObject, Callback, ...)
  self.IconLoader:LoadIcon(IconPath, LuaObject, Callback, ...)
end

function s_HR_HRSUI_HorseRaceSettlementUI:LoadIconList(IconPathList, LuaObject, Callback, ...)
  self.IconLoader:LoadIconList(IconPathList, LuaObject, Callback, ...)
end

return s_HR_HRSUI_HorseRaceSettlementUI
