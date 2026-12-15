local s_BW_C_NetWork = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_C_NetWork:OnConstruct()
  self.LocalMode = false
end

function s_BW_C_NetWork:SwitchLocalDebugMode(bEnable)
  self.LocalMode = bEnable
end

function s_BW_C_NetWork:ReqCaseData(WaitingList)
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    return nil
  end
  if self.LocalMode then
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_DATA, {}, false)
  if WaitingList then
    return WaitingList:RegisterWaitingList("s_BW_C_Case_ReqCaseData")
  end
  return nil
end

function s_BW_C_NetWork:FakePutResponse(CaseSubsystem, ClueID, ClueCfg)
  local CaseObj = CaseSubsystem:GetCaseData(ClueCfg.CaseID)
  if not CaseObj then
    return 0
  end
  local StageNode = CaseObj:GetStageNode_P(CaseObj.FinishStage)
  local FinishedStageID = 0
  local Protector = 0
  local AdvancedStageIDs = {}
  CaseObj:ChangeClueState(ClueID, 2)
  local CaseFakeData = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.CaseFakeData
  CaseFakeData.ApplyDeducedDefaultOnPut(CaseObj, ClueID)
  while StageNode do
    Protector = Protector + 1
    if Protector > 100 then
      return 0
    end
    local IsStageFinished = CaseSubsystem:_IsCaseStageFinishedFakeDataOnly(CaseObj, StageNode.StageID)
    if not IsStageFinished and CaseObj.FinishStage ~= StageNode.StageID then
      break
    end
    FinishedStageID = StageNode.StageID
    AdvancedStageIDs[#AdvancedStageIDs + 1] = StageNode.StageID
    if not StageNode.NextStages then
      break
    end
    local stage_matched = false
    for _, NextStage in ipairs(StageNode.NextStages) do
      if CaseSubsystem:_IsCaseStageFinishedFakeDataOnly(CaseObj, NextStage.StageID) then
        StageNode = NextStage
        stage_matched = true
        break
      end
    end
    if not stage_matched then
      break
    end
  end
  _SP.Logger.LogFormat("[CBN_STAGEADV] FakePutResponse CaseID=%d ClueID=%d oldFinishStage=%s -> finished_phase=%s", ClueCfg.CaseID, ClueID, tostring(CaseObj.FinishStage), tostring(FinishedStageID or 0))
  CaseFakeData.SimulateCaseReminderIfNeeded(ClueCfg.CaseID, AdvancedStageIDs)
  return FinishedStageID or 0
end

function s_BW_C_NetWork:ReqPutClueOnBoard(ClueID, NodeID, bLockSend)
  local req = {
    clues = {
      {
        clue_id = ClueID,
        node_id = NodeID or 0
      }
    }
  }
  if self.LocalMode then
    local CaseSubsystem = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
    local CaseFakeData = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.CaseFakeData
    local ClueCfg = CaseSubsystem:GetClueConfig_P(ClueID)
    local FinishedStage = self:FakePutResponse(CaseSubsystem, ClueID, ClueCfg)
    local StageCtx = CaseFakeData.ResolveOnBoardStageID(ClueCfg.CaseID, ClueID) or FinishedStage
    local FakeResponse = {
      id = _SP.MsgInfo.MsgType.SC_CASE_CLUE_PUT.cmd,
      msg = {
        result = 0,
        clues = {
          {
            clue_id = ClueID,
            node_id = CaseFakeData.GetClueNodeID(ClueCfg.CaseID, ClueID, StageCtx)
          }
        },
        case_id = ClueCfg.CaseID,
        finished_phase = FinishedStage
      }
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_CLUE_PUT, req, bLockSend, true, FakeResponse)
    return
  end
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqPutClueOnBoard, NetMode is nil")
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_CLUE_PUT, req, bLockSend)
end

