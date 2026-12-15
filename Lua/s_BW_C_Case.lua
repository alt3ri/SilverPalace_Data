local s_BW_C_Case = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function s_BW_C_Case:OnConstruct()
  self.CaseTable = {}
  self.IsDisConnected = false
  self.CaseID2EvidenceIDList = {}
  self:InitEvidenceData()
  self.NetDataWaitingHandle = nil
  self.NetCaseDataRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_DATA.cmd, self, self.OnCaseDataResp)
  self.NetCaseUnlockRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_RECEIVE_NTF.cmd, self, self.OnCaseUnlockNotify)
  self.NetClueUnlockRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_NEW_CLUE_NTF.cmd, self, self.OnClueUnlockNotify)
  self.NetEvidenceUnlockRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_NEW_EVIDENCE_NTF.cmd, self, self.OnEvidenceUnlockNotify)
  self.NetCluePutRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_CLUE_PUT.cmd, self, self.OnCluePutOnBoardResp)
  self.NetCaseUpdateNtfEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_UPDATE_NTF.cmd, self, self.OnCaseUpdateNtf)
  self.NetCaseBackRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_BACK_RSP.cmd, self, self.OnCaseBackResp)
  self.NetCasePublishRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_PUBLISH_RSP.cmd, self, self.OnCasePublishResp)
  self.NetEvidenceExploredRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_EVIDENCE_DECRYPTED.cmd, self, self.OnEvidenceExploredResp)
  self.NetClaimRewardRspEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_CLAIM_REWARD_RSP.cmd, self, self.OnClaimRewardResp)
  self.NetCaseHideEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_HIDE_NTF.cmd, self, self.OnCaseHide)
  self.NetCaseMarkVideoPlayedEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_MARK_VIDEO_PLAYED_RSP.cmd, self, self.OnCaseVideoPlayed)
  self.NetCaseClueUnPutEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_CLUE_UNPUT_RSP.cmd, self, self.OnClueUnPut)
  self.NetCaseClueDeduceEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_CASE_CLUE_DEDUCE_RSP.cmd, self, self.OnCaseClueDeduceRsp)
  self.NetWork = self.ParentSubModule.SubSystems.CaseNetWork
end

function s_BW_C_Case:OnInitializeNetworkData(WaitingList)
  if _SP.NetWork:IsNetMode() then
    self.IsDisConnected = false
    self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnDisConnected)
    self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablished)
  end
  self:ReqCaseData(WaitingList)
end

function s_BW_C_Case:OnInitialize()
end

function s_BW_C_Case:OnUnInitialize()
  self:EndWaitingHandle()
  _SP.NetWork:UnRegisterNetHandler(self.NetCaseDataRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetCaseUnlockRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetClueUnlockRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetEvidenceUnlockRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetCluePutRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetEvidenceExploredRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetClaimRewardRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetCaseUpdateNtfEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetCaseBackRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetCasePublishRspEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetCaseHideEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetCaseMarkVideoPlayedEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetCaseClueUnPutEventID)
  _SP.NetWork:UnRegisterNetHandler(self.NetCaseClueDeduceEventID)
  if _SP.NetWork:IsNetMode() then
    if self.NetHandler_NetDisConnected then
      _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    end
    if self.NetHandler_NetEstablished then
      _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    end
  end
end

function s_BW_C_Case:_OnDisConnected()
  self.IsDisConnected = true
  self:EndWaitingHandle()
  local ClueBoardNew = _SP.ModuleManager.CurrentModule.SubModules.CaseUIModule
  if ClueBoardNew then
    if _SP.SystemFunctionController:IsGroupActive("ClueBoard") then
      ClueBoardNew:TryExitClueBoardSystem()
    end
    if _SP.SystemFunctionController:IsGroupActive("CaseBoard") then
      ClueBoardNew:TryExitCaseSystem()
    end
  end
end

function s_BW_C_Case:_OnEstablished()
  if self.IsDisConnected then
    _SP.Logger.Log("s_BW_C_Case: _OnEstablished")
    self.IsDisConnected = false
    self:ReqCaseData(nil)
  end
end

function s_BW_C_Case:InitEvidenceData()
  self.CaseID2EvidenceID = {}
  local EvidenceTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CaseEvidenceTable)
  for ID, EvidenceCfg in pairs(EvidenceTable) do
    if not self.CaseID2EvidenceIDList[EvidenceCfg.CaseID] then
      self.CaseID2EvidenceIDList[EvidenceCfg.CaseID] = {}
    end
    table.insert(self.CaseID2EvidenceIDList[EvidenceCfg.CaseID], ID)
  end
end

