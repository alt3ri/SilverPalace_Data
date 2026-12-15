local s_CSM_HRUI_TrackUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HRUI_TrackUI:OnConstruct(waitingList)
  self.P_TrackTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HorseRaceTrack)
  self.C_TrackTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRaceTrack)
  self.TrackIdTabSort = {}
  self.CurTrackID = 0
  self.isUnlocking = false
  self.UnlockingTrackID = 0
  self.IsJumpActive = false
  self.CurTrackIndex = 0
  self.PreTrackIndex = 0
  self.bIsTaskTrack = false
  self.IsSecondUI = false
end

function s_CSM_HRUI_TrackUI:OnInitialize(waitingList)
  self.SystemFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceTrackUI)
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  self.Data_Module = self:GetOtherSubModule("HorseRace")
  self.OnTrackUnlockHandle = self.Data_Module:RegisterTrackUnlockDelegate(self, self.OnTrackUnlock)
end

function s_CSM_HRUI_TrackUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_HRUI_TrackUI:OnActive()
end

function s_CSM_HRUI_TrackUI:OnClear(waitingList)
end

function s_CSM_HRUI_TrackUI:OnUnInitialize()
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionDeActive()
  end
  if self.OnTrackUnlockHandle then
    self.Data_Module:UnregisterTrackUnlockDelegate(self.OnTrackUnlockHandle)
    self.OnTrackUnlockHandle = nil
  end
end

function s_CSM_HRUI_TrackUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self.IsJumpActive = Params.SwitcherParams or false
  if self.IsJumpActive then
    self.CurTrackID = Params.SwitcherParams.CurTrackID
    self.isUnlocking = false
    self.UnlockingTrackID = 0
    self:InitData()
  elseif not self.IsSecondUI and Params.ActiveParams.OpenHorseRaceTrackUI and Params.ActiveParams.OpenHorseRaceTrackUI.trackID then
    self.CurTrackID = Params.ActiveParams.OpenHorseRaceTrackUI.trackID
    self.isUnlocking = Params.ActiveParams.OpenHorseRaceTrackUI.isUnlocking
    self.UnlockingTrackID = self.isUnlocking and self.CurTrackID or 0
    self:InitData()
  end
  if 0 == self.CurTrackID then
    self:TryExitSystem()
    return
  end
  self.ParentSubModule:OpenWidget("SelectRaceTrack")
end

function s_CSM_HRUI_TrackUI:OnSystemFunctionDeActive(Params)
  self.ParentSubModule:CloseWidget("SelectRaceTrack")
  self.ParentSubModule:CloseWidget("ConfirmRaceTrack")
  if self.SwitcherHandle and self.SwitcherHandle:IsSwitcherParamsValuable() then
    self.SwitcherHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.HorseRaceTrackUI, {
      CurTrackID = self.CurTrackID
    })
  end
end

function s_CSM_HRUI_TrackUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_HRUI_TrackUI:InitData()
  if not self.P_TrackTable or not self.C_TrackTable then
    _SP.Logger.LogWarn("s_CSM_HRUI_TrackUI:InitData: no P_TrackTable or no C_TrackTable")
    self.CurTrackID = 0
    return
  end
  local P_TrackTableInfo = self.P_TrackTable[self.CurTrackID]
  local C_TrackTableInfo = self.C_TrackTable[self.CurTrackID]
  if not P_TrackTableInfo or not C_TrackTableInfo then
    _SP.Logger.LogWarn("s_CSM_HRUI_TrackUI:InitData: no track data for TrackID=%q in the table:P_TrackTable/C_TrackTable", self.CurTrackID)
    self.CurTrackID = 0
    return
  end
  self.bIsTaskTrack = P_TrackTableInfo.TrackType == _SP.DataManager.DataEnumTypeConfig.ETrackType.Task
  if not self.bIsTaskTrack then
    self.TrackIdTabSort = {}
    local Index = 0
    for _, info in pairs(self.C_TrackTable) do
      local P_TrackTabInfo = self.P_TrackTable[info.ID]
      if P_TrackTabInfo.TrackType ~= _SP.DataManager.DataEnumTypeConfig.ETrackType.Task then
        Index = Index + 1
        self.TrackIdTabSort[Index] = info.ID
      end
    end
    table.sort(self.TrackIdTabSort)
    for k, v in pairs(self.TrackIdTabSort) do
      if v == self.CurTrackID then
        self.CurTrackIndex = k
      end
    end
  end