function s_BW_C_NetWork:ReqPutClueOnBoardBatch(ClueTbl, bLockSend)
  if self.LocalMode then
    local CaseSubsystem = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
    local CaseFakeData = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.CaseFakeData
    for ClueID, NodeID in pairs(ClueTbl) do
      local ClueCfg = CaseSubsystem:GetClueConfig_P(ClueID)
      local dummyreq = {
        clues = {
          {clue_id = ClueID, node_id = NodeID}
        }
      }
      local FinishedStage = self:FakePutResponse(CaseSubsystem, ClueID, ClueCfg)
      local StageCtx = CaseFakeData.ResolveOnBoardStageID(ClueCfg.CaseID, ClueID) or FinishedStage
      local FakeResponse = {
        id = _SP.MsgInfo.MsgType.SC_CASE_CLUE_PUT.cmd,
        msg = {
          result = 0,
          clues = {
            {
              clue_id = ClueID,
              node_id = CaseFakeData.GetClueNodeID(ClueCfg.CaseID, ClueID, StageCtx)
            }
          },
          case_id = ClueCfg.CaseID,
          finished_phase = FinishedStage
        }
      }
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_CLUE_PUT, dummyreq, bLockSend, true, FakeResponse)
    end
    return
  end
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqPutClueOnBoard, NetMode is nil")
    return
  end
  local req = {
    clues = {}
  }
  for ClueID, NodeID in pairs(ClueTbl) do
    table.insert(req.clues, {clue_id = ClueID, node_id = NodeID})
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_CLUE_PUT, req, bLockSend)
end

function s_BW_C_NetWork:ReqCaseBack(case_id, back_type)
  if self.LocalMode then
    local CaseSubsystem = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
    local CaseFakeData = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.CaseFakeData
    local CaseCfg = CaseSubsystem:GetCaseConfig_P(case_id)
    if not CaseCfg then
      return
    end
    local CaseObj = CaseSubsystem:GetCaseData(case_id)
    if not CaseCfg.SaveStage or 0 == #CaseCfg.SaveStage then
      return
    end
    local saveSid = 0
    for _, saveStageId in ipairs(CaseCfg and CaseCfg.SaveStage or {}) do
      if CaseObj and CaseObj:IsStageFinished(saveStageId) then
        saveSid = saveStageId
      end
    end
    if 0 == saveSid then
      return
    end
    local FakeResponse = {
      id = _SP.MsgInfo.MsgType.SC_CASE_BACK_RSP.cmd,
      msg = {
        result = 0,
        back_type = back_type,
        processing_case = {
          case_id = case_id,
          finished_phase = saveSid,
          clue_status = CaseFakeData.GetStageClues(case_id, saveSid),
          evidence_status = {},
          published_phases = {},
          ending_phases = {},
          reward_claimed = false,
          video_played = false
        }
      }
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_BACK_REQ, {case_id = case_id, back_type = back_type}, true, true, FakeResponse)
    return
  end
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqCaseBack, NetMode is nil")
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_BACK_REQ, {case_id = case_id, back_type = back_type}, true)
end

function s_BW_C_NetWork:ReqPublishCase(case_id)
  if self.LocalMode then
    local CaseSubsystem = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
    local CaseData = CaseSubsystem:GetCaseData(case_id)
    local CurrentStage = CaseData and CaseData:GetStageNode_P(CaseData.FinishStage) or nil
    local FakeResponse = {
      id = _SP.MsgInfo.MsgType.SC_CASE_PUBLISH_RSP.cmd,
      msg = {
        result = 0,
        case_id = case_id,
        already_published = false,
        publish_phase = CurrentStage and (CurrentStage.NextStages and CurrentStage.NextStages[1].StageID or CurrentStage.StageID) or 0
      }
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_PUBLISH_REQ, {case_id = case_id}, true, true, FakeResponse)
    return
  end
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqPublishCase, NetMode is nil")
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_PUBLISH_REQ, {case_id = case_id}, true)
end

function s_BW_C_NetWork:ReqCaseEvidenceExplored(EvidenceID)
  if self.LocalMode then
  end
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqCaseEvidenceExplored, NetMode is nil")
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_EVIDENCE_DECRYPTED, {evidence_id = EvidenceID}, true)
end

function s_BW_C_NetWork:ReqClaimReward(case_id)
  if self.LocalMode then
    local CaseSubsystem = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
    local CaseFakeData = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.CaseFakeData
    local CaseCfg = CaseSubsystem:GetCaseConfig_P(case_id)
    local CaseObj = CaseSubsystem:GetCaseData(case_id)
    if not CaseCfg or not CaseObj then
      return
    end
    if not CaseObj:IsFinished() then
      _SP.Logger.LogWarn("s_BW_C_Case:ReqClaimReward, Case is not finished, case_id:" .. tostring(case_id))
      return
    end
    local FakeResponse = {
      id = _SP.MsgInfo.MsgType.SC_CASE_CLAIM_REWARD_RSP.cmd,
      msg = {
        result = 0,
        case_id = case_id,
        reward_items = {
          {item_id = 1001, count = 2},
          {item_id = 1002, count = 1}
        }
      }
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_CLAIM_REWARD_REQ, {case_id = case_id}, true, true, FakeResponse)
    return
  end
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqClaimReward, NetMode is nil")
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_CLAIM_REWARD_REQ, {case_id = case_id}, true)
end

