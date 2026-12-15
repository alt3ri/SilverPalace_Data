local SM_BW_Case = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_Case.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Case/SMC_BW_Case"):New()
SM_BW_Case.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Case/SL_BW_Case"):New()

function SM_BW_Case:OnConstruct(MainModuleConfig)
  self.Delegate_CluePutOnBoard = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_StageAdvance = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_CaseUnlock = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_ClueUnlock = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_EvidenceUnlock = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_EvidenceExplored = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_CaseUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_CasePublished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_CaseBackSuccess = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_ClaimReward = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_CaseHide = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_CaseReminder = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnCaseOpen = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnCaseClueUnPut = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GameplaySystemCaseBoardHandle = nil
  self.GameplaySystemClueBoardHandle = nil
end

function SM_BW_Case:OnInitialize(MainModuleConfig)
  self.ClueCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable)
  self.ConclusionCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionUITable)
end

function SM_BW_Case:OnUnInitialize()
  if self.GameplaySystemDispatcher ~= nil then
    self.GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.CaseBoard)
    self.GameplaySystemCaseBoardHandle = nil
    self.GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.ClueBoard)
    self.GameplaySystemClueBoardHandle = nil
    self.GameplaySystemDispatcher = nil
  end
end

function SM_BW_Case:NeedAutoTickSystem()
end

function SM_BW_Case:BroadCastOnCaseUIOpen(CaseID)
  self.Delegate_OnCaseOpen:Broadcast(CaseID)
end

function SM_BW_Case:GetCaseData(CaseID)
  local CaseSys = self.SubSystems.Case
  return CaseSys:GetCaseData(CaseID)
end

function SM_BW_Case:GetCaseList()
  local CaseSys = self.SubSystems.Case
  return CaseSys:GetCaseList()
end

function SM_BW_Case:GetEvidenceList(CaseID)
  local CaseSys = self.SubSystems.Case
  return CaseSys:GetCaseEvidenceList(CaseID)
end

function SM_BW_Case:SetCaseEvidenceExplored(EvidenceID)
  local CaseSys = self.SubSystems.Case
  CaseSys:ReqCaseEvidenceExplored(EvidenceID)
end

function SM_BW_Case:TravelToCaseMindPalace(CaseID)
  _SP.SystemFunctionController:SetSystemParam(_SP.SystemFunctionController.Config.SystemParamKey.CaseCurrentID, CaseID)
  local WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  WorldRegion:TravelToMindPalace()
end

function SM_BW_Case:GetCurrentCaseID()
  local CurrentCaseID = _SP.SystemFunctionController:GetSystemParam(_SP.SystemFunctionController.Config.SystemParamKey.CaseCurrentID)
  return CurrentCaseID
end

function SM_BW_Case:GetClueCardImagePath(ClueID)
  if self.ClueCfgMap[ClueID].CardImagePath then
    return self.ClueCfgMap[ClueID].CardImagePath
  end
  return string.format(self.SubModuleConfig.ClueCardImagePath, ClueID, ClueID)
end

function SM_BW_Case:GetClueBoardImagePath(ClueID)
  if self.ClueCfgMap[ClueID].BoardImagePath then
    return self.ClueCfgMap[ClueID].BoardImagePath
  end
  return string.format(self.SubModuleConfig.ClueBoardImagePath, ClueID, ClueID)
end

function SM_BW_Case:GetClueDetailImagePath(ClueID)
  if self.ClueCfgMap[ClueID].DetailImagePath then
    return self.ClueCfgMap[ClueID].DetailImagePath
  end
  return string.format(self.SubModuleConfig.ClueDetailImagePath, ClueID, ClueID)
end

function SM_BW_Case:GetConclusionDetailImagePath(ConclusionID)
  if self.ConclusionCfgMap[ConclusionID].DetailImagePath then
    return self.ConclusionCfgMap[ConclusionID].DetailImagePath
  end
  return string.format(self.SubModuleConfig.ConclusionDetailImagePath, ConclusionID, ConclusionID)
end

function SM_BW_Case:GetConclusionBoardImagePath(ConclusionID)
  if self.ConclusionCfgMap[ConclusionID].BoardImagePath then
    return self.ConclusionCfgMap[ConclusionID].BoardImagePath
  end
  return string.format(self.SubModuleConfig.ConclusionBoardImagePath, ConclusionID, ConclusionID)
end

