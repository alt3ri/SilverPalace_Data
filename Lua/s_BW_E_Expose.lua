local s_BW_E_Expose = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_E_Expose:OnConstruct(ParentSubModule, WaitingList)
  self.TimerMap = {}
  self.MaxObserveProgress = 100
  self.CurrentTraceDistance = -1
  self.CurrentObserveHumanFlowID = -1
  self.Delegate_OnObserveStart = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnObserveEnd = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_ObserveTextShow = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_ObserveTextHide = _SP.DeclarationUtil.LuaDelegate()
  self.MultiCastDelegate_OnProgressReachMax = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:ResetObserveInfo()
  self.StateStack = {}
  self.ObserveInfoTable = {}
  self.NPCEnterBattleCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCEnterBattleConfigTable)
  self.ExposeInfoCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ExposeInfoTable)
  self.NPCGroupCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCGroupTable)
  self.NPCCareerCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCCareerTable)
  self.NPCDescCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCDescTable)
  self.BarrageGroupCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCObserveBarrageGroup)
  self.BarrageCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCObserveBarrage)
  self.SubRegionCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SubRegionData)
  self.PlotGroupTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PlotGroupTable)
  self.PlotNameTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PlotNameTable)
  self.PlotDescTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PlotDescTable)
  self.PlotBarrageGroupTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PlotObserveBarrageGroup)
  self.PlotBarrageTbl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PlotObserveBarrage)
end

function s_BW_E_Expose:ResetObserveInfo()
  self.CurrentObserveInfo = nil
  self.CurrentObserveDistance = 0
  self.CurrentObserveTimer = 0
  self.ElapsedTime = 0
  self.CanExecute = true
  _SP.Logger.Log("s_BW_E_Expose:ResetObserveInfo")
end

function s_BW_E_Expose:OnInitialize(WaitingList)
  self.OnNPCMarkExpiredHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMarkExpired, self, self.CPPCallBack_OnNPCMarkExpired)
  self.TurnTime_TurnMinCreateTime = math.floor(self:FindObserveConstConfig("TurnTime_TurnMinCreateTime") or 10)
  self.TurnTime_TurnMaxCreateTime = math.floor(self:FindObserveConstConfig("TurnTime_TurnMaxCreateTime") or 1000)
  self.TurnTime_TurnTimeCreateChaos = math.floor(self:FindObserveConstConfig("TurnTime_TurnTimeCreateChaos") or 50)
  self.TurnWeight_SameSeatWeightReduceNumber = math.floor(self:FindObserveConstConfig("TurnWeight_SameSeatWeightReduceNumber") or 100)
  self.TurnTime_BarrageMinShowTime = math.floor(self:FindObserveConstConfig("TurnTime_BarrageMinShowTime") or 500)
  self.TurnTime_OneTurnTime = math.floor(self:FindObserveConstConfig("TurnTime_OneTurnTime") or 600)
  self.MinObserveTurnBarrage = self:FindObserveConstConfig("MinObserveTurnBarrage")
  self.MaxObserveTurnBarrage = self:FindObserveConstConfig("MaxObserveTurnBarrage")
  self.MinObserveTurn = self:FindObserveConstConfig("MinObserveTurn")
  self.MaxObserveTurn = self:FindObserveConstConfig("MaxObserveTurn")
  self.CareerBarrageGenNum = self:FindObserveConstConfig("CareerBarrageGenNum")
  self.SubRegionBarrageGenNum = self:FindObserveConstConfig("SubRegionBarrageGenNum")
  self.DescBarrageGenNum = self:FindObserveConstConfig("DescBarrageGenNum")
  self.ObserveTextID = self:FindObserveConstConfig("ObserveTextID")
  self.PostProcessSensorWidth = tonumber(self:FindObserveConstConfig("PostProcessSensorWidth") or 0.3)
  self.FocusModule = self:GetOtherSubModule("FocusSubModule")
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  self.ExposeBattleDataSys = self:GetSubModuleOtherSystem("ExposeBattleData")
  self.BindBattleDataUpdate = self.ExposeBattleDataSys.Delegate_OnSubRegionDataUpdate:Register(self, self.OnSubRegionDataUpdate)
end

function s_BW_E_Expose:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.OnNPCMarkExpiredHandle)
  if self.BindBattleDataUpdate then
    self.ExposeBattleDataSys.Delegate_OnSubRegionDataUpdate:UnRegister(self.BindBattleDataUpdate)
    self.BindBattleDataUpdate = nil
  end
end

