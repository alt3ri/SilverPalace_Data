local s_CSM_GT_GSD_GuideData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GT_GSD_GuideData:OnConstruct(waitingList)
end

function s_CSM_GT_GSD_GuideData:OnInitialize(waitingList)
  self.GuideModule = self:GetOtherSubModule("Guide")
  self:RegisterGameplaySystem()
  self.GuideID = 0
end

function s_CSM_GT_GSD_GuideData:OnUnInitialize()
  self:UnRegisterGameplaySystem()
  self.GuideID = 0
end

function s_CSM_GT_GSD_GuideData:RegisterGameplaySystem()
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.GuideTipsUI)
    self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
    self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
    self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  end
end

function s_CSM_GT_GSD_GuideData:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutActivePrepareParams.RequestGamePause = _SP.CommonDefine.PauseGameReason.UISystem
end

function s_CSM_GT_GSD_GuideData:OnGameSystemActiveStart(Params)
  local RealParams = Params[1]
  if not RealParams then
    self.GameplaySystemHandle:OnSystemActiveFinished()
    self.GameplaySystemHandle:TryExit()
    return
  end
  local ID = RealParams.GuideID
  if type(ID) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_GT_GSD_GuideData:OnGameSystemActiveStart: Invalid id = %s", tostring(ID))
    self.GameplaySystemHandle:OnSystemActiveFinished()
    self.GameplaySystemHandle:TryExit()
    return
  end
  if not ID then
    self.GameplaySystemHandle:OnSystemActiveFinished()
    self.GameplaySystemHandle:TryExit()
    return
  end
  if self.ParentSubModule and self.ParentSubModule:GetGuideTipsDisabled() then
    _SP.Logger.LogFormat("s_CSM_GT_GSD_GuideData:OnGameSystemActiveStart: GuideTipsDisabled id = %s", tostring(ID))
    self.GameplaySystemHandle:OnSystemActiveFinished()
    self.GameplaySystemHandle:TryExit()
    return
  end
  self.GuideID = ID
  local GuideData = self.ParentSubModule:GetSubModuleSystem("GuideData")
  GuideData:StartGuideByID(ID, self)
  self.ParentSubModule:GetViewModel():OpenWidget("UMG_GuideTips_2K")
  self.GameplaySystemHandle:OnSystemActiveFinished()
  self.ParentSubModule:OnGuideStart_ForAutomationTest(function()
    self.GameplaySystemHandle:TryExit()
  end)
end

function s_CSM_GT_GSD_GuideData:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
  OutDeActivePrepareParams.CancelGamePause = _SP.CommonDefine.PauseGameReason.UISystem
end

function s_CSM_GT_GSD_GuideData:OnGameSystemDeActiveStart(Params)
  self.GuideID = 0
  self.ParentSubModule:GetViewModel():CloseWidget("UMG_GuideTips_2K")
  self.GameplaySystemHandle:OnSystemDeActiveFinished()
end

function s_CSM_GT_GSD_GuideData:UnRegisterGameplaySystem()
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.GuideTipsUI)
  end
end

function s_CSM_GT_GSD_GuideData:OnSystemExit()
  if self.GameplaySystemHandle then
    self.GameplaySystemHandle:TryExit()
  end
end

function s_CSM_GT_GSD_GuideData:OnSystemExit_ForAutomationTest()
  if self.GameplaySystemHandle and self.GuideID and self.GuideID > 0 then
    self.GuideID = 0
    self.GameplaySystemHandle:OnSystemActiveFinished()
    self.GameplaySystemHandle:TryExit()
  end
end

return s_CSM_GT_GSD_GuideData
