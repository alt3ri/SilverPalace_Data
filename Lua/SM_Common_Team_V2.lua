local SM_Common_Team_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Team_V2.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Team_V2/SMC_Common_Team_V2"):New()
SM_Common_Team_V2.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Team_V2/SL_Common_Team_V2"):New()
local TeamSequenceID = 15006
local TeamGroupName = "MainMenu_TeamShow"
local SystemFunctionTypeTable = {
  [_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE] = _SP.SystemFunctionController.Config.SystemFunctionType.TeamShow,
  [_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_DUNGEON] = _SP.SystemFunctionController.Config.SystemFunctionType.TeamShow_Dungeon,
  [_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED] = _SP.SystemFunctionController.Config.SystemFunctionType.TeamShow_WantedPoster
}
local WidgetName_Main = "UMG_TeamMain"
local WidgetName_TeamShow = "UMG_TeamShow"
local WidgetName_TeamList = "UMG_TeamList"
local WidgetName_SelectList = "UMG_SelectList"

function SM_Common_Team_V2:OnInitialize(MainModuleConfig)
  self:UnBindOnSystemFunctionActive()
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
    self.Handle:RegisterOnSystemFunctionSwitchFinish(self, self.OnSystemFunctionSwitchFinish)
    self.Handle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.Handle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  self.Handle_Dungeon = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow_Dungeon)
  if nil ~= self.Handle_Dungeon then
    self.Handle_Dungeon:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle_Dungeon:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
    self.Handle_Dungeon:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.Handle_Dungeon:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  self.Handle_WantedPoster = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow_WantedPoster)
  if nil ~= self.Handle_WantedPoster then
    self.Handle_WantedPoster:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle_WantedPoster:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
    self.Handle_WantedPoster:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.Handle_WantedPoster:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("SM_Common_Team_V2 : PlayerDetailDataModule is nil")
    return
  end
  local TeamDataSystem = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not TeamDataSystem then
    _SP.Logger.LogWarn("SM_Common_Team_V2 : TeamDataSystem is nil")
    return
  end
  self.OnExitTeamHandle = TeamDataSystem:RegisterExitTeam(self, self.OnRoleCreated)
  self.IsBattle = false
  self.bCloseUI = false
  self.DeactiveRole = true
  self.bUnloadSequence = false
  self.isFirstShow = false
  self.isFirstTmpTeamActive = false
  self.bFadeInAnimationEnd = false
  self.SendChangeTeamMsg = false
  self.SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  if not self.SPSequenceManager then
    _SP.Logger.LogWarn("SM_Common_Team_V2 : SPSequenceManager is nil")
    return
  end
  self.SPSequenceSystem = self.SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  if not self.SPSequenceSystem then
    _SP.Logger.LogWarn("SM_Common_Team_V2 : SPSequenceSystem is nil")
    return
  end
  self.SequenceUnloadedBindID = self.SPSequenceSystem:RegisterSPSequenceUnloadedCallback(TeamSequenceID, self, self.OnSPSequenceUnloaded)
end

function SM_Common_Team_V2:SetIsBattle(IsBattle)
  self.IsBattle = IsBattle
end

function SM_Common_Team_V2:OnSPSequenceUnloaded()
  _SP.Logger.Log("s_CSM_T_TeamUISystem_V2:UnloadSequence End")
  self.bUnloadSequence = true
  self:DeActiveWait()
end

function SM_Common_Team_V2:UnloadSequence()
  if not self.SPSequenceSystem then
    _SP.Logger.LogWarn("SM_Common_Team_V2 : SPSequenceSystem is nil")
    return
  end
  self.SPSequenceSystem:StopSPSequence(TeamSequenceID)
  self.SPSequenceSystem:UnLoadSPSequence(TeamSequenceID)
end