function s_BW_E_Expose:ObserveTick(DeltaTime)
  local Distance = self.FocusModule:GetSubModuleSystem("TraceChecker").CurrentFocusDistance or 0
  self.CurrentObserveDistance = Distance
  if not self.CurrentObserveInfo then
    _SP.Logger.LogWarn("s_BW_E_Expose:TickCreateShowBarrage self.CurrentObserveInfo is nil")
    return
  end
  local PostProcessingSubModule = self:GetOtherSubModule("PostProcessing")
  if nil ~= PostProcessingSubModule then
    PostProcessingSubModule:RequestDOFEffectForOtherSystem(true, self.PostProcessSensorWidth, self.CurrentObserveDistance)
  end
  self:TickCreateShowBarrage(DeltaTime)
  self:TickDestroyHideBarrage(DeltaTime)
  self.CurrentObserveTimer = self.CurrentObserveTimer + DeltaTime
  if self.CurrentObserveInfo:TickProgress(DeltaTime) then
    if self.CurrentObserveInfo:IsProgressReachMax() then
      local HumanFlowID = self.CurrentObserveInfo.HumanFlowID
      self.ObserveInfoTable[HumanFlowID] = self.CurrentObserveInfo
      self.MultiCastDelegate_OnProgressReachMax:Broadcast(HumanFlowID, self.CurrentObserveInfo.NPCMarkType)
      if self.CurrentObserveInfo:IsMonsterNPC() then
        self:SetCanExposeMonster(true)
      end
    end
  else
    _SP.AudioUtil.PlayAudioAt2DSync(self.SubModuleConfig.AudioEventIDMap.AKE_Stop_Sys_UI_Interact_Screen_Unmask_PCT_LP)
  end
end

function s_BW_E_Expose:CheckCanExposeMonster(...)
  return self.CurrentObserveInfo:IsProgressReachMax() and self.CurrentObserveInfo:IsMonsterNPC()
end

function s_BW_E_Expose:IsProgressReachMax()
  return self.CurrentObserveInfo:IsProgressReachMax()
end

function s_BW_E_Expose:GetCurrentObserveInfo()
  return self.CurrentObserveInfo
end

function s_BW_E_Expose:IsObserveMonster()
  return self.CurrentObserveInfo:IsMonsterNPC()
end

function s_BW_E_Expose:IsObservePlot()
  return self.CurrentObserveInfo:IsPlotNPC()
end

function s_BW_E_Expose:GetObserveInfo(HumanFlowID)
  return self.ObserveInfoTable[HumanFlowID]
end

function s_BW_E_Expose:TickCreateShowBarrage(DeltaTime)
  local ShowBarrageInfoList = {}
  if self.CanExecute then
    for TurnID, TurnInfo in ipairs(self.CurrentObserveInfo.TurnList) do
      if TurnID == self.CurrentObserveInfo.TurnID then
        for _, BarrageInfo in pairs(TurnInfo.BarrageList) do
          table.insert(ShowBarrageInfoList, BarrageInfo)
        end
      end
    end
  end
  if 0 == _SP.SPUtil.CountTableNum(ShowBarrageInfoList) then
    return
  end
  self.CanExecute = false
  self.Delegate_ObserveTextShow:ExecuteIfBind(ShowBarrageInfoList, self.CurrentObserveInfo.TurnID)
end

function s_BW_E_Expose:ProgressUpGrade(Progress)
  self.CurrentObserveInfo:AdvanceProgress(Progress)
end

function s_BW_E_Expose:SetTurnFinish(TurnID)
  if self.CurrentObserveInfo.TurnID == TurnID then
    self.CurrentObserveInfo:TurnFinish()
    self.CanExecute = true
    _SP.Logger.LogWithGFrameNumber("s_BW_E_Expose:SetTurnFinish TurnID: %s", tostring(TurnID))
  end
end

function s_BW_E_Expose:GetMaxTurnID()
  return #self.CurrentObserveInfo.TurnList
end

function s_BW_E_Expose:GetProgress()
  return self.CurrentObserveInfo.CurrentProgress
end

function s_BW_E_Expose:TickDestroyHideBarrage(DeltaTime)
  local NextTimer = self.CurrentObserveTimer + DeltaTime
  local HideBarrageList = {}
  for _, TurnInfo in ipairs(self.CurrentObserveInfo.TurnList) do
    for _, BarrageInfo in pairs(TurnInfo.BarrageList) do
      local EndTime = BarrageInfo.EndShowTime / 1000
      if EndTime > self.CurrentObserveTimer and NextTimer >= EndTime then
        table.insert(HideBarrageList, BarrageInfo)
      end
    end
  end
  self:DestroyHideBarrage(HideBarrageList)