function SM_BW_Case:InitGameplayDispatcher()
  self.GameplaySystemDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
  if self.GameplaySystemDispatcher then
    self.GameplaySystemCaseBoardHandle = self.GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.CaseBoard)
    self.GameplaySystemCaseBoardHandle:RegistSystemActivePrepare(self, self.OnGameSystemCaseBoardActivePrepare)
    self.GameplaySystemCaseBoardHandle:RegistSystemActiveStart(self, self.OnGameSystemCaseBoardActiveStart)
    self.GameplaySystemCaseBoardHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemCaseBoardDeActivePrepare)
    self.GameplaySystemCaseBoardHandle:RegistSystemDeActiveStart(self, self.OnGameSystemCaseBoardDeActiveStart)
    self.GameplaySystemClueBoardHandle = self.GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.ClueBoard)
    self.GameplaySystemClueBoardHandle:RegistSystemActivePrepare(self, self.OnGameSystemClueBoardActivePrepare)
    self.GameplaySystemClueBoardHandle:RegistSystemActiveStart(self, self.OnGameSystemClueBoardActiveStart)
    self.GameplaySystemClueBoardHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemClueBoardDeActivePrepare)
    self.GameplaySystemClueBoardHandle:RegistSystemDeActiveStart(self, self.OnGameSystemClueBoardDeActiveStart)
  end
end

function SM_BW_Case:OnGameSystemCaseBoardActivePrepare(Params, OutActivePrepareParams)
  OutActivePrepareParams.PlayFadeIn = false
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutActivePrepareParams.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  OutActivePrepareParams.LoadSubModules = {
    "CaseUIModule"
  }
end

function SM_BW_Case:OnGameSystemCaseBoardActiveStart(Params)
  if self.GameplaySystemCaseBoardHandle ~= nil then
    _SP.Logger.Log("SM_BW_Case:OnGameSystemActiveStart")
    self.GameplaySystemCaseBoardHandle:OnSystemActiveFinished({BlinkBlackOut = false})
    local ClueBoardNewSubModule = self:GetOtherSubModule("CaseUIModule")
    if ClueBoardNewSubModule then
      ClueBoardNewSubModule:OpenCaseBoardFromGameplaySystem()
    else
      self:TryExitGameplaySystemCaseBoardHandle()
    end
  end
end

function SM_BW_Case:OnGameSystemCaseBoardDeActivePrepare(Params, OutDeActivePrepareParams)
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
  OutDeActivePrepareParams.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  OutDeActivePrepareParams.UnLoadSubModules = {
    "CaseUIModule"
  }
  OutDeActivePrepareParams.PlayFadeIn = false
end

function SM_BW_Case:OnGameSystemCaseBoardDeActiveStart()
  if self.GameplaySystemCaseBoardHandle ~= nil then
    self.GameplaySystemCaseBoardHandle:OnSystemDeActiveFinished()
  end
end

function SM_BW_Case:OnGameSystemClueBoardActivePrepare(Params, OutActivePrepareParams)
  OutActivePrepareParams.PlayFadeIn = false
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutActivePrepareParams.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  OutActivePrepareParams.LoadSubModules = {
    "CaseUIModule"
  }
end

function SM_BW_Case:OnGameSystemClueBoardActiveStart(Params)
  if self.GameplaySystemClueBoardHandle ~= nil then
    _SP.Logger.Log("SM_BW_Case:OnGameSystemActiveStart")
    self.GameplaySystemClueBoardHandle:OnSystemActiveFinished({BlinkBlackOut = false})
    local CaseParams = Params[1]
    if nil == CaseParams then
      _SP.Logger.LogError("SM_BW_Case:OnGameSystemActiveStart params Error.")
      self:TryExitGameplaySystemClueBoardHandle()
      return
    end
    if nil == CaseParams.CaseID then
      _SP.Logger.LogWarn("SM_BW_Case:OnGameSystemActiveStart with invalid CaseID")
      self:TryExitGameplaySystemClueBoardHandle()
      return
    end
    local ClueBoardNewSubModule = self:GetOtherSubModule("CaseUIModule")
    if ClueBoardNewSubModule then
      ClueBoardNewSubModule:OpenClueBoardFromGameplaySystem(CaseParams.CaseID)
    else
      self:TryExitGameplaySystemClueBoardHandle()
    end
  end
end

function SM_BW_Case:OnGameSystemClueBoardDeActivePrepare(Params, OutDeActivePrepareParams)
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
  OutDeActivePrepareParams.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
  OutDeActivePrepareParams.UnLoadSubModules = {
    "CaseUIModule"
  }
  OutDeActivePrepareParams.PlayFadeIn = false
end

function SM_BW_Case:OnGameSystemClueBoardDeActiveStart()
  if self.GameplaySystemClueBoardHandle ~= nil then
    self.GameplaySystemClueBoardHandle:OnSystemDeActiveFinished()
  end
end

function SM_BW_Case:TryExitGameplaySystemCaseBoardHandle()
  if self.GameplaySystemCaseBoardHandle ~= nil then
    self.GameplaySystemCaseBoardHandle:TryExit()
  end
end

function SM_BW_Case:TryExitGameplaySystemClueBoardHandle()
  if self.GameplaySystemClueBoardHandle ~= nil then
    self.GameplaySystemClueBoardHandle:TryExit()
  end
end

return SM_BW_Case