function s_BW_C_Case:ReqCaseData(WaitingList)
  if not self.NetWork then
    return
  end
  self.NetDataWaitingHandle = self.NetWork:ReqCaseData(WaitingList)
end

function s_BW_C_Case:EndWaitingHandle()
  if self.NetDataWaitingHandle then
    self.NetDataWaitingHandle:OnWaitingOver()
    self.NetDataWaitingHandle = nil
  end
end

function s_BW_C_Case:SwitchLocalDebugMode(bEnable)
  local NetMode = _SP.NetWork:IsNetMode()
  if bEnable and not NetMode then
    _SP.NetWork:NewConnectObj()
  end
  self.NetWork:SwitchLocalDebugMode(bEnable)
end

function s_BW_C_Case:OnCaseDataResp(MsgInfo)
  self:EndWaitingHandle()
  self.CaseTable = {}
  for _, MsgCase in pairs(MsgInfo.processing_case) do
    if not self:GetCaseConfig_P(MsgCase.case_id) then
      _SP.Logger.LogWarn("s_BW_C_Case:OnCaseDataResp, Case config is nil, CaseID = %d", MsgCase.case_id)
      return
    end
    local CaseObj = self:CreateCaseObj(MsgCase.case_id, MsgCase.finished_phase)
    if CaseObj then
      self:InitProcessingCase(CaseObj, MsgCase)
      self.CaseTable[MsgCase.case_id] = CaseObj
      CaseObj:DumpDebug()
    end
  end
end

function s_BW_C_Case:CreateCaseObj(FinCaseID, LastStage)
  local CaseCfg = self:GetCaseConfig_P(FinCaseID)
  if not CaseCfg then
    return nil
  end
  if not self.SubModuleConfig.CaseClassPath[CaseCfg.CaseType] then
    return nil
  end
  return _SP.MakeClass(self.SubModuleConfig.CaseClassPath[CaseCfg.CaseType]).New(self, FinCaseID, LastStage)
end

function s_BW_C_Case:InitProcessingCase(CaseObj, MsgCase)
  CaseObj:Clear()
  CaseObj.RewardClaimed = MsgCase.reward_claimed or false
  if MsgCase.published_phases then
    for _, phase in pairs(MsgCase.published_phases) do
      CaseObj.PublishedStages[phase] = true
    end
  end
  if MsgCase.ending_phases then
    for _, phase in pairs(MsgCase.ending_phases) do
      CaseObj.EndingStages[phase] = true
    end
  end
  if MsgCase.video_played_ids then
    for _, playid in pairs(MsgCase.video_played_ids) do
      CaseObj:MarkCaseVideoPlayed(playid)
    end
  end
  self:InitCaseCluesNetData(CaseObj, MsgCase)
  self:InitCaseEvidenceNetData(CaseObj, MsgCase)
end

function s_BW_C_Case:InitCaseCluesNetData(CaseObj, MsgCase)
  local bIsMultiEnding = CaseObj.CaseID ~= nil and self:IsCaseMultiEnding(CaseObj.CaseID)
  for _, MsgClue in pairs(MsgCase.clue_status) do
    local ClueState = MsgClue.on_slot and self.SubModuleConfig.ClueState.OnBoard or self.SubModuleConfig.ClueState.OnHand
    self:InitCaseClues(CaseObj, {
      MsgClue.clue_id
    }, ClueState)
    local ClueObj = CaseObj.Clues[MsgClue.clue_id]
    if ClueObj then
      ClueObj.NodeID = MsgClue.node_id or 0
      ClueObj.GainTime = MsgClue.gain_time
      if not bIsMultiEnding and MsgClue.on_slot then
        ClueObj.Deduced = true
      else
        ClueObj.Deduced = MsgClue.deduced or false
      end
      _SP.Logger.LogFormat("[CBN_Deduce] InitCaseCluesNetData ClueID=%d on_slot=%s deduced=%s", MsgClue.clue_id, tostring(MsgClue.on_slot), tostring(ClueObj.Deduced))
    end
  end
end

function s_BW_C_Case:InitCaseEvidenceNetData(CaseObj, MsgCase)
  for _, MsgEvidence in pairs(MsgCase.evidence_status) do
    local EvidenceState = MsgEvidence.decrypted and self.SubModuleConfig.EvidenceState.Explored or self.SubModuleConfig.EvidenceState.Exploring
    self:InitCaseEvidences(CaseObj, {
      MsgEvidence.evidence_id
    }, EvidenceState)
  end
end

function s_BW_C_Case:InitCaseClues(CaseObj, ClueIDList, State)
  for _, ClueID in pairs(ClueIDList) do
    local ClueObj = _SP.MakeClass(self.SubModuleConfig.ClueClassPath).New(CaseObj.CaseID, ClueID, State)
    CaseObj.Clues[ClueID] = ClueObj
  end
