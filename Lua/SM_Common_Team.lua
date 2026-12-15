local SM_Common_Team = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Team.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Team/SMC_Common_Team"):New()
SM_Common_Team.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Team/SL_Common_Team"):New()
local TeamSequenceID = 15006
local TeamGroupName = "MainMenu_TeamShow"
local SystemFunctionTypeTable = {
  [_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE] = _SP.SystemFunctionController.Config.SystemFunctionType.TeamShow,
  [_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_DUNGEON] = _SP.SystemFunctionController.Config.SystemFunctionType.TeamShow_Dungeon,
  [_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED] = _SP.SystemFunctionController.Config.SystemFunctionType.TeamShow_WantedPoster
}

function SM_Common_Team:OnInitialize(MainModuleConfig)
  self:UnBindOnSystemFunctionActive()
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
    self.Handle:RegisterOnSystemFunctionSwitchFinish(self, self.OnSystemFunctionSwitchFinish)
    self.Handle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  self.Handle_Dungeon = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow_Dungeon)
  if nil ~= self.Handle_Dungeon then
    self.Handle_Dungeon:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle_Dungeon:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
    self.Handle_Dungeon:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  self.Handle_WantedPoster = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.TeamShow_WantedPoster)
  if nil ~= self.Handle_WantedPoster then
    self.Handle_WantedPoster:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle_WantedPoster:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
    self.Handle_WantedPoster:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnLoad)
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("SM_Common_Team : PlayerDetailDataModule is nil")
    return
  end
  local TeamDataSystem = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not TeamDataSystem then
    _SP.Logger.LogWarn("SM_Common_Team : TeamDataSystem is nil")
    return
  end
  self.OnExitTeamHandle = TeamDataSystem:RegisterExitTeam(self, self.OnRoleCreated)
  self.IsBattle = false
  self.bCloseUI = false
  self.DeactiveRole = true
  self.bUnloadSequence = false
  self.isFirstShow = false
  self.isFirstTmpTeamActive = false
  self.SendChangeTeamMsg = false
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  if not self.SPSequenceManager then
    _SP.Logger.LogWarn("SM_Common_Team : SPSequenceManager is nil")
    return
  end
  self.SPSequenceSystem = self.SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  if not self.SPSequenceSystem then
    _SP.Logger.LogWarn("SM_Common_Team : SPSequenceSystem is nil")
    return
  end
  self.SequenceUnloadedBindID = self.SPSequenceSystem:RegisterSPSequenceUnloadedCallback(TeamSequenceID, self, self.OnSPSequenceUnloaded)
end

function SM_Common_Team:SetIsBattle(IsBattle)
  self.IsBattle = IsBattle
end

function SM_Common_Team:OnSPSequenceUnloaded()
  _SP.Logger.Log("s_CSM_T_TeamUISystem:UnloadSequence End")
  self.bUnloadSequence = true
  self:DeActiveWait()
end

function SM_Common_Team:UnloadSequence()
  if not self.SPSequenceSystem then
    _SP.Logger.LogWarn("SM_Common_Team : SPSequenceSystem is nil")
    return
  end
  self.SPSequenceSystem:StopSPSequence(TeamSequenceID)
  self.SPSequenceSystem:UnLoadSPSequence(TeamSequenceID)
end

function SM_Common_Team:UnBindOnSystemFunctionActive()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
    self.Handle:UnRegisterOnSystemFunctionUnLoad()
    self.Handle:UnRegisterOnSystemFunctionSwitchFinish()
  end
  if nil ~= self.Handle_Dungeon then
    self.Handle_Dungeon:UnRegisterOnSystemFunctionActive()
    self.Handle_Dungeon:UnRegisterOnSystemFunctionDeActive()
    self.Handle_Dungeon:UnRegisterOnSystemFunctionUnLoad()
  end
  if nil ~= self.Handle_WantedPoster then
    self.Handle_WantedPoster:UnRegisterOnSystemFunctionActive()
    self.Handle_WantedPoster:UnRegisterOnSystemFunctionDeActive()
    self.Handle_WantedPoster:UnRegisterOnSystemFunctionUnLoad()
  end
  self.Handle = nil
  self.Handle_Dungeon = nil
  self.Handle_WantedPoster = nil
