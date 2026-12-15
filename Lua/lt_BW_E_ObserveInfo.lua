local lt_BW_E_ObserveInfo = {}

function lt_BW_E_ObserveInfo:OnConstruct(ParentSubModule, HumanFlowID, NPCType, OverrideEnterBattleID)
  self.MaxObserveProgress = 100
  self.ElapsedTime = 0
  self.PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  self.ExposeSubModule = ParentSubModule
  self.HumanFlowID = HumanFlowID
  self.NPCType = NPCType
  self.NPCGroupID = self:IsPlotNPC() and self:GetPlotGroupID() or self:GetNPCGroupID()
  self.PlotNameBarrageGenNum = self.ExposeSubModule:FindObserveConstConfig("PlotNameBarrageGenNum")
  self.CareerBarrageGenNum = self.ExposeSubModule:FindObserveConstConfig("CareerBarrageGenNum")
  self.SubRegionBarrageGenNum = self.ExposeSubModule:FindObserveConstConfig("SubRegionBarrageGenNum")
  self.DescBarrageGenNum = self.ExposeSubModule:FindObserveConstConfig("DescBarrageGenNum")
  self.NPCType2MarkType = {
    [_SP.DataManager.DataEnumTypeConfig.NPCType.Flow] = _SP.DataManager.DataEnumTypeConfig.NPCMarkType.Civilian,
    [_SP.DataManager.DataEnumTypeConfig.NPCType.Monster] = _SP.DataManager.DataEnumTypeConfig.NPCMarkType.Monster,
    [_SP.DataManager.DataEnumTypeConfig.NPCType.Plot] = _SP.DataManager.DataEnumTypeConfig.NPCMarkType.Plot
  }
  self.TurnList = {}
  self.CurrentProgress = 0
  self.toProgress = 0
  self.TurnID = 1
  self.NPCMarkType = self.NPCType2MarkType[self.NPCType]
  self.NPCTitleID = nil
  self.NPCDescID = nil
  self.NPCSubRegionID = nil
  self.EnterBattleID = nil
  self.OverrideEnterBattleID = nil
  self.bLocalBattleID = false
  self:GenerateNPCInfo(self.NPCGroupID)
  if self:IsMonsterNPC() then
    self:GenerateMonsterInfo(OverrideEnterBattleID)
  end
end

function lt_BW_E_ObserveInfo:IsPlotNPC()
  return self.NPCType == _SP.DataManager.DataEnumTypeConfig.NPCType.Plot
end

function lt_BW_E_ObserveInfo:IsMonsterNPC()
  return self.NPCType == _SP.DataManager.DataEnumTypeConfig.NPCType.Monster
end

function lt_BW_E_ObserveInfo:IsProgressReachMax()
  return self.CurrentProgress >= self.MaxObserveProgress
end

function lt_BW_E_ObserveInfo:AdvanceProgress(Progress)
  if self.toProgress < self.MaxObserveProgress then
    _SP.AudioUtil.PlayAudioAt2DSync(self.ExposeSubModule.SubModuleConfig.AudioEventIDMap.Sys_UI_Interact_Screen_Unmask_PCT_LP)
    self.toProgress = math.min(Progress + self.toProgress, self.MaxObserveProgress)
    _SP.Logger.LogWithGFrameNumber("lt_BW_E_ObserveInfo:ProgressUpGrade Progress : %q CurrentMaxProgress : %q toProgress : %q", Progress, self.MaxObserveProgress, self.toProgress)
    self.ElapsedTime = 0
  end
end

function lt_BW_E_ObserveInfo:TickProgress(DeltaTime)
  if self.CurrentProgress == self.MaxObserveProgress then
    return false
  end
  if self.CurrentProgress == self.toProgress then
    return false
  end
  self.ElapsedTime = self.ElapsedTime + DeltaTime
  local t = math.min(self.ElapsedTime / 0.5, 1)
  self.CurrentProgress = math.min(self.CurrentProgress + (self.toProgress - self.CurrentProgress) * t, self.MaxObserveProgress)
  return true