end

function s_CSM_HRUI_TrackUI:OnTrackUnlock()
end

function s_CSM_HRUI_TrackUI:EnterHorseRaceRiderUI()
  _SP.SystemFunctionController:SwitchMutexGroup("HorseRaceRiderUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenHorseRaceRiderUI", {
    trackID = self.CurTrackID
  }, false)
end

function s_CSM_HRUI_TrackUI:IsTrackUnlockState(trackID)
  local ParamID = trackID or self.CurTrackID
  local IsTrackUnlocked = self.Data_Module:IsTrackUnlocked(ParamID)
  return IsTrackUnlocked
end

function s_CSM_HRUI_TrackUI:GetIsTaskTrack()
  return self.bIsTaskTrack
end

function s_CSM_HRUI_TrackUI:SetIsSecondUI(isSecondUI)
  self.IsSecondUI = isSecondUI
end

function s_CSM_HRUI_TrackUI:GetIsSecondUI()
  return self.IsSecondUI
end

function s_CSM_HRUI_TrackUI:GetIsJumpActive()
  return self.IsJumpActive
end

function s_CSM_HRUI_TrackUI:GetIsUnlocking()
  local reVal = self.isUnlocking
  self.isUnlocking = false
  self.UnlockingTrackID = 0
  return reVal
end

function s_CSM_HRUI_TrackUI:TryConsumeUnlockingByTrackID(TrackID)
  if not self.isUnlocking then
    return false
  end
  if self.UnlockingTrackID ~= TrackID then
    return false
  end
  self.isUnlocking = false
  self.UnlockingTrackID = 0
  return true
end

function s_CSM_HRUI_TrackUI:GetCurTrackMapImg()
  local C_TrackTableInfo = self.C_TrackTable[self.CurTrackID]
  local IsUnlocked = self.Data_Module:IsTrackUnlocked(self.CurTrackID)
  local TrackMapPath, TrackBgMapPath
  if self.bIsTaskTrack or IsUnlocked then
    TrackMapPath = C_TrackTableInfo.TrackGroupMap
  else
    TrackMapPath = C_TrackTableInfo.LockTrackGroupMap
  end
  TrackBgMapPath = C_TrackTableInfo.TrackBGMap
  return TrackMapPath, TrackBgMapPath
end

function s_CSM_HRUI_TrackUI:ChangeCurTrackIdByIndexN(IndexNum)
  if IndexNum == self.CurTrackIndex then
    return
  end
  if self.TrackIdTabSort[IndexNum] then
    self.PreTrackIndex = self.CurTrackIndex
    self.CurTrackIndex = IndexNum
    self.CurTrackID = self.TrackIdTabSort[IndexNum]
  else
    _SP.Logger.LogWarn("s_CSM_HRUI_TrackUI:ChangeCurTrackIdByIndexN: no value self.TrackIdTabSort[%q]", IndexNum)
  end
end

function s_CSM_HRUI_TrackUI:GetTrackIndexN()
  return self.PreTrackIndex, self.CurTrackIndex
end

function s_CSM_HRUI_TrackUI:GetTrackIdByIndexN(IndexN)
  return self.TrackIdTabSort[IndexN] or self.CurTrackID
end

function s_CSM_HRUI_TrackUI:GetTrackCount()
  return #self.TrackIdTabSort
end