end

function SM_Common_Team:OnUnInitialize()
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
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
end

function SM_Common_Team:NeedAutoTickSystem()
  return true
end

function SM_Common_Team:NeedAutoTickSubModule()
  return true
end

function SM_Common_Team:OnCoreTick(deltaTime)
  if self.bReadyToSetCharacter and self.isOpenWidget then
    self.bReadyToSetCharacter = false
    self.isOpenWidget = false
  end
  if not self.SendChangeTeamMsg and self.bWaitAssembleTeam then
    self.bWaitAssembleTeam = false
    self:StartAssembleTeamWhenExitTeamUI("SendChangeTeamMsgResponse")
  end
end

function SM_Common_Team:OnSubModuleActive(WaitingList)
  if not self.SPSequenceSystem then
    _SP.Logger.LogWarn("SM_Common_Team : SPSequenceSystem is nil")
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

function SM_Common_Team:OnSubModuleClear(WaitingList)
  if self.SPSequenceLoadedBindID ~= nil then
    if self.SPSequenceSystem then
      self.SPSequenceSystem:UnRegisterSPSequenceLoadedCallback(TeamSequenceID, self.SPSequenceLoadedBindID)
    end
    self.SPSequenceLoadedBindID = nil
  end
  self.isFirstShow = false
  self.isFirstTmpTeamActive = false
end

function SM_Common_Team:CheckCanClose()
  if self.WaitingListHandle_LoadSequence then
    return false
  end
  return true
end

function SM_Common_Team:OnSPSequenceLoaded()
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

function SM_Common_Team:OnSystemFunctionActive(Params)
  if self.GuideParams then
    self.GuideParams = nil
    return
  end
  self.GuideParams = nil ~= Params.ObserverParams and Params.ObserverParams.Guide_Highlight or nil
  if self.GuideParams then
    return
  end
  local controller1, controller2 = self:GetViewModel():GetWidgetLuaObject("UMG_Team_Main"), self:GetViewModel():GetWidgetLuaObject("UMG_Team_Select")
  if nil ~= controller1 and controller1.bIsShow or nil ~= controller2 and controller2.bIsShow then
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
    if self.SubSystems.TeamUISystem.IsFirstActive then
      self.SubSystems.TeamUISystem:ShowLoadingBtns(false)
    end
  end
  _SP.UIManager:ResetAllNavigation()
  self:GetViewModel():OpenWidget("UMG_Team_Main")
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.isOpenWidget = true
end

function SM_Common_Team:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function SM_Common_Team:OnSystemFunctionDeActive(Params)
  if self.SwitcherHandle and self.SwitcherHandle:IsSwitcherParamsValuable() then
    self.SwitcherHandle:SetSwitcherParams(SystemFunctionTypeTable[self.SubSystems.TeamUISystem.TmpTeamType], {
      PreviewTeamID = self.SubSystems.TeamUISystem.PreviewTeamID,
      IsFirstActive = self.SubSystems.TeamUISystem.IsFirstActive
    })
  end
  local controller = self:GetViewModel():GetWidgetLuaObject("UMG_Team_Main")
  if nil ~= controller then
    self:GetViewModel():CloseWidget("UMG_Team_Main")
    self.isFirstTmpTeamActive = false
  end
  controller = self:GetViewModel():GetWidgetLuaObject("UMG_Team_Select")
  if nil ~= controller then
    self:GetViewModel():CloseWidget("UMG_Team_Select")
  end
  if self.NotBack2DungeonSystem then
    self.NotBack2DungeonSystem = false
    return
  end
  self.SubSystems.TeamUISystem:ResetCharacterFilterAndSort()
end