end

function s_BW_E_Expose:DestroyHideBarrage(HideBarrageList)
  for i = 1, #HideBarrageList do
    local BarrageInfo = HideBarrageList[i]
    self.Delegate_ObserveTextHide:ExecuteIfBind(BarrageInfo)
  end
end

function s_BW_E_Expose:SetCanExposeMonster(bCanExpose)
  if true == bCanExpose then
    self:OnCanExposeMonster()
  else
    self:OnDisableExposeMonster()
  end
end

function s_BW_E_Expose:OnCanExposeMonster()
  if self.bCanExposeMonster == true then
    return
  end
  self.bCanExposeMonster = true
  _SP.Logger.LogWithGFrameNumber("s_BW_E_Expose:OnCanExposeMonster")
end

function s_BW_E_Expose:OnDisableExposeMonster()
  _SP.Logger.LogWithGFrameNumber("s_BW_E_Expose:OnDisableExposeMonster")
  self.bCanExposeMonster = false
end

function s_BW_E_Expose:GetEnterBattleConfigID(InTargetHumanFlowID)
  if self.CurrentObserveInfo and self.CurrentObserveInfo.HumanFlowID == InTargetHumanFlowID then
    return self.CurrentObserveInfo.EnterBattleID
  end
  if not self.ObserveInfoTable[InTargetHumanFlowID] then
    _SP.Logger.LogWarn("s_BW_E_Expose:GetEnterBattleConfigID ObserveInfoTable[%s] is nil", InTargetHumanFlowID)
    return nil
  end
  return self.ObserveInfoTable[InTargetHumanFlowID].EnterBattleID
end

function s_BW_E_Expose:GetMonsterShowInfo()
  local EnterBattleConfigID = self.CurrentObserveInfo.EnterBattleID
  local NPCEnterBattleConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NPCEnterBattleConfigTable)
  local EnterBattleConfig = NPCEnterBattleConfigTable[EnterBattleConfigID]
  local MonsterShowInfo
  if nil ~= EnterBattleConfig then
    MonsterShowInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ExposeInfoTable, EnterBattleConfig.NPCMonsterShowInfoID)
  end
  return MonsterShowInfo
end

function s_BW_E_Expose:OnHumanFlowFocusIn(HumanFlowID, Distance)
  self.CurrentTraceDistance = Distance
end

function s_BW_E_Expose:RemoveObserveInfo(HumanFlowID)
  if self.ObserveInfoTable[HumanFlowID] == nil then
    _SP.Logger.LogWarn("s_BW_E_Expose:RemoveObserveInfo ObserveInfo is nil, HumanFlowID: %q", HumanFlowID)
    return
  end
  self.ObserveInfoTable[HumanFlowID] = nil
  _SP.Logger.LogFormat("s_BW_E_Expose:RemoveObserveInfo HumanFlowID: %q", HumanFlowID)
end

function s_BW_E_Expose:StartObserve(NPCInstanceID, NPCType)
  local ObserveInfo = self.ObserveInfoTable[NPCInstanceID]
  if nil ~= ObserveInfo and ObserveInfo.NPCType ~= NPCType then
    local InNPCType = NPCType
    NPCType = ObserveInfo.NPCType
    _SP.Logger.LogWarn("s_BW_E_Expose:OnHumanFlowFocusIn NPCType is different from last, HumanFlowID: %q, InputNPCType: %q, RecordNPCType: %q", NPCInstanceID, InNPCType, NPCType)
  end
  self:ResetObserveInfo()
  self:StartObserveTarget(NPCInstanceID, NPCType)
  _SP.ReporterUtil:ReportEvent(_SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_ObservePedestrianCount)
  local PostProcessingSubModule = self:GetOtherSubModule("PostProcessing")
  if nil ~= PostProcessingSubModule then
    PostProcessingSubModule:RequestDOFEffectForOtherSystem(true, self.PostProcessSensorWidth, self.CurrentObserveDistance)
    self.SceneBlackEffectHandle = PostProcessingSubModule:RequestSceneBlackEffect()
    local OverrideParamsCollection = UE.FSPPostProcessingOverrideParamsCollection()
    OverrideParamsCollection.OverrideDuration = 1
    OverrideParamsCollection.bStretchPostCurve = true
    self.FullScreenBlurEffectHandle = PostProcessingSubModule:RequestPostProcessingEffect(UE.ESPPostProcessingProfileNameID.FullScreenBlur, OverrideParamsCollection)
  end