function SM_Common_Team_V2:UnBindOnSystemFunctionActive()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
    self.Handle:UnRegisterOnSystemFunctionLoad()
    self.Handle:UnRegisterOnSystemFunctionUnLoad()
    self.Handle:UnRegisterOnSystemFunctionSwitchFinish()
  end
  if nil ~= self.Handle_Dungeon then
    self.Handle_Dungeon:UnRegisterOnSystemFunctionActive()
    self.Handle_Dungeon:UnRegisterOnSystemFunctionDeActive()
    self.Handle_Dungeon:UnRegisterOnSystemFunctionLoad()
    self.Handle_Dungeon:UnRegisterOnSystemFunctionUnLoad()
  end
  if nil ~= self.Handle_WantedPoster then
    self.Handle_WantedPoster:UnRegisterOnSystemFunctionActive()
    self.Handle_WantedPoster:UnRegisterOnSystemFunctionDeActive()
    self.Handle_WantedPoster:UnRegisterOnSystemFunctionLoad()
    self.Handle_WantedPoster:UnRegisterOnSystemFunctionUnLoad()
  end
  self.Handle = nil
  self.Handle_Dungeon = nil
  self.Handle_WantedPoster = nil
end

function SM_Common_Team_V2:OnUnInitialize()
  self:UnBindOnSystemFunctionActive()
  if self.SequenceUnloadedBindID ~= nil then
    if self.SPSequenceSystem then
      self.SPSequenceSystem:UnRegisterSPSequenceUnloadedCallback(TeamSequenceID, self.SequenceUnloadedBindID)
    end
    self.SequenceUnloadedBindID = nil
  end
  self:UnloadSequence()
  self.SPSequenceSystem = nil
  self.SPSequenceManager = nil
  if self.OnExitTeamHandle then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      local TeamDataSystem = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
      if TeamDataSystem then
        TeamDataSystem:UnRegisterExitTeam(self.OnExitTeamHandle)
        self.OnExitTeamHandle = nil
      end
    end
  end
end

function SM_Common_Team_V2:NeedAutoTickSystem()
  return true
end

function SM_Common_Team_V2:NeedAutoTickSubModule()
  return true
end

function SM_Common_Team_V2:OnCoreTick(deltaTime)
  if self.bReadyToSetCharacter and self.isOpenWidget then
    self.bReadyToSetCharacter = false
    self.isOpenWidget = false
  end
  if not self.SendChangeTeamMsg and self.bWaitAssembleTeam then
    self.bWaitAssembleTeam = false
    self:StartAssembleTeamWhenExitTeamUI("SendChangeTeamMsgResponse")
  end
end

function SM_Common_Team_V2:OnSubModuleActive(WaitingList)
  if not self.SPSequenceSystem then
    _SP.Logger.LogWarn("SM_Common_Team_V2 : SPSequenceSystem is nil")
    return
  end
  if self.SPSequenceSystem:LoadSPTeamBuildSequence(TeamSequenceID) then
    if self.SPSequenceLoadedBindID == nil then
      self.SPSequenceLoadedBindID = self.SPSequenceSystem:RegisterSPSequenceLoadedCallback(TeamSequenceID, self, self.OnSPSequenceLoaded)
      self.WaitingListHandle_LoadSequence = WaitingList:RegisterWaitingList(self.SubModulePath .. tostring("LoadSequence"))
    end
  else
    self:OnSPSequenceLoaded()
  end
end

function SM_Common_Team_V2:OnSubModuleClear(WaitingList)
  if self.SPSequenceLoadedBindID ~= nil then
    if self.SPSequenceSystem then
      self.SPSequenceSystem:UnRegisterSPSequenceLoadedCallback(TeamSequenceID, self.SPSequenceLoadedBindID)
    end
    self.SPSequenceLoadedBindID = nil
  end
  self.isFirstShow = false
  self.isFirstTmpTeamActive = false
  self.bFadeInAnimationEnd = false
end

function SM_Common_Team_V2:CheckCanClose()
  if self.WaitingListHandle_LoadSequence then
    return false
  end
  return true
end

function SM_Common_Team_V2:OnSPSequenceLoaded()
  if self.WaitingListHandle_LoadSequence then
    self.WaitingListHandle_LoadSequence:OnWaitingOver()
    self.WaitingListHandle_LoadSequence = nil
  end
  if self.SPSequenceLoadedBindID then
    if self.SPSequenceSystem then
      self.SPSequenceSystem:UnRegisterSPSequenceLoadedCallback(TeamSequenceID, self.SPSequenceLoadedBindID)
    end
    self.SPSequenceLoadedBindID = nil
  end
  if self.SPSequenceSystem then
    self.SPSequenceSystem:PlaySPSequence(TeamSequenceID)
  end
  self.bReadyToSetCharacter = true
end