end

function lt_BW_E_ObserveInfo:SetProgressMax()
  self.CurrentProgress = self.MaxObserveProgress
end

function lt_BW_E_ObserveInfo:AddTurnInfo(index, turnInfo)
  self.TurnList[index] = turnInfo
end

function lt_BW_E_ObserveInfo:TurnFinish()
  self.TurnID = self.TurnID + 1
end

function lt_BW_E_ObserveInfo:GenerateNPCInfo(NPCGroupID)
  local NPCGroupCfg = self.ExposeSubModule.NPCGroupCfgTable[NPCGroupID]
  local NPCTitleCfg = self.ExposeSubModule.NPCCareerCfgTable
  local NPCDescCfg = self.ExposeSubModule.NPCDescCfgTable
  if self:IsPlotNPC() then
    NPCGroupCfg = self.ExposeSubModule.PlotGroupTbl[NPCGroupID]
    NPCTitleCfg = self.ExposeSubModule.PlotNameTbl
    NPCDescCfg = self.ExposeSubModule.PlotDescTbl
  end
  if not NPCGroupCfg then
    NPCGroupCfg = self:GetRandomNPCGroupCfg()
    local WarnMsg = string.format("s_BW_E_Expose:GenerateNPCInfo NPCGroupID Config not found in C_NPCInfo.xlsx or C_PlotInfo.xlsx, NPCGroupID: %q, ReplaceNPCGroupID: %q", NPCGroupID, NPCGroupCfg and NPCGroupCfg.ID or "nil")
    _SP.Logger.LogError(WarnMsg)
    _SP.UIManager:ShowErrorPanel(WarnMsg)
  end
  if self:IsPlotNPC() then
    self.NPCSubRegionID = self:GetPlotSubRegionID(self.HumanFlowID)
    self.NPCTitleID = self:RandomTargetList(NPCGroupCfg.NameIDList, self.ExposeSubModule.PlotNameTbl)
  else
    self.NPCSubRegionID = self:GetNPCSubRegionID(self.HumanFlowID)
    self.NPCTitleID = self:RandomTargetList(NPCGroupCfg.CareerIDList, self.ExposeSubModule.NPCCareerCfgTable)
  end
  self.NPCDescID = self:RandomTargetList(NPCGroupCfg.DescIDList, NPCDescCfg)
end

function lt_BW_E_ObserveInfo:GetNPCSubRegionID(HumanFlowID)
  local SubRegionID = 100001001001
  local NPCFlowMod = self.ExposeSubModule:GetOtherSubModule("NPCFlow")
  if not NPCFlowMod then
    _SP.Logger.LogError("s_BW_E_Expose:GetNPCSubRegionID NPCFlowManager is nil")
    return SubRegionID
  end
  local CppNPCMgr = NPCFlowMod.SubSystems.NPCFlowManager:GetNPCFlowManager()
  if not CppNPCMgr then
    _SP.Logger.LogError("s_BW_E_Expose:GetNPCSubRegionID CppNPCMgr is nil")
    return SubRegionID
  end
  local NPCData = CppNPCMgr:GetNPCData(HumanFlowID)
  if not NPCData then
    _SP.Logger.LogError("s_BW_E_Expose:GetNPCSubRegionID NPCData is nil, HumanFlowID: %s", tostring(HumanFlowID))
    return SubRegionID
  end
  return NPCData.SubRegionId
end

function lt_BW_E_ObserveInfo:GetPlotSubRegionID(HumanFlowID)
  if self.PlotMgr then
    local plotInfo = self.PlotMgr:GetObserveInfo(HumanFlowID)
    return plotInfo.SubRegionID
  end
  return 100001001001
end