end

function s_BW_E_Expose:EndObserve()
  self:ResetObserveInfo()
  local PostProcessingSubModule = self:GetOtherSubModule("PostProcessing")
  if nil ~= PostProcessingSubModule then
    PostProcessingSubModule:RequestDOFEffectForOtherSystem(false, 0, 0)
    if nil ~= self.SceneBlackEffectHandle and type(self.SceneBlackEffectHandle) == "number" and self.SceneBlackEffectHandle > 0 then
      PostProcessingSubModule:CancelPostProcessingEffect(self.SceneBlackEffectHandle)
    end
    if nil ~= self.FullScreenBlurEffectHandle and "number" == type(self.FullScreenBlurEffectHandle) and self.FullScreenBlurEffectHandle > 0 then
      PostProcessingSubModule:CancelPostProcessingEffect(self.FullScreenBlurEffectHandle)
    end
  end
end

function s_BW_E_Expose:StartObserveTarget(HumanFlowID, NPCType)
  self.CurrentObserveHumanFlowID = HumanFlowID
  self.CurrentObserveDistance = self.CurrentTraceDistance
  local bInCache = true
  local ObserveInfo = self.ObserveInfoTable[HumanFlowID]
  if nil == ObserveInfo then
    ObserveInfo = self:CreateObserveInfo(HumanFlowID, NPCType)
    bInCache = false
  end
  self.CurrentObserveInfo = ObserveInfo
  self.bIsInObserveState = true
  self.Delegate_OnObserveStart:ExecuteIfBind()
  _SP.Logger.LogFormat("s_BW_E_Expose:StartObserveTarget HumanFlowID: %q NPCType: %q, bInCache: %q", HumanFlowID, NPCType, bInCache)
end

function s_BW_E_Expose:EndTrace(bCancelEffect, bIsExposeLeave)
  _SP.Logger.LogWithGFrameNumber("s_BW_E_Expose:EndTrace")
  if self.bIsInObserveState == true then
    if nil == bCancelEffect then
      bCancelEffect = true
    end
    if true == bCancelEffect then
      self:CancelObserveEffect()
    end
    self.Delegate_OnObserveEnd:ExecuteIfBind()
    self.bIsInObserveState = false
    self:SetCanExposeMonster(false)
  end
end

function s_BW_E_Expose:CancelObserveEffect()
  local PostProcessingSubModule = self:GetOtherSubModule("PostProcessing")
  if nil ~= PostProcessingSubModule then
    PostProcessingSubModule:RequestDOFEffectForOtherSystem(false, 0, 0)
    if nil ~= self.SceneBlackEffectHandle and type(self.SceneBlackEffectHandle) == "number" and self.SceneBlackEffectHandle > 0 then
      PostProcessingSubModule:CancelPostProcessingEffect(self.SceneBlackEffectHandle)
    end
    if nil ~= self.FullScreenBlurEffectHandle and "number" == type(self.FullScreenBlurEffectHandle) and self.FullScreenBlurEffectHandle > 0 then
      PostProcessingSubModule:CancelPostProcessingEffect(self.FullScreenBlurEffectHandle)
    end
  end
end