function SM_Common_Team_V2:OnSystemFunctionActive(Params)
  local controller = self:GetViewModel():GetWidgetLuaObject(WidgetName_Main)
  if nil ~= controller and controller.bIsShow then
    return
  end
  self.SwitcherHandle = Params.SwitcherHandle
  local SwitchParamTable = Params.ActiveParams.TmpTeamShow
  if _SP.SPUtil.CountTableNum(SwitchParamTable) > 0 then
    self.SubSystems.TeamUISystem.TmpTeamType = SwitchParamTable.TmpTeamType
    self.SubSystems.TeamUISystem.TmpTeamID = SwitchParamTable.TmpTeamID
    self.SubSystems.TeamUISystem.TmpTeamData = SwitchParamTable.TmpTeamData
    self.SubSystems.TeamUISystem.PreviewTeamID = SwitchParamTable.TmpTeamID
    self.isFirstShow = true
    self.isFirstTmpTeamActive = true
  else
    self.SubSystems.TeamUISystem.TmpTeamType = 0
    self.SubSystems.TeamUISystem.TmpTeamID = 0
    self.SubSystems.TeamUISystem.TmpTeamData = nil
  end
  SwitchParamTable = nil
  if Params.ObserverParams and Params.ObserverParams.PreTeamCache then
    SwitchParamTable = Params.ObserverParams.PreTeamCache
  elseif Params.SwitcherParams then
    SwitchParamTable = Params.SwitcherParams
  end
  if _SP.SPUtil.CountTableNum(SwitchParamTable) > 0 then
    self.SubSystems.TeamUISystem.PreviewTeamID = SwitchParamTable.PreviewTeamID
    self.SubSystems.TeamUISystem.IsFirstActive = SwitchParamTable.IsFirstActive
  end
  _SP.UIManager:ResetAllNavigation()
  if self.SubSystems.TeamUISystem.IsFirstActive then
    self.SubSystems.TeamUISystem:TryInitTeamByCurrentTeam()
  end
  if self.isFirstShow == false or true == self.isFirstTmpTeamActive then
    self.SubSystems.TeamUISystem:PrepareOpenShow()
  end
  self:GetViewModel():OpenWidget(WidgetName_Main)
  self.isOpenWidget = true
end

function SM_Common_Team_V2:OnSystemFunctionDeActive(Params)
  if self.SwitcherHandle and self.SwitcherHandle:IsSwitcherParamsValuable() then
    self.SwitcherHandle:SetSwitcherParams(SystemFunctionTypeTable[self.SubSystems.TeamUISystem.TmpTeamType], {
      PreviewTeamID = self.SubSystems.TeamUISystem.PreviewTeamID,
      IsFirstActive = self.SubSystems.TeamUISystem.IsFirstActive
    })
  end
  local controller = self:GetViewModel():GetWidgetLuaObject(WidgetName_Main)
  if nil ~= controller then
    self:GetViewModel():CloseWidget(WidgetName_Main)
    self.isFirstTmpTeamActive = false
  end
  self.bFadeInAnimationEnd = false
  if self.NotBack2DungeonSystem then
    self.NotBack2DungeonSystem = false
    return
  end
  self.SubSystems.TeamUISystem:ResetCharacterFilterAndSort()
end

function SM_Common_Team_V2:TryExitSystem()
  if self.SwitcherHandle then
    self:ClearSystemFunctionObserverParams()
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_Team_V2:OnControllerFadeInAnimationEnd(WidgetName, ControllerID, SystemType)
  self.bFadeInAnimationEnd = true
  if WidgetName == WidgetName_Main then
    if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow") then
      self.Handle:OnSystemFunctionActiveFinish()
    end
    if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow_Dungeon") then
      self.Handle_Dungeon:OnSystemFunctionActiveFinish()
    end
    if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow_WantedPoster") then
      self.Handle_WantedPoster:OnSystemFunctionActiveFinish()
    end
  end
  if WidgetName == WidgetName_Main and self.isFirstShow == false then
    self:GetSubModuleSystem("TeamUISystem"):PlayOpenShow()
    self.isFirstShow = true
  end
  if WidgetName == WidgetName_Main and true == self.isFirstTmpTeamActive then
    self:GetSubModuleSystem("TeamUISystem"):PlayOpenShow()
    self.isFirstTmpTeamActive = false
  end
end