end

function s_BW_C_Case:InitCaseEvidences(CaseObj, EvidenceIDList, State)
  if not EvidenceIDList then
    return
  end
  for _, EvidenceID in pairs(EvidenceIDList) do
    local EvidenceObj = _SP.MakeClass(self.SubModuleConfig.EvidenceClassPath).New(CaseObj.CaseID, EvidenceID, State)
    CaseObj.Evidences[EvidenceID] = EvidenceObj
  end
end

function s_BW_C_Case:GetCaseConfig_P(CaseID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseTable, CaseID)
end

function s_BW_C_Case:GetCaseStageConfig_C(StageID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseStageTable, StageID)
end

function s_BW_C_Case:GetCaseStageConfig_P(StageID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseStageTable, StageID)
end

function s_BW_C_Case:GetClueConfig_P(ClueID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseClueTable, ClueID)
end

function s_BW_C_Case:GetEvidenceConfig(EvidenceID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CaseEvidenceTable, EvidenceID)
end

function s_BW_C_Case:GetCaseType(CaseID)
  local PCaseTable = self:GetCaseConfig_P(CaseID)
  return PCaseTable and PCaseTable.CaseType or _SP.DataManager.DataEnumTypeConfig.CaseType.Main
end

function s_BW_C_Case:OnCaseUnlockNotify(MsgInfo)
  local CaseCfg = self:GetCaseConfig_P(MsgInfo.case_id)
  if not CaseCfg then
    _SP.Logger.LogWarn("s_BW_C_Case:OnCaseUnlockNotify, Case config is nil, CaseID = %d", MsgInfo.case_id)
    return
  end
  local CaseObj = self:CreateCaseObj(MsgInfo.case_id, 0)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnCaseUnlockNotify, Case create failed, CaseID = %d", MsgInfo.case_id)
    return
  end
  self.CaseTable[MsgInfo.case_id] = CaseObj
  for _, ClueStatus in pairs(MsgInfo.clue_status or {}) do
    local ClueID = ClueStatus.clue_id
    local ClueObj = _SP.MakeClass(self.SubModuleConfig.ClueClassPath).New(CaseObj.CaseID, ClueID, self.SubModuleConfig.ClueState.OnHand, ClueStatus.gain_time)
    CaseObj.Clues[ClueID] = ClueObj
  end
  self:InitCaseEvidences(CaseObj, MsgInfo.evidence_ids, self.SubModuleConfig.EvidenceState.Exploring)
  _SP.Logger.LogFormat("s_BW_C_Case:OnCaseUnlockNotify, CaseID: %d", CaseObj.CaseID)
  self.ParentSubModule.Delegate_CaseUnlock:Broadcast(CaseObj.CaseID)
  local MiddlePopupModule = self:GetOtherSubModule("MiddleUpPopModule")
  if not MiddlePopupModule then
    _SP.Logger.LogWarn("s_CSM_GE_GlobalEvent:TryShowRegionUnlockPopup MiddleUpPopModule is nil")
    return
  end
  local ShowData = {
    MsgInfo.case_id,
    0,
    1
  }
  MiddlePopupModule:ShowMiddlePopUp(MiddlePopupModule.SubModuleConfig.UMGType.CaseUnlock, ShowData)
end