function s_BW_E_Expose:CreateObserveInfo(HumanFlowID, NPCType)
  local OverrideEnterBattleID = -1
  local NPCFlowSubModule = self:GetOtherSubModule("NPCFlow")
  if NPCFlowSubModule then
    OverrideEnterBattleID = NPCFlowSubModule:GetOverrideEnterBattleID()
    _SP.Logger.LogFormat("s_BW_E_Expose:CreateObserveInfo - HumanFlowID: %q - OverrideEnterBattleID: %q", HumanFlowID, OverrideEnterBattleID)
  end
  local ObserveInfo = self.SubModuleConfig.ObserveInfoClassPath.New(self, HumanFlowID, NPCType, OverrideEnterBattleID)
  if NPCType == _SP.DataManager.DataEnumTypeConfig.NPCType.Monster then
    local EnterBattleCfg = self.NPCEnterBattleCfgTable[ObserveInfo.EnterBattleID]
    if not EnterBattleCfg then
      local InvalidEnterBattleID = ObserveInfo.EnterBattleID
      EnterBattleCfg = self:GetRandomEnterBattleCfg()
      ObserveInfo.EnterBattleID = EnterBattleCfg.ID
      _SP.Logger.LogError("s_BW_E_Expose:CreateObserveInfo EnterBattle Config not found, EnterBattleID: %q, ReplaceEnterBattleID: %q", InvalidEnterBattleID, ObserveInfo.EnterBattleID)
    end
    local ExposeInfoID = EnterBattleCfg.NPCMonsterShowInfoID
    local ExposeInfoCfg = self.ExposeInfoCfgTable[ExposeInfoID]
    if not ExposeInfoCfg then
      local InvalidExposeInfoID = ExposeInfoID
      ExposeInfoCfg = self:GetRandomExposeInfoCfg()
      ExposeInfoID = ExposeInfoCfg.ID
      _SP.Logger.LogError("s_BW_E_Expose:CreateObserveInfo ExposeInfo Config not found, EnterBattleID: %q, NPCMonsterShowInfoID: %q, ReplaceNPCMonsterShowInfoID: %q", ObserveInfo.EnterBattleID, InvalidExposeInfoID, ExposeInfoID)
    end
    if ExposeInfoCfg.SpecifiedIDListRound_1 and #ExposeInfoCfg.SpecifiedIDListRound_1 > 0 then
      self:CreateMultiTurnSpecifiedBarrage(ObserveInfo, ExposeInfoCfg)
    else
      self:CreateMultiTurnBarrage(ObserveInfo, ExposeInfoCfg.ObserveTurn[1], ExposeInfoCfg.ObserveTurn[2], ExposeInfoCfg.ObserveTurnBarrage[1], ExposeInfoCfg.ObserveTurnBarrage[2], ExposeInfoCfg.RedBarrageNum[1], ExposeInfoCfg.RedBarrageNum[2], ExposeInfoCfg.RedBarragePrevNum[1], ExposeInfoCfg.RedBarragePrevNum[2])
    end
  elseif NPCType == _SP.DataManager.DataEnumTypeConfig.NPCType.Plot then
    self:CreateMultiTurnBarrage(ObserveInfo, self.MinObserveTurn, self.MaxObserveTurn, 0, 0, 0, 0, 0, 0)
  else
    self:CreateMultiTurnBarrage(ObserveInfo, self.MinObserveTurn, self.MaxObserveTurn, self.MinObserveTurnBarrage, self.MaxObserveTurnBarrage, 0, 0, 0, 0)
  end
  _SP.Logger.LogFormat("s_BW_E_Expose:CreateObserveInfo HumanFlowID: %q, NPCType: %q, EnterBattleID: %q", HumanFlowID, NPCType, ObserveInfo.EnterBattleID)
  return ObserveInfo
end

function s_BW_E_Expose:CreateBarrageInfo(ID, TurnSeatID, StartShowTime, EndShowTime)
  local BarrageCfg = self.BarrageCfgTable[ID]
  return self.SubModuleConfig.BarrageInfoClassPath.New(ID, BarrageCfg, TurnSeatID, StartShowTime, EndShowTime)
end

function s_BW_E_Expose:CreateTurnInfo()
  return self.SubModuleConfig.TurnInfoClassPath.New()
end

function s_BW_E_Expose:OnSubRegionDataUpdate()
  if not self.CurrentObserveInfo then
    return
  end
  if not self.CurrentObserveInfo.bLocalBattleID then
    return
  end
  local newBattleID
  if self.CurrentObserveInfo.OverrideEnterBattleID and -1 ~= self.CurrentObserveInfo.OverrideEnterBattleID then
    newBattleID = self.CurrentObserveInfo.OverrideEnterBattleID
  else
    newBattleID = self.ExposeBattleDataSys:GetRandomEnterBattleID(self.CurrentObserveInfo.NPCSubRegionID, self.CurrentObserveInfo.NPCGroupID)
  end
  self.CurrentObserveInfo:UpdateMonsterBattleID(newBattleID)
  _SP.Logger.LogFormat("s_BW_E_Expose:OnSubRegionDataUpdate HumanFlowID: %q, NPCGroupID: %q, EnterBattleID: %q", self.CurrentObserveInfo.HumanFlowID, self.CurrentObserveInfo.NPCGroupID, self.CurrentObserveInfo.EnterBattleID)
end

function s_BW_E_Expose:GetRandomEnterBattleCfg()
  for _, Value in pairs(self.NPCEnterBattleCfgTable) do
    return Value
  end
  return nil
end

function s_BW_E_Expose:GetRandomExposeInfoCfg()
  for _, Value in pairs(self.ExposeInfoCfgTable) do
    return Value
  end
  return nil
end

