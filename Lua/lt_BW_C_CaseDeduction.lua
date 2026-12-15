local lt_BW_C_CaseDeduction = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Case/ModuleSystem/lt_BW_C_Case")

function lt_BW_C_CaseDeduction:RefreshCaseInfo()
  if not self.IsDirty then
    return self.UnlockedStage, self.ClientStageState
  end
  local UnlockedClues = {}
  for _, ClueObj in pairs(self.Clues) do
    if ClueObj.ClueState == self.CaseSys.SubModuleConfig.ClueState.OnBoard then
      UnlockedClues[ClueObj.ClueID] = ClueObj
    end
  end
  local Stages = self.CaseUICfg.StageIDList
  self.UnlockedStage = {}
  for _, StageID in ipairs(Stages or {}) do
    local StageCfg_P = self.CaseSys:GetCaseStageConfig_P(StageID)
    local StageCfg = self.CaseSys:GetCaseStageConfig_C(StageID)
    if StageCfg then
      local unlocked = true
      if StageCfg.ClueIDList then
        for _, RequireClue in pairs(StageCfg.ClueIDList) do
          if not UnlockedClues[RequireClue] then
            unlocked = false
            break
          end
        end
      end
      if StageCfg_P and not self:IsStageFinished(StageID) then
        unlocked = false
      end
      if unlocked then
        self.UnlockedStage[#self.UnlockedStage + 1] = StageCfg
        if StageCfg.ClueIDList then
          for _, RequireClue in pairs(StageCfg.ClueIDList) do
            UnlockedClues[RequireClue] = false
          end
        end
      end
      self.ClientStageState[StageID] = unlocked
    end
  end
  for _, StageCfg in ipairs(self.UnlockedStage) do
    for _, ConclusionID in ipairs(StageCfg.ConclusionIDList or {}) do
      if not self.UnlockConclusions[ConclusionID] then
        self.UnlockConclusions[ConclusionID] = _SP.MakeClass(self.CaseSys.SubModuleConfig.ConclusionClassPath).New(self.CaseID, ConclusionID)
      end
    end
  end
  self.IsDirty = false
  return self.UnlockedStage, self.ClientStageState
end

return lt_BW_C_CaseDeduction