function lt_BW_E_ObserveInfo:GetNPCGroupID()
  local NPCFlowSubModule = self.ExposeSubModule:GetOtherSubModule("NPCFlow")
  if nil == NPCFlowSubModule then
    _SP.Logger.LogError("s_BW_E_Expose:GetNPCGroupID NPCFlowSubModule is nil")
    return -1
  end
  local NPCFlowManager = NPCFlowSubModule:GetSubModuleSystem("NPCFlowManager")
  if nil == NPCFlowManager then
    _SP.Logger.LogError("s_BW_E_Expose:GetNPCGroupID NPCFlowManager is nil")
    return -1
  end
  local CppNPCFlowManager = NPCFlowManager:GetNPCFlowManager()
  if not CppNPCFlowManager then
    _SP.Logger.LogError("s_BW_E_Expose:GetNPCGroupID CppNPCFlowManager is nil")
    return -1
  end
  local NPCData = CppNPCFlowManager:GetNPCData(self.HumanFlowID)
  if not NPCData then
    _SP.Logger.LogError("s_BW_E_Expose:GetNPCGroupID NPCData is nil, NPCID: %s", tostring(self.HumanFlowID))
    return -1
  end
  return NPCData.AvatarGroupID
end

function lt_BW_E_ObserveInfo:GetPlotGroupID()
  if self.PlotMgr then
    local plotInfo = self.PlotMgr:GetObserveInfo(self.HumanFlowID)
    return plotInfo.AvatarGroupID
  end
  return 0
end

function lt_BW_E_ObserveInfo:RandomTargetList(TargetList, RandomTable)
  local WeightMap = {}
  for _, targetID in ipairs(TargetList) do
    local rowCfg = RandomTable[targetID]
    WeightMap[targetID] = rowCfg.Weight
  end
  local finalID = self:RandomByWeights(WeightMap)
  return finalID
end

function lt_BW_E_ObserveInfo:RandomByWeights(WeightMap)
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

function lt_BW_E_ObserveInfo:GetRandomNPCGroupCfg()
  local randomTbl = self:IsPlotNPC() and self.ExposeSubModule.PlotGroupTbl or self.ExposeSubModule.NPCGroupCfgTable
  for _, value in pairs(randomTbl) do
    return value
  end
  return nil
end

function lt_BW_E_ObserveInfo:GenerateBarrageIDListByKind(BarrageKind, bNeedSort)
  local BarrageIDList = {}
  local titleTbl = self:IsPlotNPC() and self.ExposeSubModule.PlotNameTbl or self.ExposeSubModule.NPCCareerCfgTable
  local titleDesc = self:IsPlotNPC() and self.ExposeSubModule.PlotDescTbl or self.ExposeSubModule.NPCDescCfgTable
  local titleBarrageNum = self:IsPlotNPC() and self.PlotNameBarrageGenNum or self.CareerBarrageGenNum
  local titleBarrageList = self:SampleBarrageIDFromBarrageGroup(titleTbl[self.NPCTitleID][BarrageKind], titleBarrageNum)
  self:MergeList(BarrageIDList, titleBarrageList)
  local DescBarrageList = self:SampleBarrageIDFromBarrageGroup(titleDesc[self.NPCDescID][BarrageKind], self.DescBarrageGenNum)
  self:MergeList(BarrageIDList, DescBarrageList)
  if self.ExposeSubModule.SubRegionCfgTable[self.NPCSubRegionID] then
    local SubRegionBarrageList = self:SampleBarrageIDFromBarrageGroup(self.ExposeSubModule.SubRegionCfgTable[self.NPCSubRegionID][BarrageKind], self.SubRegionBarrageGenNum)
    self:MergeList(BarrageIDList, SubRegionBarrageList)
  end
  self:ShuffleList(BarrageIDList)
  if true == bNeedSort then
    self:SortBarrageIDListByWeight(BarrageIDList)
  end
  return BarrageIDList
end