function s_BW_C_Case:OnClueUnlockNotify(MsgInfo)
  local ClueCfg = self:GetClueConfig_P(MsgInfo.clue_id)
  if not ClueCfg then
    _SP.Logger.LogWarn("s_BW_C_Case:OnClueUnlockNotify, Clue config is nil, ClueID = %d", MsgInfo.clue_id)
    return
  end
  local CaseObj = self:GetCaseData(ClueCfg.CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnClueUnlockNotify, CaseObj is nil, CaseID = %d, ClueID = %d", ClueCfg.CaseID, MsgInfo.clue_id)
    return
  end
  local ClueObj = _SP.MakeClass(self.SubModuleConfig.ClueClassPath).New(CaseObj.CaseID, MsgInfo.clue_id, self.SubModuleConfig.ClueState.OnHand, MsgInfo.gain_time)
  CaseObj.Clues[MsgInfo.clue_id] = ClueObj
  _SP.Logger.LogFormat("s_BW_C_Case:OnClueUnlockNotify, CaseID: %d, ClueID: %d", CaseObj.CaseID, MsgInfo.clue_id)
  self:TryOpenPreciousTip(MsgInfo.clue_id, "Clue")
  self.ParentSubModule.Delegate_ClueUnlock:Broadcast(CaseObj.CaseID, ClueObj.ClueID)
end

function s_BW_C_Case:OnEvidenceUnlockNotify(MsgInfo)
  local EvidenceCfg = self:GetEvidenceConfig(MsgInfo.evidence_id)
  if not EvidenceCfg then
    _SP.Logger.LogWarn("s_BW_C_Case:OnEvidenceUnlockNotify, Evidence config is nil, EvidenceID = %d", MsgInfo.evidence_id)
    return
  end
  local CaseObj = self:GetCaseData(EvidenceCfg.CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnEvidenceUnlockNotify, CaseObj is nil, CaseID = %d, EvidenceID = %d", EvidenceCfg.CaseID, MsgInfo.evidence_id)
    return
  end
  local EvidenceObj = _SP.MakeClass(self.SubModuleConfig.EvidenceClassPath).New(CaseObj.CaseID, MsgInfo.evidence_id, self.SubModuleConfig.EvidenceState.Exploring)
  CaseObj.Evidences[MsgInfo.evidence_id] = EvidenceObj
  _SP.Logger.LogFormat("s_BW_C_Case:OnEvidenceUnlockNotify, CaseID: %d, EvidenceID: %d", CaseObj.CaseID, MsgInfo.evidence_id)
  self:TryOpenPreciousTip(MsgInfo.evidence_id, "Evidence")
  self.ParentSubModule.Delegate_EvidenceUnlock:Broadcast(CaseObj.CaseID, MsgInfo.evidence_id)
end

function s_BW_C_Case:OnCluePutOnBoardResp(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_BW_C_Case:OnCluePutOnBoardResp error, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    return
  end
  local CaseObj = self:GetCaseData(MsgInfo.case_id)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnCluePutOnBoardResp, CaseObj is nil, CaseID = %d", MsgInfo.case_id)
    return
  end
  local OldClientStageState = CaseObj.ClientStageState
  local CopyOldClientStageState = {}
  _SP.DeepCopyTable(OldClientStageState, CopyOldClientStageState)
  local AdvancedStages = {}
  local bIsMultiEnding = self:IsCaseMultiEnding(MsgInfo.case_id)
  for _, clue in pairs(MsgInfo.clues) do
    local ClueObj = CaseObj.Clues[clue.clue_id]
    if ClueObj and not bIsMultiEnding then
      ClueObj.Deduced = true
    end
    local affectedStage = CaseObj:ChangeClueState(clue.clue_id, self.SubModuleConfig.ClueState.OnBoard)
    for _, StageID in ipairs(affectedStage) do
      AdvancedStages[StageID] = true
    end
    if ClueObj then
      ClueObj.NodeID = clue.node_id or 0
    end
    self.ParentSubModule.Delegate_CluePutOnBoard:Broadcast(CaseObj.CaseID, clue.clue_id)
  end
  local NewUnlockedStages, NewClientStageState = CaseObj:RefreshCaseInfo()
  local AdvancedStageArr = {}
  for StageID, _ in pairs(AdvancedStages) do
    AdvancedStageArr[#AdvancedStageArr + 1] = StageID
  end
  CaseObj:PushStage(MsgInfo.finished_phase, AdvancedStageArr)
  _SP.Logger.LogFormat("[CBN_STAGEADV] OnCluePutOnBoardResp CaseID=%d clueN=%d affectedCStages=%d finished_phase=%s broadcastStages=%s", CaseObj.CaseID, #(MsgInfo.clues or {}), #AdvancedStageArr, tostring(MsgInfo.finished_phase), #AdvancedStageArr > 0 and table.concat(AdvancedStageArr, ",") or "<none>")
  for _, StageID in pairs(AdvancedStageArr) do
    self.ParentSubModule.Delegate_StageAdvance:Broadcast(CaseObj.CaseID, StageID)
  end
  CaseObj:DumpDebug()
end

function s_BW_C_Case:OnCaseUpdateNtf(MsgInfo)
  local _in_case = MsgInfo.processing_case
  local CaseCfg = self:GetCaseConfig_P(_in_case.case_id)
  if not CaseCfg then
    _SP.Logger.LogWarn("s_BW_C_Case:OnCaseUpdateNtf, Case config is nil, CaseID = %d", _in_case.case_id)
    return
  end
  local CaseObj = self:GetCaseData(_in_case.case_id)
  if not CaseObj then
    CaseObj = self:CreateCaseObj(_in_case.case_id, _in_case.finished_phase)
    if not CaseObj then
      _SP.Logger.LogWarn("s_BW_C_Case:OnCaseUpdateNtf, Case create failed, CaseID = %d", _in_case.case_id)
      return
    end
  end
  self:InitProcessingCase(CaseObj, _in_case)
  self.CaseTable[_in_case.case_id] = CaseObj
  local NtfAdvancedStages = {}
  CaseObj:PushStage(_in_case.finished_phase, NtfAdvancedStages)
  CaseObj:SyncServerCaseNtf(_in_case)
  CaseObj:DumpDebug()
  if #NtfAdvancedStages > 0 then
    _SP.Logger.LogFormat("[CBN_STAGEADV] OnCaseUpdateNtf CaseID=%d finished_phase=%d broadcast=%s", CaseObj.CaseID, _in_case.finished_phase, table.concat(NtfAdvancedStages, ","))
    self:_BroadcastStageReminderForStages(CaseObj.CaseID, NtfAdvancedStages)
    for _, StageID in ipairs(NtfAdvancedStages) do
      self.ParentSubModule.Delegate_StageAdvance:Broadcast(CaseObj.CaseID, StageID)
    end
  end
  _SP.Logger.LogFormat("s_BW_C_Case:OnCaseUpdateNtf, CaseID: %d", CaseObj.CaseID)
  if MsgInfo.reminder_info and MsgInfo.reminder_info.is_reminder then
    self.ParentSubModule.Delegate_CaseReminder:Broadcast(CaseObj.CaseID, MsgInfo.reminder_info.reminder_phase)
  end
  self.ParentSubModule.Delegate_CaseUpdate:Broadcast(CaseObj.CaseID)
end

function s_BW_C_Case:ReqCaseBack(case_id, back_type)
  local CaseObj = self:GetCaseData(case_id)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqCaseBack, CaseObj is nil, CaseID = %d", case_id)
    return
  end
  self.NetWork:ReqCaseBack(case_id, back_type)
end

function s_BW_C_Case:ReqCaseBackByKind(case_id, bTraceBack)
  local kind = bTraceBack and _SP.MsgEnum.EnmCaseBackType.ENM_CASE_BACK_TYPE_TRACEBACK or _SP.MsgEnum.EnmCaseBackType.ENM_CASE_BACK_TYPE_ROLLBACK
  self:ReqCaseBack(case_id, kind)
end

function s_BW_C_Case:ReqPublishCase(case_id)
  local CaseObj = self:GetCaseData(case_id)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqPublishCase, CaseObj is nil, CaseID = %d", case_id)
    return
  end
  self.NetWork:ReqPublishCase(case_id)
end

function s_BW_C_Case:OnCaseBackResp(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_BW_C_Case:OnCaseBackResp error, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    return
  end
  local processing_case = MsgInfo.processing_case
  local CaseObj = self.CaseTable[processing_case.case_id]
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnCaseBackResp, CaseObj is nil, CaseID = %d", processing_case.case_id)
    return
  end
  local processing_case = MsgInfo.processing_case
  self:InitProcessingCase(CaseObj, processing_case)
  CaseObj:PushStageWithDirection(processing_case.finished_phase)
  CaseObj:DumpDebug()
  self.ParentSubModule.Delegate_CaseBackSuccess:Broadcast(CaseObj.CaseID)
end

function s_BW_C_Case:_BroadcastStageReminderForStages(CaseID, StageIDs)
  if not CaseID or not StageIDs then
    return
  end
  for _, StageID in ipairs(StageIDs) do
    local StageCfg_P = self:GetCaseStageConfig_P(StageID)
    if StageCfg_P and StageCfg_P.CaseID == CaseID and StageCfg_P.Reminder and 0 ~= StageCfg_P.Reminder then
      _SP.Logger.LogFormat("[CBN_REMINDER] \230\140\137P\232\161\168Reminder\232\161\165\229\143\145\232\191\155\229\186\166\230\143\144\231\164\186 CaseID=%d serverStage=%d", CaseID, StageID)
      self.ParentSubModule.Delegate_CaseReminder:Broadcast(CaseID, StageID)
    end
  end
end

function s_BW_C_Case:OnCasePublishResp(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_BW_C_Case:OnCasePublishResp error, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    return
  end
  local CaseObj = self:GetCaseData(MsgInfo.case_id)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnCasePublishResp, CaseObj is nil, CaseID = %d", MsgInfo.case_id)
    return
  end
  local AdvancedStages = CaseObj:OnStagePublish(MsgInfo)
  self:_BroadcastStageReminderForStages(CaseObj.CaseID, AdvancedStages)
  for _, StageID in ipairs(AdvancedStages) do
    self.ParentSubModule.Delegate_StageAdvance:Broadcast(CaseObj.CaseID, StageID)
  end
  CaseObj:DumpDebug()
  self.ParentSubModule.Delegate_CaseUpdate:Broadcast(CaseObj.CaseID)
end

function s_BW_C_Case:_ReqPushCase_GMOnly(CaseID, StageID)
  if not StageID then
    return
  end
  local CaseObj = self:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:_ReqPushCase_GMOnly, CaseObj is nil, CaseID = %d", CaseID)
    return
  end
  self:OnCaseUpdateNtf({
    processing_case = {
      case_id = CaseID,
      finished_phase = StageID,
      clue_status = CaseObj:ClueToProto_Debug(),
      evidence_status = {},
      published_phases = CaseObj.published_phases
    }
  })
end

function s_BW_C_Case:ReqPutClueOnBoard(ClueID, NodeID, bLockSend)
  bLockSend = nil == bLockSend and true or bLockSend
  local ClueCfg = self:GetClueConfig_P(ClueID)
  if not ClueCfg then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqPutClueOnBoard, Clue config is nil, ClueID = %d", ClueID)
    return
  end
  local CaseData = self:GetCaseData(ClueCfg.CaseID)
  if not CaseData then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqPutClueOnBoard, CaseObj is nil, CaseID = %d", ClueCfg.CaseID)
    return
  end
  self.NetWork:ReqPutClueOnBoard(ClueID, NodeID, bLockSend)
end

function s_BW_C_Case:ReqPutClueOnBoardBatch(ClueTbl, bLockSend)
  bLockSend = nil == bLockSend and true or bLockSend
  self.NetWork:ReqPutClueOnBoardBatch(ClueTbl, bLockSend)
end

function s_BW_C_Case:ReqCaseEvidenceExplored(EvidenceID)
  local EvidenceCfg = self:GetEvidenceConfig(EvidenceID)
  if not EvidenceCfg then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqCaseEvidenceExplored, Evidence config is nil, EvidenceID = %d", EvidenceID)
    return
  end
  if not self:GetCaseData(EvidenceCfg.CaseID) then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqCaseEvidenceExplored, CaseObj is nil, CaseID = %d", EvidenceCfg.CaseID)
    return
  end
  self.NetWork:ReqCaseEvidenceExplored(EvidenceID)
end

function s_BW_C_Case:ReqClaimReward(case_id)
  if not self:GetCaseData(case_id) then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqClaimReward, CaseObj is nil, CaseID = %d", case_id)
    return
  end
  self.NetWork:ReqClaimReward(case_id)
end

function s_BW_C_Case:ReqCaseMarkVideoPlayed(case_id, video_playid)
  if not self:GetCaseData(case_id) then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqCaseMarkVideoPlayed, CaseObj is nil, CaseID = %d", case_id)
    return
  end
  if not video_playid or video_playid <= 0 then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqCaseMarkVideoPlayed, invalid video_playid, CaseID = %d", case_id)
    return
  end
  self.NetWork:ReqCaseMarkVideoPlayed(case_id, video_playid)
end

function s_BW_C_Case:OnEvidenceExploredResp(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_BW_C_Case:OnEvidenceExploredResp error, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    return
  end
  local EvidenceCfg = self:GetEvidenceConfig(MsgInfo.evidence_id)
  if not EvidenceCfg then
    _SP.Logger.LogWarn("s_BW_C_Case:OnEvidenceExploredResp, Evidence config is nil, EvidenceID = %d", MsgInfo.evidence_id)
    return
  end
  local CaseObj = self:GetCaseData(EvidenceCfg.CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnEvidenceExploredResp, CaseObj is nil, CaseID = %d, EvidenceID = %d", EvidenceCfg.CaseID, MsgInfo.evidence_id)
    return
  end
  local EvidenceObj = CaseObj.Evidences[MsgInfo.evidence_id]
  if not EvidenceObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnEvidenceExploredResp, EvidenceObj is nil, CaseID = %d, EvidenceID = %d", EvidenceCfg.CaseID, MsgInfo.evidence_id)
    return
  end
  EvidenceObj.EvidenceState = self.SubModuleConfig.EvidenceState.Explored
  self.ParentSubModule.Delegate_EvidenceExplored:Broadcast(CaseObj.CaseID, EvidenceObj)
end

function s_BW_C_Case:OnClaimRewardResp(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_BW_C_Case:OnClaimRewardResp error, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    return
  end
  local CaseObj = self:GetCaseData(MsgInfo.case_id)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnClaimRewardResp, CaseObj is nil, CaseID = %d", MsgInfo.case_id)
    return
  end
  CaseObj.RewardClaimed = true
  self.ParentSubModule.Delegate_ClaimReward:Broadcast(CaseObj.CaseID, MsgInfo.reward_items)
end

function s_BW_C_Case:OnCaseHide(MsgInfo)
  local CaseObj = self:GetCaseData(MsgInfo.case_id)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnCaseHide, CaseObj is nil, CaseID = %d", MsgInfo.case_id)
    return
  end
  self.CaseTable[MsgInfo.case_id] = nil
  self.ParentSubModule.Delegate_CaseHide:Broadcast(MsgInfo.case_id)
end

function s_BW_C_Case:OnCaseVideoPlayed(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogWarn("s_BW_C_Case:OnCaseVideoPlayed error, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    return
  end
  local CaseObj = self:GetCaseData(MsgInfo.case_id)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnCaseVideoPlayed, CaseObj is nil, CaseID = %d", MsgInfo.case_id)
    return
  end
  CaseObj:MarkCaseVideoPlayed(MsgInfo.video_playid)
end

function s_BW_C_Case:ReqUnPutClueOnBoard(ClueID, bLockSend)
  local ClueCfg = self:GetClueConfig_P(ClueID)
  if not ClueCfg then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqPutClueOnBoard, Clue config is nil, ClueID = %d", ClueID)
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueUndo] ReqUnPutClueOnBoard \230\149\176\230\141\174\229\177\130\229\135\186\229\143\163 ClueID=%d -> \232\189\172\231\189\145\231\187\156\229\177\130", ClueID)
  self.NetWork:ReqUnPutClueOnBoard(ClueID, bLockSend)
end

function s_BW_C_Case:OnClueUnPut(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_BW_C_Case:OnClueUnPut error, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    return
  end
  local CaseObj = self:GetCaseData(MsgInfo.case_id)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnClueUnPut, CaseObj is nil, CaseID = %d", MsgInfo.case_id)
    return
  end
  local ClueID = MsgInfo.clue_id
  CaseObj:ChangeClueState(ClueID, self.SubModuleConfig.ClueState.OnHand)
  local ClueObj = CaseObj.Clues[ClueID]
  if ClueObj then
    ClueObj.NodeID = 0
  end
  _SP.Logger.LogFormat("[CBN_ClueUndo] OnClueUnPut CaseID=%d ClueID=%d, \230\146\164\228\184\139\230\136\144\229\138\159: on_slot->false, NodeID->0, \229\185\191\230\146\173\230\146\164\228\184\139/\228\184\138\230\157\191/\230\155\180\230\150\176", CaseObj.CaseID, ClueID)
  self.ParentSubModule.Delegate_OnCaseClueUnPut:Broadcast(CaseObj.CaseID, ClueID)
  self.ParentSubModule.Delegate_CluePutOnBoard:Broadcast(CaseObj.CaseID, ClueID)
  self.ParentSubModule.Delegate_CaseUpdate:Broadcast(CaseObj.CaseID)
end

function s_BW_C_Case:ReqCaseClueDeduce(ClueIDList)
  self.NetWork:ReqCaseClueDeduce(ClueIDList)
end

function s_BW_C_Case:OnCaseClueDeduceRsp(MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogError("s_BW_C_Case:OnCaseClueDeduceRsp error, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    return
  end
  local ClueIDs = MsgInfo.clue_ids
  local CaseID = MsgInfo.case_id
  local CaseObj = self:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("s_BW_C_Case:OnCaseClueDeduceRsp, CaseObj is nil, CaseID = %d", CaseID)
    return
  end
  local bChanged = false
  local deducedList = {}
  for _, ClueID in ipairs(ClueIDs or {}) do
    local ClueObj = CaseObj.Clues[ClueID]
    if ClueObj then
      ClueObj.Deduced = true
      deducedList[#deducedList + 1] = ClueID
      bChanged = true
    end
  end
  _SP.Logger.LogFormat("[CBN_Deduce] OnCaseClueDeduceRsp CaseID=%d \229\155\158\229\134\153 deduced=true \231\186\191\231\180\162=[%s]", CaseID, #deducedList > 0 and table.concat(deducedList, ",") or "(\230\151\160)")
  if bChanged then
    local advancedClientStages = CaseObj:ResolveAdvancedClientStages(deducedList)
    local advIds = {}
    if next(advancedClientStages) then
      for stageId, _ in pairs(advancedClientStages) do
        advIds[#advIds + 1] = stageId
      end
      table.sort(advIds)
      _SP.Logger.LogFormat("[CBN_Deduce] OnCaseClueDeduceRsp CaseID=%d \229\185\191\230\146\173\230\150\176\230\142\168\232\191\155\229\174\162\230\136\183\231\171\175\233\152\182\230\174\181=%s", CaseID, table.concat(advIds, ","))
    end
    self.ParentSubModule.Delegate_CluePutOnBoard:Broadcast(CaseID, 0)
    for _, stageId in ipairs(advIds) do
      self.ParentSubModule.Delegate_StageAdvance:Broadcast(CaseID, stageId)
    end
    if self.NetWork and self.NetWork.LocalMode then
      local CaseFakeData = self.ParentSubModule.SubSystems.CaseFakeData
      local AdvancedStage = CaseFakeData.ResolveAdvancedStageAfterDeduce(CaseObj)
      if AdvancedStage and AdvancedStage ~= (CaseObj.FinishStage or 0) then
        _SP.Logger.LogFormat("[CBN_Deduce] OnCaseClueDeduceRsp LocalMode \230\168\161\230\139\159\230\142\168\232\191\155 CaseID=%d finishStage=%d -> %d", CaseID, CaseObj.FinishStage or 0, AdvancedStage)
        local SimClueStatus = {}
        for ClueID, ClueObj in pairs(CaseObj.Clues) do
          SimClueStatus[#SimClueStatus + 1] = {
            clue_id = ClueID,
            on_slot = ClueObj.ClueState == self.SubModuleConfig.ClueState.OnBoard,
            node_id = ClueObj.NodeID or 0,
            gain_time = ClueObj.GainTime or 0,
            deduced = ClueObj.Deduced or false
          }
        end
        local SimEvidenceStatus = {}
        for EvidenceID, EvidenceObj in pairs(CaseObj.Evidences or {}) do
          SimEvidenceStatus[#SimEvidenceStatus + 1] = {
            evidence_id = EvidenceID,
            decrypted = EvidenceObj.EvidenceState == self.SubModuleConfig.EvidenceState.Explored
          }
        end
        self:OnCaseUpdateNtf({
          processing_case = {
            case_id = CaseID,
            finished_phase = AdvancedStage,
            clue_status = SimClueStatus,
            evidence_status = SimEvidenceStatus,
            published_phases = CaseObj.published_phases
          }
        })
        return
      end
    end
    if #advIds > 0 then
      self.ParentSubModule.Delegate_CaseUpdate:Broadcast(CaseID)
    end
  end
end

function s_BW_C_Case:GetCaseData(CaseID)
  return self.CaseTable[CaseID]
end

function s_BW_C_Case:GetCaseList()
  return _SP.SPUtil.map2array(self.CaseTable)
end

function s_BW_C_Case:CountUnlockedCasesOfType(CaseID)
  if not CaseID or 0 == CaseID then
    return 0
  end
  local CaseType = self:GetCaseType(CaseID)
  local Count = 0
  for _, CaseObj in ipairs(self:GetCaseList() or {}) do
    if self:GetCaseType(CaseObj.CaseID) == CaseType then
      Count = Count + 1
    end
  end
  return Count
end

function s_BW_C_Case:IsFinishCase(CaseID)
  local CaseObj = self:GetCaseData(CaseID)
  return CaseObj and CaseObj:IsFinished() or false
end

function s_BW_C_Case:IsFinishCaseByObj(CaseObj)
  return CaseObj:IsFinished()
end

function s_BW_C_Case:IsCaseMultiEnding(CaseID)
  local P_CaseConfig = self:GetCaseConfig_P(CaseID)
  if P_CaseConfig and P_CaseConfig.MultiEnding then
    return 1 == P_CaseConfig.MultiEnding
  end
  return false
end

function s_BW_C_Case:GetCaseEvidenceList(CaseID)
  local CaseObj = self:GetCaseData(CaseID)
  if not CaseObj then
    return {}
  end
  return _SP.SPUtil.map2array(CaseObj.Evidences)
end

function s_BW_C_Case:_IsCaseStageFinishedFakeDataOnly(CaseObj, StageID)
  if 0 == StageID then
    return true
  end
  local PCaseStageConfig = self:GetCaseStageConfig_P(StageID)
  if not PCaseStageConfig then
    return false
  end
  local CluePutted = true
  for _, _clueID in ipairs(PCaseStageConfig.ClueIDList or {}) do
    local _clue = CaseObj.Clues and CaseObj.Clues[_clueID]
    if not _clue or 2 ~= _clue.ClueState or not _clue.Deduced then
      CluePutted = false
      break
    end
  end
  return CluePutted and PCaseStageConfig.StageAdvanceType == _SP.DataManager.DataEnumTypeConfig.CaseStageAdvanceType.Auto
end

function s_BW_C_Case:TryOpenPreciousTip(id, TipTypeName)
  local PreciousModule = self:GetOtherSubModule("ItemsidePanel")
  if not PreciousModule then
    _SP.Logger.LogWarn("s_BW_C_Case:TryOpenPreciousTip, PreciousModule is nil")
    return
  end
  local PreciousInfo = {
    id = id,
    TipType = PreciousModule.SubModuleConfig.PreciousItemType[TipTypeName]
  }
  PreciousModule:PushNewSideTip({PreciousInfo})
end

return s_BW_C_Case
