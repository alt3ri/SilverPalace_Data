local SM_Common_BalatroCommon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
local RunStatusMap = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum").EnmBalatroRunStatus
SM_Common_BalatroCommon.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BalatroCommon/SMC_Common_BalatroCommon"):New()
SM_Common_BalatroCommon.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BalatroCommon/SL_Common_BalatroCommon"):New()

function SM_Common_BalatroCommon:OnConstruct(MainModuleConfig)
end

function SM_Common_BalatroCommon:OnInitialize(MainModuleConfig)
  self.PauseWidgetName = nil
end

function SM_Common_BalatroCommon:OnUnInitialize()
end

function SM_Common_BalatroCommon:GetPopupSystem()
  if self.PopupSystem then
    return self.PopupSystem
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BagConsumeItemPop : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not self.PopupSystem then
    _SP.Logger.LogWarn("c_UMG_BagConsumeItemPop : PopupSystem is nil")
    return
  end
  return self.PopupSystem
end

function SM_Common_BalatroCommon:ShowBalatroQuitDialog()
  local PopupSystem = self:GetPopupSystem()
  if not PopupSystem then
    return false
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1690000097)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1690000098)
  args.confirmCallBack = self.ReqBalatroQuit
  args.cancelCallBack = self.CancelQuit
  args.isNotShowClose = true
  args.luaObject = self
  PopupSystem:OnOpenDialog(args)
end

function SM_Common_BalatroCommon:GetMaxRoundAndHellMaxRoundByFieldID(fieldID)
  if not fieldID or fieldID <= 0 then
    _SP.Logger.LogWarn(self.LOG_TAG .. " GetMaxRoundAndHellMaxRoundByFieldID invalid fieldID=" .. tostring(fieldID))
    return 0, 0
  end
  local fieldTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BalatroPVEFieldTable)
  if not fieldTable then
    _SP.Logger.LogCfgError("P_BalatroPVEFieldTable", nil, nil, "%s GetMaxRoundAndHellMaxRoundByFieldID PVEFieldTable not loaded", self.LOG_TAG)
    return 0, 0
  end
  local levelRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPVELevelTable, fieldID)
  if not levelRow then
    _SP.Logger.LogCfgError("P_BalatroPVELevelTable", fieldID, nil, "%s GetMaxRoundAndHellMaxRoundByFieldID fieldID=%d not found", self.LOG_TAG, fieldID)
    return 0, 0
  end
  local NormalMaxRound = 0
  for _, row in pairs(fieldTable) do
    if row.FieldID == fieldID and NormalMaxRound < row.RoundIndex then
      NormalMaxRound = row.RoundIndex
    end
  end
  local bHasHellMode = levelRow.HellStartRoundIndex and levelRow.HellStartRoundIndex > 0
  local HellMaxRound = 0
  if bHasHellMode then
    HellMaxRound = NormalMaxRound
    NormalMaxRound = levelRow.HellStartRoundIndex - 1
  end
  return NormalMaxRound, HellMaxRound
end