function s_BW_E_Expose:RandomByWeights(WeightMap)
  local TotalWeight = 0
  for _, Weight in pairs(WeightMap) do
    TotalWeight = TotalWeight + Weight
  end
  local RandomValue = math.random(0, TotalWeight)
  local CurrentWeight = 0
  for Key, Weight in pairs(WeightMap) do
    CurrentWeight = CurrentWeight + Weight
    if RandomValue <= CurrentWeight then
      return Key
    end
  end
  return nil
end

function s_BW_E_Expose:CreateMultiTurnBarrage(ObserveInfo, MinObserveTurn, MaxObserveTurn, MinObserveTurnBarrage, MaxObserveTurnBarrage, MinRedBarrageNum, MaxRedBarrageNum, MinRedBarragePrevNum, MaxRedBarragePrevNum, SpecifiedBarrageIDList)
  local TurnNum = math.random(MinObserveTurn, MaxObserveTurn)
  local TurnIndex2Num = {}
  local TotalBarrageNum = 0
  for TurnIndex = 1, TurnNum do
    local BarrageNum = math.random(MinObserveTurnBarrage, MaxObserveTurnBarrage)
    TurnIndex2Num[TurnIndex] = BarrageNum
    TotalBarrageNum = TotalBarrageNum + BarrageNum
  end
  local RedBarrageNum = math.random(MinRedBarrageNum, MaxRedBarrageNum)
  local WhiteBarrageNum = TotalBarrageNum - RedBarrageNum
  if WhiteBarrageNum <= 0 then
    _SP.Logger.LogWarn("s_BW_E_Expose:CreateMultiTurnBarrage Config error, white barrage count not enough, NPCGroupID: %d, TotalBarrageNum: %d, RedBarrageNum: %d", ObserveInfo.NPCGroupID, TotalBarrageNum, RedBarrageNum)
  end
  local GenWhiteBarrageIDList = ObserveInfo:GenerateBarrageIDListByKind("WhiteBarrageGroupID")
  if WhiteBarrageNum > #GenWhiteBarrageIDList then
    _SP.Logger.LogWarn("s_BW_E_Expose:CreateMultiTurnBarrage Config error, gen white barrage count not enough, NPCGroupID: %d, NeedNum: %d, GenNum: %d", ObserveInfo.NPCGroupID, WhiteBarrageNum, #GenWhiteBarrageIDList)
  end
  local BarrageIDList = {}
  for i = 1, WhiteBarrageNum do
    BarrageIDList[i] = GenWhiteBarrageIDList[i]
    if nil == BarrageIDList[i] then
    end
  end
  local RedBarrageIDList = {}
  local FirstRedBarrageID, LastRedBarrageID
  if RedBarrageNum > 0 then
    local GenRedBarrageIDList = ObserveInfo:GenerateBarrageIDListByKind("RedBarrageGroupID", true)
    if RedBarrageNum > #GenRedBarrageIDList then
      _SP.Logger.LogWarn("s_BW_E_Expose:CreateMultiTurnBarrage Config error, gen red barrage count not enough, NPCGroupID: %d, NeedNum: %d, GenNum: %d", ObserveInfo.NPCGroupID, RedBarrageNum, #GenRedBarrageIDList)
    end
    for i = 1, RedBarrageNum do
      RedBarrageIDList[i] = GenRedBarrageIDList[i]
    end
    if #RedBarrageIDList > 0 then
      FirstRedBarrageID = RedBarrageIDList[1]
      table.remove(RedBarrageIDList, 1)
    end
    if #RedBarrageIDList > 0 then
      LastRedBarrageID = RedBarrageIDList[#RedBarrageIDList]
      table.remove(RedBarrageIDList, #RedBarrageIDList)
    end
    self:MergeList(BarrageIDList, RedBarrageIDList)
  end
  self:SortBarrageIDListByWeight(BarrageIDList)
  if nil ~= FirstRedBarrageID then
    local RedBarragePrevNum = math.random(MinRedBarragePrevNum, MaxRedBarragePrevNum)
    local FirstRedBarragePos = math.random(1, RedBarragePrevNum)
    if FirstRedBarragePos > #BarrageIDList then
      FirstRedBarragePos = 1
    end
    table.insert(BarrageIDList, FirstRedBarragePos, FirstRedBarrageID)
  end
  if nil ~= LastRedBarrageID then
    table.insert(BarrageIDList, LastRedBarrageID)
  end
  if 0 == #BarrageIDList then
    ObserveInfo:SetProgressMax()
    return
  end
  local RoundTime = 0
  local BarrageIter = 1
  for TurnIndex, BarrageNum in ipairs(TurnIndex2Num) do
    local TurnSeatList = self:GenerateTurnSeatList(BarrageNum)
    local TurnInfo = self:CreateTurnInfo()
    for BarrageIndex = 1, BarrageNum do
      local StartShowTime, EndShowTime = self:PickTurnPositionShowTime(RoundTime, self.TurnTime_TurnMinCreateTime, self.TurnTime_TurnMaxCreateTime)
      local BarrageID = BarrageIDList[BarrageIter]
      if BarrageID then
        local BarrageInfoObj = self:CreateBarrageInfo(BarrageID, TurnSeatList[BarrageIndex], StartShowTime, EndShowTime)
        TurnInfo.BarrageList[BarrageIndex] = BarrageInfoObj
        BarrageIter = BarrageIter + 1
      else
        _SP.Logger.LogError("s_BW_E_Expose:CreateMultiTurnBarrage, BarrageID not found, NPCGroupID: %d, BarrageIter: %d, BarrageListNum: %d, TotalBarrageNum: %d, WhiteBarrageNum: %d, RedBarrageNum: %d", ObserveInfo.NPCGroupID, BarrageIter, #BarrageIDList, TotalBarrageNum, WhiteBarrageNum, RedBarrageNum)
      end
    end
    RoundTime = RoundTime + self.TurnTime_OneTurnTime
    ObserveInfo:AddTurnInfo(TurnIndex, TurnInfo)
  end
  local ProgressOfBarrage = math.ceil(self.MaxObserveProgress / TotalBarrageNum)
  for _, TurnObj in pairs(ObserveInfo.TurnList) do
    for _, BarrageObj in pairs(TurnObj.BarrageList) do
      BarrageObj.ProgressToAdd = ProgressOfBarrage
    end
  end
end

function s_BW_E_Expose:SortBarrageIDListByWeight(BarrageIDList)
  local BarrageOrderWeightMap = {}
  for _, BarrageID in ipairs(BarrageIDList) do
    BarrageOrderWeightMap[BarrageID] = self.BarrageCfgTable[BarrageID].OrderWeight
  end
  table.sort(BarrageIDList, function(ID1, ID2)
    return BarrageOrderWeightMap[ID1] > BarrageOrderWeightMap[ID2]
  end)
end

function s_BW_E_Expose:CreateMultiTurnSpecifiedBarrage(ObserveInfo, ExposeInfoCfg)
  local SpecifiedRounds = {}
  if ExposeInfoCfg.SpecifiedIDListRound_1 and #ExposeInfoCfg.SpecifiedIDListRound_1 > 0 then
    SpecifiedRounds[1] = ExposeInfoCfg.SpecifiedIDListRound_1
  end
  if ExposeInfoCfg.SpecifiedIDListRound_2 and #ExposeInfoCfg.SpecifiedIDListRound_2 > 0 then
    SpecifiedRounds[2] = ExposeInfoCfg.SpecifiedIDListRound_2
  end
  if ExposeInfoCfg.SpecifiedIDListRound_3 and #ExposeInfoCfg.SpecifiedIDListRound_3 > 0 then
    SpecifiedRounds[3] = ExposeInfoCfg.SpecifiedIDListRound_3
  end
  local TurnCount = #SpecifiedRounds
  local TotalBarrageNum = 0
  for _, Round in ipairs(SpecifiedRounds) do
    TotalBarrageNum = TotalBarrageNum + #Round
  end
  if 0 == TotalBarrageNum then
    ObserveInfo:SetProgressMax()
    return
  end
  local RoundTime = 0
  for TurnIndex, BarrageIDList in ipairs(SpecifiedRounds) do
    local BarrageNum = #BarrageIDList
    local TurnSeatList = self:GenerateTurnSeatList(BarrageNum)
    local TurnInfo = self:CreateTurnInfo()
    for BarrageIndex, BarrageID in ipairs(BarrageIDList) do
      local StartShowTime, EndShowTime = self:PickTurnPositionShowTime(RoundTime, self.TurnTime_TurnMinCreateTime, self.TurnTime_TurnMaxCreateTime)
      local BarrageCfg = self.BarrageCfgTable[BarrageID]
      if BarrageCfg then
        local BarrageInfoObj = self:CreateBarrageInfo(BarrageID, TurnSeatList[BarrageIndex], StartShowTime, EndShowTime)
        TurnInfo.BarrageList[BarrageIndex] = BarrageInfoObj
      else
        _SP.Logger.LogError("s_BW_E_Expose:CreateMultiTurnSpecifiedBarrage, BarrageCfg not found, BarrageID: %d, TurnIndex: %d", BarrageID, TurnIndex)
      end
    end
    RoundTime = RoundTime + self.TurnTime_OneTurnTime
    ObserveInfo:AddTurnInfo(TurnIndex, TurnInfo)
  end
  local ProgressPerBarrage = math.ceil(self.MaxObserveProgress / TotalBarrageNum)
  for _, TurnObj in pairs(ObserveInfo.TurnList) do
    for _, BarrageObj in pairs(TurnObj.BarrageList) do
      BarrageObj.ProgressToAdd = ProgressPerBarrage
    end
  end
  _SP.Logger.LogFormat("s_BW_E_Expose:CreateMultiTurnSpecifiedBarrage TurnCount: %d, TotalBarrageNum: %d", TurnCount, TotalBarrageNum)
end

function s_BW_E_Expose:MergeList(t1, t2)
  for i = 1, #t2 do
    t1[#t1 + 1] = t2[i]
  end
  return t1
end

function s_BW_E_Expose:GenerateTurnSeatList(TurnBarrageCount)
  if TurnBarrageCount > #self.SubModuleConfig.BarragePosMap then
    _SP.Logger.LogError("s_BW_E_Expose:GenerateTurnSeatList Config error, Barrage Count in one turn is too many, BarrageCount: %d, MaxCount: %d", TurnBarrageCount, #self.SubModuleConfig.BarragePosMap)
  end
  local PosWeightMap = {}
  for i = 1, #self.SubModuleConfig.BarragePosMap do
    PosWeightMap[i] = 1
  end
  local TurnPositionResult = {}
  for i = 1, TurnBarrageCount do
    local Index = self:RandomByWeights(PosWeightMap)
    if nil == Index then
      Index = 1
    end
    PosWeightMap[Index] = nil
    TurnPositionResult[#TurnPositionResult + 1] = Index
  end
  return TurnPositionResult
end

function s_BW_E_Expose:PickTurnPositionShowTime(PastRoundTime, MinShowTime, MaxShowTime)
  local RandomRange = MaxShowTime - MinShowTime
  local StartRange = (RandomRange - self.TurnTime_BarrageMinShowTime) * (1 - self.TurnTime_TurnTimeCreateChaos / 100)
  local StartTime = math.random(StartRange)
  local EndMin = StartTime + self.TurnTime_BarrageMinShowTime
  local EndTime = math.random(EndMin, RandomRange)
  return StartTime + PastRoundTime, EndTime + PastRoundTime
end

function s_BW_E_Expose:CountNumberListWeight(NumberList)
  local ret = 0
  for k, v in pairs(NumberList) do
    if v > 0 then
      ret = ret + v
    end
  end
  return ret
end

function s_BW_E_Expose:GetIDByWeightListWeight(WeightList)
  if #WeightList <= 0 then
    return -1, -1
  end
  local CountWeightNumber = self:CountNumberListWeight(WeightList)
  local RandomInWeight = math.random(CountWeightNumber)
  local TempWeight = 0
  local TargetID = -1
  local Index = -1
  for i = 1, #WeightList do
    if WeightList[i] > 0 then
      TempWeight = TempWeight + WeightList[i]
      if RandomInWeight <= TempWeight then
        TargetID = i
        Index = i
        break
      end
    end
  end
  return TargetID, Index
end

function s_BW_E_Expose:FindGroupIDByPositionID(PositionID)
  for GroupIndex, GroupTable in pairs(self.SubModuleConfig.FocusTextShowGroupMap) do
    for k, v in pairs(GroupTable) do
      if v == PositionID then
        return GroupIndex, GroupTable
      end
    end
  end
  return -1, {}
end

function s_BW_E_Expose:FindObserveConstConfig(Key)
  return self.ParentSubModule:FindObserveConstConfig(Key)
end

function s_BW_E_Expose:ConsumeObserveTargetChangedFlag()
  if self.bObserveTargetChanged == true then
    _SP.Logger.Log("s_BW_F_FocusStateManager:ConsumeObserveTargetChangedFlag")
    self.bObserveTargetChanged = false
    return true
  end
  return false
end

function s_BW_E_Expose:GetCurrentObserveDistance()
  return self.CurrentTraceDistance
end

function s_BW_E_Expose:CPPCallBack_OnNPCMarkExpired(NPCInstanceID)
  self:RemoveObserveInfo(NPCInstanceID)
end

return s_BW_E_Expose