function SM_Common_Team:TryExitSystem()
  if self.SwitcherHandle then
    self:ClearSystemFunctionObserverParams()
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_Team:OnControllerFadeInAnimationEnd(WidgetName, ControllerID, SystemType)
  if "UMG_Team_Main" == WidgetName or "UMG_Team_Select" == WidgetName then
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
  if "UMG_Team_Main" == WidgetName and self.isFirstShow == false then
    self:GetSubModuleSystem("TeamUISystem"):PlayOpenShow()
    self.isFirstShow = true
  end
  if "UMG_Team_Main" == WidgetName and true == self.isFirstTmpTeamActive then
    self:GetSubModuleSystem("TeamUISystem"):PlayOpenShow()
    self.isFirstTmpTeamActive = false
  end
end

function SM_Common_Team:OnControllerFadeOutAnimationEnd(WidgetName, ControllerID, SystemType)
  if "UMG_Team_Main" == WidgetName or "UMG_Team_Select" == WidgetName or "UMG_ElementEntrance" == WidgetName then
    _SP.Logger.LogWithGFrameNumber("SM_Common_Team:OnControllerFadeOutAnimationEnd, WidgetName: %s, SystemType: %s", WidgetName, _SP.SystemFunctionController:GetSystemFunctionName(SystemType))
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

function SM_Common_Team:StartAssembleTeamWhenExitTeamUI(Reason)
  if self.SendChangeTeamMsg then
    if self.bWaitAssembleTeam then
      _SP.Logger.LogWithGFrameNumber("SM_Common_Team:StartAssembleTeamWhenExitTeamUI Has been start wait SendChangeTeamMsg, Reason: %s", Reason)
      return
    end
    self.bWaitAssembleTeam = true
    _SP.Logger.LogWithGFrameNumber("SM_Common_Team:StartAssembleTeamWhenExitTeamUI Wait SendChangeTeamMsg, Reason: %s", Reason)
    return
  end
  if self.StartAssembleTeamReason then
    _SP.Logger.LogWithGFrameNumber("SM_Common_Team:StartAssembleTeamWhenExitTeamUI already started, StartAssembleTeamReason: %s", self.StartAssembleTeamReason)
    return
  end
  self.StartAssembleTeamReason = Reason
  _SP.Logger.LogWithGFrameNumber("SM_Common_Team:StartAssembleTeamWhenExitTeamUI, Reason: %s", Reason)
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

function SM_Common_Team:DeActiveWait()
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

function SM_Common_Team:OnRoleCreated()
  if self.IsBattle then
    return
  end
  self.bCloseUI = false
  self:OnExitTeam()
  self.Handle:OnSystemFunctionDeActiveFinish()
end

function SM_Common_Team:OnExitTeam()
end

function SM_Common_Team:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result, SystemFunctionType)
  if SystemFunctionGroup_From == SystemFunctionGroup_Belong then
    self.StartAssembleTeamReason = nil
    self.bWaitAssembleTeam = false
    _SP.Logger.LogWithGFrameNumber("SM_Common_Team:OnSystemFunctionSwitchFinish, StartAssembleTeamReason reset to nil")
  end
end

function SM_Common_Team:SetSystemFunctionObserverParams()
end

function SM_Common_Team:ClearSystemFunctionObserverParams()
  local TeamUISystemObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(SystemFunctionTypeTable[self.SubSystems.TeamUISystem.TmpTeamType])
  if TeamUISystemObserverHandle then
    TeamUISystemObserverHandle:ClearObserverParams("PreTeamCache")
  end
end

function SM_Common_Team:OnInputDeviceChanged(DeviceType)
  local ViewModelHere = self:GetViewModel()
  if 2 == DeviceType then
    ViewModelHere:SetWidgetLuaBindingValueNoControllerID("GamepadVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    ViewModelHere:SetWidgetLuaBindingValueNoControllerID("GamepadVisi", UE.ESlateVisibility.Collapsed)
  end
end

function SM_Common_Team:OnSystemFunctionUnLoad(Params)
  if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow") then
  end
  if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow_Dungeon") then
    self:OnExitTeam()
  end
  if _SP.SystemFunctionController:IsGroupSwitching("MainMenu_TeamShow_WantedPoster") then
    self:OnExitTeam()
  end
end

return SM_Common_Team