function SM_Common_BalatroCommon:ShowSettlementUI(gamecontroller, isWin, failReason, opts)
  local CurrentRound = gamecontroller and gamecontroller:GetRound() or 0
  local RunStatus = gamecontroller and gamecontroller:GetGameState()
  local CompletedRound = (RunStatus == RunStatusMap.BALATRO_RUN_STATUS_WIN or RunStatus == RunStatusMap.BALATRO_RUN_STATUS_HELL_GATEWAY) and CurrentRound or CurrentRound - 1
  local MaxRewardTime = gamecontroller and gamecontroller:GetRoundRewardTimes(CompletedRound, true) or 0
  local LevelID = gamecontroller and gamecontroller.LevelId or 0
  local MaxRound, HellMaxRound = self:GetMaxRoundAndHellMaxRoundByFieldID(LevelID)
  local IsHellMode = CurrentRound > MaxRound
  local bFirstPass = false
  if (IsHellMode or isWin) and LevelID > 0 then
    local logicDriver = self:_GetBalatroLogicDriver()
    if logicDriver and logicDriver.IsLevelPassed then
      bFirstPass = not logicDriver:IsLevelPassed(LevelID)
    end
  end
  if nil == failReason then
    failReason = isWin and _SP.MsgEnum.EnmBalatroFailReason.BALATRO_FAIL_REASON_NONE or _SP.MsgEnum.EnmBalatroFailReason.BALATRO_FAIL_REASON_LOW_SCORE
  end
  local data = {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Balatro,
    LevelID = LevelID,
    RoundNum = CurrentRound,
    bWin = IsHellMode or isWin,
    bFirstPass = bFirstPass,
    FailReason = failReason,
    MaxBoxNum = MaxRewardTime,
    HighestScore = gamecontroller and gamecontroller:GetMaxHandScore() or 0,
    PlayedHands = gamecontroller and gamecontroller:GetPlayedHandsRecord() or {},
    JokerSlots = gamecontroller and gamecontroller:GetJokerSlots() or {},
    bNormalSegmentOnly = opts and opts.bNormalSegmentOnly and true or false
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("IntelSettlementUI", data, "Balatro")
end

function SM_Common_BalatroCommon:ShowPauseUI(WidgetName)
  local PauseTypeRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CommonPause, _SP.DataManager.DataEnumTypeConfig.PauseType.Balatro)
  if not PauseTypeRow then
    return
  end
  self.PauseWidgetName = WidgetName
  local Param = {
    PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.Balatro,
    LuaObject = self,
    PauseButtonCallback = self.PauseButtonCallBack
  }
  if PauseTypeRow.InputActionList then
    Param.InputActionList = PauseTypeRow.InputActionList
  end
  _SP.SystemFunctionController:SwitchMutexGroup("ConfirmAndPauseUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "PauseUI", {PauseParam = Param})
end

function SM_Common_BalatroCommon:PauseButtonCallBack(PauseButtonEnum)
  if PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Save then
    self:ShowBalatroQuitDialog()
  elseif PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Continue then
    local BalatroSM = self:GetOtherSubModule("Balatro")
    if BalatroSM then
      local BalatroView = BalatroSM:GetViewModel()
      if BalatroView then
        BalatroView:OpenWidget(self.PauseWidgetName)
      end
    end
  elseif PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    local BalatroSM = self:GetOtherSubModule("Balatro")
    if BalatroSM then
      local bIsWin = false
      local failReason = _SP.MsgEnum.EnmBalatroFailReason.BALATRO_FAIL_REASON_GIVE_UP
      local BalatroEntranceSM = self:GetOtherSubModule("BalatroEntrance")
      if BalatroEntranceSM then
        local runInfo = BalatroEntranceSM:GetBalatroSettlementParams()
        bIsWin = runInfo.bWin
        failReason = runInfo.FailReason
      else
        _SP.Logger.LogWarn("SM_Common_BalatroCommon:PauseButtonCallBack : BalatroEntranceSM is nil")
      end
      local BalatroView = BalatroSM:GetViewModel()
      if BalatroView then
        BalatroView:CloseWidget("UMG_Balatro_Run")
      end
      self:ShowSettlementUI(BalatroSM:GetCurGameController(), bIsWin, failReason)
    else
      _SP.Logger.LogWarn("SM_Common_BalatroCommon:PauseButtonCallBack : BalatroSM is nil")
    end
  end
end

function SM_Common_BalatroCommon:CancelQuit()
end

function SM_Common_BalatroCommon:_GetBalatroLogicDriver()
  local BalatroSM = self:GetOtherSubModule("Balatro")
  if BalatroSM then
    return BalatroSM:GetLogicDriver()
  end
  return nil
end

function SM_Common_BalatroCommon:ReqBalatroQuit()
  local LogicDriver = self:_GetBalatroLogicDriver()
  if LogicDriver then
    LogicDriver:Req_BalatroQuit()
    return
  end
  if not _SP.NetWork:IsNetMode() then
    local msg = {result = 0}
    local response = {
      id = _SP.MsgInfo.MsgType.SC_BALATRO_QUIT_RSP.cmd,
      msg = msg
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_QUIT_REQ, {}, false, true, response)
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_QUIT_REQ, {}, false)
end

function SM_Common_BalatroCommon:ReqBalatroEnd(claim_count, fail_reason, runInfo)
  local LogicDriver = self:_GetBalatroLogicDriver()
  if LogicDriver then
    LogicDriver:Req_BalatroEnd(claim_count, fail_reason)
    return
  end
  if runInfo and runInfo.client_snapshot then
    local ClientProto = require("Module/CommonSubModule/SubModule_Balatro/SM_Balatro_ClientProto")
    local params = ClientProto.BuildTrackParamsFromSnapshot(runInfo.client_snapshot, runInfo.level_id or 0, runInfo.round_index or 0, runInfo.gold or 0, runInfo.run_uid or 0)
    ClientProto.ReportPlayEndSettlement(params)
  end
  if not _SP.NetWork:IsNetMode() then
    local msg = {
      result = 0,
      first_pass_rewards = {},
      repeated_rewards = {
        {item_id = 770002, count = 100},
        {item_id = 21100002, count = 1},
        {item_id = 13000005, count = 50},
        {item_id = 1, count = 2000}
      }
    }
    local response = {
      id = _SP.MsgInfo.MsgType.SC_BALATRO_END_RSP.cmd,
      msg = msg
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_END_REQ, {}, false, true, response)
    return
  end
  local reqBody = {
    repeated_claim_count = claim_count,
    fail_reason = fail_reason or 0
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BALATRO_END_REQ, reqBody, true)
end

return SM_Common_BalatroCommon