function lt_BW_E_ObserveInfo:SampleBarrageIDFromBarrageGroup(BarrageGroupID, SampleNum)
  if nil == BarrageGroupID then
    _SP.Logger.Log("s_BW_E_Expose:SampleBarrageID BarrageGroupID nil")
    return {}
  end
  local BarrageGroupCfg = self:IsPlotNPC() and self.ExposeSubModule.PlotBarrageGroupTbl[BarrageGroupID] or self.ExposeSubModule.BarrageGroupCfgTable[BarrageGroupID]
  if not BarrageGroupCfg then
    _SP.Logger.LogError("s_BW_E_Expose:SampleBarrageID BarrageGroup Config not found, BarrageGroupID: %d", BarrageGroupID)
    return {}
  end
  local BarrageWeightMap = {}
  for _, BarrageID in ipairs(BarrageGroupCfg.BarrageIDList) do
    local BarrageCfg = self.ExposeSubModule.BarrageCfgTable[BarrageID]
    BarrageWeightMap[BarrageID] = BarrageCfg.Weight
  end
  local BarrageIDList = {}
  for i = 1, SampleNum do
    local BarrageID = self:RandomByWeights(BarrageWeightMap)
    if nil == BarrageID then
      _SP.Logger.LogError("s_BW_E_Expose:SampleBarrageID Barrage Config count not enough, BarrageGroupID: %d, SampleNum: %d", BarrageGroupID, SampleNum)
      BarrageID = 1
    end
    BarrageIDList[#BarrageIDList + 1] = BarrageID
    BarrageWeightMap[BarrageID] = nil
  end
  return BarrageIDList
end

function lt_BW_E_ObserveInfo:MergeList(t1, t2)
  for i = 1, #t2 do
    t1[#t1 + 1] = t2[i]
  end
  return t1
end

function lt_BW_E_ObserveInfo:ShuffleList(tbl)
  for i = #tbl, 2, -1 do
    local j = math.random(1, i)
    tbl[i], tbl[j] = tbl[j], tbl[i]
  end
  return tbl
end

function lt_BW_E_ObserveInfo:SortBarrageIDListByWeight(BarrageIDList)
  local BarrageOrderWeightMap = {}
  for _, BarrageID in ipairs(BarrageIDList) do
    BarrageOrderWeightMap[BarrageID] = self.ExposeSubModule.BarrageCfgTable[BarrageID].OrderWeight
  end
  table.sort(BarrageIDList, function(ID1, ID2)
    return BarrageOrderWeightMap[ID1] > BarrageOrderWeightMap[ID2]
  end)
end

function lt_BW_E_ObserveInfo:GenerateMonsterInfo(OverrideEnterBattleID)
  local ExposeBattleDataSys = self.ExposeSubModule:GetSubModuleOtherSystem("ExposeBattleData")
  if ExposeBattleDataSys then
    if OverrideEnterBattleID and -1 ~= OverrideEnterBattleID then
      self.EnterBattleID = OverrideEnterBattleID
      self.OverrideEnterBattleID = OverrideEnterBattleID
      _SP.Logger.LogFormat("lt_BW_E_ObserveInfo:GenerateMonsterInfo - OverrideEnterBattleID: %q", OverrideEnterBattleID)
    elseif ExposeBattleDataSys:HasSubRegionData(self.NPCSubRegionID) then
      self.EnterBattleID = ExposeBattleDataSys:GetRandomEnterBattleID(self.NPCSubRegionID, self.NPCGroupID)
    else
      local WorldRegionModule = self.ExposeSubModule.WorldRegionModule
      if WorldRegionModule then
        local CurSubRegionID = WorldRegionModule:GetCurrentMapID()
        _SP.Logger.LogWarn("lt_BW_E_ObserveInfo:GenerateMonsterInfo SubRegionData not exist, CurSubRegion: %q, NPCSubRegionID: %q", CurSubRegionID, self.NPCSubRegionID)
      end
      ExposeBattleDataSys:CheckAndReqSubRegionData(self.NPCSubRegionID)
      self.EnterBattleID = ExposeBattleDataSys:GetLocalEnterBattleID(self.NPCSubRegionID, self.NPCGroupID)
      self.bLocalBattleID = true
    end
  end
end

function lt_BW_E_ObserveInfo:UpdateMonsterBattleID(newBattleID)
  if self.bLocalBattleID then
    self.EnterBattleID = newBattleID
    self.bLocalBattleID = false
  end
end

return lt_BW_E_ObserveInfo