function SM_Common_Team_V2:OnControllerFadeOutAnimationEnd(WidgetName, ControllerID, SystemType)
  if WidgetName == WidgetName_Main then
    _SP.Logger.LogWithGFrameNumber("SM_Common_Team_V2:OnControllerFadeOutAnimationEnd, WidgetName: %s, SystemType: %s", WidgetName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
    if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow") then
      self:StartAssembleTeamWhenExitTeamUI("FadeOutAnimationEnd")
    end
    if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow_Dungeon") then
      self.Handle_Dungeon:OnSystemFunctionDeActiveFinish()
    end
    if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow_WantedPoster") then
      self.Handle_WantedPoster:OnSystemFunctionDeActiveFinish()
    end
  end
end

function SM_Common_Team_V2:StartAssembleTeamWhenExitTeamUI(Reason)
  if self.SendChangeTeamMsg then
    if self.bWaitAssembleTeam then
      _SP.Logger.LogWithGFrameNumber("SM_Common_Team_V2:StartAssembleTeamWhenExitTeamUI Has been start wait SendChangeTeamMsg, Reason: %s", Reason)
      return
    end
    self.bWaitAssembleTeam = true
    _SP.Logger.LogWithGFrameNumber("SM_Common_Team_V2:StartAssembleTeamWhenExitTeamUI Wait SendChangeTeamMsg, Reason: %s", Reason)
    return
  end
  if self.StartAssembleTeamReason then
    _SP.Logger.LogWithGFrameNumber("SM_Common_Team_V2:StartAssembleTeamWhenExitTeamUI already started, StartAssembleTeamReason: %s", self.StartAssembleTeamReason)
    return
  end
  self.StartAssembleTeamReason = Reason
  _SP.Logger.LogWithGFrameNumber("SM_Common_Team_V2:StartAssembleTeamWhenExitTeamUI, Reason: %s", Reason)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local TeamDataSystem = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
    if TeamDataSystem then
      self.bCloseUI = true
      TeamDataSystem:OnRequestExitTeam()
    else
      self:OnRoleCreated()
    end
  else
    self:OnRoleCreated()
  end
end

function SM_Common_Team_V2:DeActiveWait()
  if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow") then
    self.DeactiveRole = false
    self.UnluadSequence = false
    self.Handle:OnSystemFunctionDeActiveFinish()
  end
  if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow_Dungeon") then
    self.DeactiveRole = false
    self.UnluadSequence = false
    self.Handle_Dungeon:OnSystemFunctionDeActiveFinish()
  end
  if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow_WantedPoster") then
    self.DeactiveRole = false
    self.UnluadSequence = false
    self.Handle_WantedPoster:OnSystemFunctionDeActiveFinish()
  end
end

function SM_Common_Team_V2:OnRoleCreated()
  if self.IsBattle then
    return
  end
  self.bCloseUI = false
  self.Handle:OnSystemFunctionDeActiveFinish()
end

function SM_Common_Team_V2:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result, SystemFunctionType)
  if SystemFunctionGroup_From == SystemFunctionGroup_Belong then
    self.StartAssembleTeamReason = nil
    self.bWaitAssembleTeam = false
    _SP.Logger.LogWithGFrameNumber("SM_Common_Team_V2:OnSystemFunctionSwitchFinish, StartAssembleTeamReason reset to nil")
  end
end

function SM_Common_Team_V2:SetSystemFunctionObserverParams()
end

function SM_Common_Team_V2:ClearSystemFunctionObserverParams()
  local TeamUISystemObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(SystemFunctionTypeTable[self.SubSystems.TeamUISystem.TmpTeamType])
  if TeamUISystemObserverHandle then
    TeamUISystemObserverHandle:ClearObserverParams("PreTeamCache")
  end
end

function SM_Common_Team_V2:OnSystemFunctionLoad(Params, WaitingList)
  self.bFadeInAnimationEnd = false
  if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow_Dungeon") then
    self.SubSystems.TeamUISystem:RequestTmpTeamInfoOnSystemFunctionLoad(Params, WaitingList)
  end
  if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow_WantedPoster") then
    self.SubSystems.TeamUISystem:RequestTmpTeamInfoOnSystemFunctionLoad(Params, WaitingList)
  end
end

function SM_Common_Team_V2:OnSystemFunctionUnLoad(Params)
end

return SM_Common_Team_V2