function s_BW_C_NetWork:ReqCaseMarkVideoPlayed(case_id, video_playid)
  if self.LocalMode then
    local CaseSubsystem = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
    local FakeResponse = {
      id = _SP.MsgInfo.MsgType.SC_CASE_MARK_VIDEO_PLAYED_RSP.cmd,
      msg = {
        result = 0,
        case_id = case_id,
        video_playid = video_playid
      }
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_MARK_VIDEO_PLAYED_REQ, {case_id = case_id, video_playid = video_playid}, true, true, FakeResponse)
    return
  end
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqCaseMarkVideoPlayed, NetMode is nil")
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_MARK_VIDEO_PLAYED_REQ, {case_id = case_id, video_playid = video_playid}, false)
end

function s_BW_C_NetWork:ReqUnPutClueOnBoard(ClueID, bLockSend)
  if self.LocalMode then
    local CaseSubsystem = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
    local ClueCfg = CaseSubsystem:GetClueConfig_P(ClueID)
    if not ClueCfg then
      _SP.Logger.LogWarn("s_BW_C_NetWork:ReqUnPutClueOnBoard LocalMode ClueCfg nil ClueID=%d", ClueID)
      return
    end
    _SP.Logger.LogFormat("[CBN_ClueUndo] ReqUnPutClueOnBoard LocalMode \229\129\135\229\147\141\229\186\148 ClueID=%d CaseID=%d", ClueID, ClueCfg.CaseID)
    local FakeResponse = {
      id = _SP.MsgInfo.MsgType.SC_CASE_CLUE_UNPUT_RSP.cmd,
      msg = {
        result = 0,
        clue_id = ClueID,
        case_id = ClueCfg.CaseID
      }
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_CLUE_UNPUT_REQ, {clue_id = ClueID}, bLockSend or false, true, FakeResponse)
    return
  end
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqUnPutClueOnBoard, NetMode is nil")
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueUndo] ReqUnPutClueOnBoard \231\156\159\229\174\158\229\143\145\229\140\133 ClueID=%d", ClueID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_CLUE_UNPUT_REQ, {clue_id = ClueID}, bLockSend or false)
end

function s_BW_C_NetWork:ReqCaseClueDeduce(ClueIDList)
  if self.LocalMode then
    local CaseSubsystem = _SP.ModuleManager:GetSubModule("CaseModule").SubSystems.Case
    local CaseID = 0
    local FirstClueCfg = ClueIDList and ClueIDList[1] and CaseSubsystem:GetClueConfig_P(ClueIDList[1])
    if FirstClueCfg then
      CaseID = FirstClueCfg.CaseID
    end
    _SP.Logger.LogFormat("[CBN_Deduce] ReqCaseClueDeduce LocalMode \229\129\135\229\147\141\229\186\148 CaseID=%d ClueIDs=%s", CaseID, ClueIDList and table.concat(ClueIDList, ",") or "nil")
    local FakeResponse = {
      id = _SP.MsgInfo.MsgType.SC_CASE_CLUE_DEDUCE_RSP.cmd,
      msg = {
        result = 0,
        clue_ids = ClueIDList,
        case_id = CaseID
      }
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_CLUE_DEDUCE_REQ, {clue_ids = ClueIDList}, true, true, FakeResponse)
    return
  end
  local NetMode = _SP.NetWork:IsNetMode()
  if not NetMode then
    _SP.Logger.LogWarn("s_BW_C_Case:ReqUnPutClueOnBoard, NetMode is nil")
    return
  end
  _SP.Logger.LogFormat("[CBN_Deduce] ReqCaseClueDeduce \231\156\159\229\174\158\229\143\145\229\140\133 ClueIDs=%s", ClueIDList and table.concat(ClueIDList, ",") or "nil")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CASE_CLUE_DEDUCE_REQ, {clue_ids = ClueIDList}, true)
end

return s_BW_C_NetWork