function s_CSM_HRUI_TrackUI:IsTrackUnlockedByIndexN(IndexN)
  local TrackId = self.TrackIdTabSort[IndexN] or 0
  local IsUnlocked = self.Data_Module:IsTrackUnlocked(TrackId)
  return IsUnlocked
end

function s_CSM_HRUI_TrackUI:GetCliTrackInfoByIndexN(IndexN)
  local TrackId = self.TrackIdTabSort[IndexN] or self.CurTrackID
  return self.C_TrackTable[TrackId]
end

function s_CSM_HRUI_TrackUI:GetCliTrackInfoByCurID()
  return self.C_TrackTable[self.CurTrackID]
end

function s_CSM_HRUI_TrackUI:GetCurTrackID()
  return self.CurTrackID
end

function s_CSM_HRUI_TrackUI:GetTaskModeBestRankText()
  local info = self.C_TrackTable[self.CurTrackID]
  if info and info.TaskTrackAim then
    return _SP.MultiLanguageManager:GetLanguageTransData(info.TaskTrackAim)
  else
    return ""
  end
end

function s_CSM_HRUI_TrackUI:GetItemScoreLvIconAndScoreText(IndexN, IsSizeSmall)
  local IconPath = ""
  local C_HorseRaceUI_MedalTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HorseRaceUI_MedalTable, _SP.DataManager.DataEnumTypeConfig.HorseRaceMedalType.NoMedal)
  if C_HorseRaceUI_MedalTableInfo then
    IconPath = C_HorseRaceUI_MedalTableInfo.BigMedalIconPath or ""
  end
  local ScoreText = "--:--:---"
  local TrackId = self.TrackIdTabSort[IndexN]
  local P_TrackTableInfo = self.P_TrackTable[TrackId]
  if not P_TrackTableInfo then
    _SP.Logger.LogWarn("s_CSM_HRUI_TrackUI:GetItemScoreLvIconAndScoreText: no value in Table:P_TrackTable by ID:%q", TrackId)
    return nil, ScoreText
  end
  local TrackInfoConst = self.Data_Module:GetTrackInfoConst(TrackId)
  if not TrackInfoConst then
    _SP.Logger.LogWarn("s_CSM_HRUI_TrackUI:GetItemScoreLvIconAndScoreText: get nil in SubModule HorseRace:GetTrackInfoConst(ID:%q)", TrackId)
    return nil, ScoreText
  end
  if 0 == TrackInfoConst.personal_best then
    return nil, ScoreText
  end
  ScoreText = self:GetItemScoreTextByScore(TrackInfoConst.personal_best)
  local RankVal = self.Data_Module:GetTrackBestRank(TrackId)
  local C_HorseRaceUI_MedalTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HorseRaceUI_MedalTable, RankVal)
  if C_HorseRaceUI_MedalTableInfo then
    if not IsSizeSmall then
      IconPath = C_HorseRaceUI_MedalTableInfo.BigMedalIconPath or ""
    else
      IconPath = C_HorseRaceUI_MedalTableInfo.SmallMedalIconPath or ""
    end
  end
  return IconPath, ScoreText
end

function s_CSM_HRUI_TrackUI:GetCurTrackRewardsInfo()
  local P_TrackTableInfo = self.P_TrackTable[self.CurTrackID]
  if not P_TrackTableInfo then
    _SP.Logger.LogWarn("s_CSM_HRUI_TrackUI:GetCurTrackRewardsInfo: no value in Table:P_TrackTable by ID:%q", self.CurTrackID)
    return nil
  end
  local RankVal = self.Data_Module:GetTrackBestRank(self.CurTrackID) or 0
  return P_TrackTableInfo, RankVal
end

function s_CSM_HRUI_TrackUI:GetItemScoreTextByScore(Score)
  local TempVal = math.floor(Score / 1000)
  local m = math.floor(TempVal / 60)
  local s = math.floor(TempVal % 60)
  local ms = math.floor(Score % 1000)
  return string.format("%02d:%02d:%03d", m, s, ms)
end

return s_CSM_HRUI_TrackUI
