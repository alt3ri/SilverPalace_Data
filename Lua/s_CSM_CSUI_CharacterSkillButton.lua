local s_CSM_CSUI_CharacterSkillButton = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CSUI_CharacterSkillButton:OnInitialize()
  self:LocalTable()
  local RoleManagerModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if self.CharacterOperatorSystem then
      self.OnRoleIdChangeEventHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleIdChange)
    else
      _SP.Logger.LogWarn("s_SkillUI_Control: CharacterOperatorSystem is nil")
    end
  else
    _SP.Logger.LogWarn("s_SkillUI_Control: RoleManagerModule is nil")
  end
  self.PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_SkillUI_Control: PlayerDetailDataModule not found")
    return
  end
  self.TeamDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.LogError("s_SkillUI_Control: TeamDataSystem is nil")
    return
  end
  self.SkillUIModule = self.ParentSubModule:GetOtherSubModule("SkillUI")
  if not self.SkillUIModule then
    _SP.Logger.LogError("s_SkillUI_Control: SkillUIModule is nil")
    return
  end
  self.ShowSkillUI = false
  self.SM_UIController = self.ParentSubModule:GetOtherSubModule("CommonUISubModule")
  if not self.SM_UIController then
    _SP.Logger.LogError("s_SkillUI_Control.SM_UIController is nil")
    return
  end
  self.SkillNoticeIconSys = self.SM_UIController:GetSubModuleSystem("NoticeSkillIcon")
  if not self.SkillNoticeIconSys then
    _SP.Logger.LogError("s_SkillUI_Control: SkillNoticeIconSys is nil")
    return
  end
  self.OnActiveTeamChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnActiveTeamChange)
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self.hasValidTeam = false
  _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillButtonIconTable)
end

function s_CSM_CSUI_CharacterSkillButton:OnConstruct()
  self.curRoleID = 0
  self.RoleSkillActivateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnForegroundHeroSkillActivate, self, self.OnRoleSkillActivate)
end

function s_CSM_CSUI_CharacterSkillButton:LocalTable()
  self.ShowWorldState = {}
  local WorldState = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SkillUIWorldStateTable)
  for _, WorldStateStr in pairs(WorldState) do
    for _, WorldStateList in pairs(WorldStateStr.WorldStateList) do
      local WorldState = UE.EWorldState[WorldStateList]
      if WorldState then
        self.ShowWorldState[WorldState] = true
      end
    end
  end
end

function s_CSM_CSUI_CharacterSkillButton:OnUnInitialize()
  if self.TeamDataSystem then
    self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self.OnActiveTeamChangeHandle)
  end
  if self.OnRoleIdChangeEventHandle then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.OnRoleIdChangeEventHandle)
    self.OnRoleIdChangeEventHandle = nil
  end
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.RoleSkillActivateEventID)
  self.RoleSkillActivateEventID = nil
end

function s_CSM_CSUI_CharacterSkillButton:OnCoreTick(DeltaTime)
  if not self.bActive then
    return
  end
  if self.WorldState == UE.EWorldState.EWS_Fight then
    self:RefreshSkillUI(DeltaTime)
    self:UpdateResourcePromptTick(DeltaTime)
  end
end

function s_CSM_CSUI_CharacterSkillButton:GetSkillWidgetName()
  return "UMG_SkillCharacter"
end

function s_CSM_CSUI_CharacterSkillButton:GetSkillWidgetLuaObject()
  local ViewModel = self.ParentSubModule:GetViewModel()
  if not ViewModel then
    return nil
  end
  return ViewModel:GetWidgetLuaObject(self:GetSkillWidgetName())
end

function s_CSM_CSUI_CharacterSkillButton:LogUnsupportedApi(ApiName, SupportPlatform)
  self.WarnedUnsupportedApiMap = self.WarnedUnsupportedApiMap or {}
  if self.WarnedUnsupportedApiMap[ApiName] then
    return
  end
  self.WarnedUnsupportedApiMap[ApiName] = true
  _SP.Logger.LogWarn("s_CSM_CSUI_CharacterSkillButton:%s \228\187\133 %s \229\185\179\229\143\176\230\156\137\229\174\158\231\142\176, \229\189\147\229\137\141\229\185\179\229\143\176\232\176\131\231\148\168\232\162\171\229\191\189\231\149\165", ApiName, SupportPlatform)
end

function s_CSM_CSUI_CharacterSkillButton:GetCommonIconPath(IconKey)
  local CommonIconPath = self.ParentSubModule.SubModuleConfig.CommonIconPath
  return CommonIconPath and CommonIconPath[IconKey]
end

function s_CSM_CSUI_CharacterSkillButton:GetFoolProofTipsText(InType)
  local FoolProof_PopData = self.ParentSubModule.SubModuleConfig.FoolProof_PopData
  return FoolProof_PopData and FoolProof_PopData[InType]
end

function s_CSM_CSUI_CharacterSkillButton:UpdateResourcePrompt(PromptResultList)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate or not c_UMG_Ultimate.UpdateResourcePrompt then
    return
  end
  c_UMG_Ultimate:UpdateResourcePrompt(PromptResultList)
end

function s_CSM_CSUI_CharacterSkillButton:UpdateResourcePromptTick(DeltaTime)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate or not c_UMG_Ultimate.UpdateResourcePromptTick then
    return
  end
  c_UMG_Ultimate:UpdateResourcePromptTick(DeltaTime)
end

function s_CSM_CSUI_CharacterSkillButton:OnEnterWorldState(fromState, toState)
  if not self.ShowSkillUI then
    _SP.Logger.LogFormat("s_CSM_CSUI_CharacterSkillButton:OnEnterWorldState SystemDeActive")
    self:ShowByWorldState()
    return
  end
  _SP.Logger.LogFormat("s_CSM_CSUI_CharacterSkillButton:OnEnterWorldState Normal")
  self:ShowByWorldState(toState.EWS)
end

function s_CSM_CSUI_CharacterSkillButton:SetUIOpen(IsOpen)
  self.ParentSubModule:SetUIOpen(IsOpen, self:GetSkillWidgetName())
end

function s_CSM_CSUI_CharacterSkillButton:OnActiveTeamChange()
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogFormat("s_SkillUI_Control:OnActiveTeamChange PlayerDetailDataModule is nil")
    return
  end
  local currentTeamList = self.PlayerDetailDataModule:GetCurrentTeamList()
  if not currentTeamList or 0 == #currentTeamList then
    self.hasValidTeam = false
  else
    self.hasValidTeam = true
  end
end

function s_CSM_CSUI_CharacterSkillButton:OnShowFoolAnimation(InType)
  self:LogUnsupportedApi("OnShowFoolAnimation", "MOBILE")
end

function s_CSM_CSUI_CharacterSkillButton:OnRoleIdChange()
  if self.CharacterOperatorSystem then
    self.curRoleID = self.CharacterOperatorSystem:GetCurRoleID()
  else
    self.curRoleID = 0
  end
  self:OnRoleChange()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self:ShowByWorldState(WorldState)
end

function s_CSM_CSUI_CharacterSkillButton:OnActive()
  self.bActive = true
  self:OnRoleIdChange()
end

function s_CSM_CSUI_CharacterSkillButton:OnClear(waitingList)
  self.bActive = false
end

function s_CSM_CSUI_CharacterSkillButton:ShowByWorldState(WorldState)
  _SP.Logger.LogFormat("s_CSM_CSUI_CharacterSkillButton:ShowByWorldState %s", WorldState)
  if self.ShowWorldState and self.ShowWorldState[WorldState] then
    self.WorldState = WorldState
    self:RefreshSkillUI(nil)
    self:SetUIOpen(true)
  else
    self.WorldState = WorldState
    self:SetUIOpen(false)
  end
end

function s_CSM_CSUI_CharacterSkillButton:ShowBySystemActive(show)
  if show then
    self.WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
    self:RefreshSkillUI(nil)
    self:SetUIOpen(true)
    self.ShowSkillUI = true
    _SP.Logger.Log("s_SkillUI_Control:ShowBySystemActive show is true")
  else
    self.WorldState = nil
    self:SetUIOpen(false)
    self.ShowSkillUI = false
    _SP.Logger.Log("s_SkillUI_Control:ShowBySystemActive show is false")
  end
end

function s_CSM_CSUI_CharacterSkillButton:RefreshSkillUI(TickDeltaTime)
  if not self.PlayerDetailDataModule then
    return
  end
  local currentTeamList = self.PlayerDetailDataModule:GetCurrentTeamList()
  if not currentTeamList or 0 == #currentTeamList then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo then
    return
  end
  local SkillButtonPromptInfo = CharacterInfo:GetResourcePromptResults_CPP()
  self:UpdateResourcePrompt(SkillButtonPromptInfo)
  local CurSkillSystem = self.SkillUIModule:GetCurrentSkillSystem()
  self:SetSkillButtonBannedState(CharacterInfo)
  local bCanCastSkillGroupL = nil == CurSkillSystem or CurSkillSystem:CheckSkillCanBeUsed()
  self:SetSkillIconDimEnabled(not bCanCastSkillGroupL)
  local ReturnOK, IsShowExecutionBtn = CharacterInfo:GetCurrentHasExecuteTarget_CPP()
  local InExecuting = CharacterInfo:IsCharacterInExecuteSkill_CPP()
  if self.LastExecLogReturnOK ~= ReturnOK or self.LastExecLogIsShowExecutionBtn ~= IsShowExecutionBtn or self.LastExecLogInExecuting ~= InExecuting then
    self.LastExecLogReturnOK = ReturnOK
    self.LastExecLogIsShowExecutionBtn = IsShowExecutionBtn
    self.LastExecLogInExecuting = InExecuting
    _SP.Logger.LogFormat("s_CSM_CSUI_CharacterSkillButton:RefreshSkillUI ReturnOK %s, IsShowExecutionBtn %s, InExecuting %s", ReturnOK, IsShowExecutionBtn, InExecuting)
  end
  if ReturnOK then
    self:SetShowExecutionBtn(IsShowExecutionBtn and not InExecuting)
  end
  local bHas, timePercent = CharacterInfo:GetExecuteTargetStunTimePercent_CPP()
  if bHas then
    self:UpdateExecutionPercent(timePercent)
  end
  local UltimateValueMax, UltimateValueCur, bChangeUltimateIconDimEnabled
  if CurSkillSystem and CurSkillSystem.OverrideUltSkillPer then
    UltimateValueMax, UltimateValueCur, bChangeUltimateIconDimEnabled = CurSkillSystem:OverrideUltSkillPer(CharacterInfo)
  else
    UltimateValueMax, UltimateValueCur = CharacterInfo:GetUltimateAmmoDepot_CPP()
  end
  self:SetUltimateIconDimEnabled(bChangeUltimateIconDimEnabled)
  if UltimateValueMax and UltimateValueCur then
    self:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
  end
  local UltSkillDepotID, UltSkillWeaponIndex = 99, 0
  local bHasAmmoUltSkillEnergy, UltimateCDCur, UltimateCDMax = false, 0, 0
  if CurSkillSystem and CurSkillSystem.OverrideUltSkillCD then
    bHasAmmoUltSkillEnergy, UltimateCDCur, UltimateCDMax = CurSkillSystem:OverrideUltSkillCD(CharacterInfo)
  else
    bHasAmmoUltSkillEnergy, UltimateCDCur, UltimateCDMax = CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(UltSkillDepotID, UltSkillWeaponIndex)
  end
  if bHasAmmoUltSkillEnergy then
    local CDNum = UltimateCDMax - UltimateCDCur
    local UltimateCDTime = string.format("%.1f", CDNum)
    self:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
  end
  if self.SkillNoticeIconSys then
    self.SkillNoticeIconSys:UpdateEnergyInfoByTick(CharacterInfo)
  end
end

function s_CSM_CSUI_CharacterSkillButton:OnRoleChange()
  if _SP.WorldStateSystem:GetCurrentWorldState() ~= UE.EWorldState.EWS_Fight then
    return
  end
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:OnRoleChange()
end

function s_CSM_CSUI_CharacterSkillButton:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
end

function s_CSM_CSUI_CharacterSkillButton:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
end

function s_CSM_CSUI_CharacterSkillButton:SetUltimateIconDimEnabled(bDimEnabled)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:SetUltimateIconDimEnabled(bDimEnabled)
end

function s_CSM_CSUI_CharacterSkillButton:SetSkillIconDimEnabled(bDimEnabled)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:SetSkillIconDimEnabled(bDimEnabled)
end

function s_CSM_CSUI_CharacterSkillButton:UpdateExecutionPercent(TimePercent)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:UpdateExecutionPercent(TimePercent)
end

function s_CSM_CSUI_CharacterSkillButton:SetSkillButtonBannedState(CharacterInfo)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:SetSkillButtonBannedState(CharacterInfo)
end

function s_CSM_CSUI_CharacterSkillButton:SetShowExecutionBtn(IsShow)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:SetShowExecutionBtn(IsShow)
end

function s_CSM_CSUI_CharacterSkillButton:RefreshBindKeyState()
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:RefreshBindKeyState()
end

function s_CSM_CSUI_CharacterSkillButton:ShowSkillButtonByState(SkillButtonStateInfo)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:ShowSkillButtonByState(SkillButtonStateInfo)
end

function s_CSM_CSUI_CharacterSkillButton:UpdateSkillIcon()
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:UpdateSkillIcon()
end

function s_CSM_CSUI_CharacterSkillButton:UpdateCastSkillState(SkillGroupID)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:UpdateCastSkillState(SkillGroupID)
end

function s_CSM_CSUI_CharacterSkillButton:OnRoleSkillActivate(SkillID)
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo then
    return
  end
  local findGroup, SkillGroupID = CharacterInfo:FindSkillGroupID(SkillID)
  if findGroup then
    self:UpdateCastSkillState(SkillGroupID)
  end
end

function s_CSM_CSUI_CharacterSkillButton:SwitchToEasyMode(bEasyMode)
  local c_UMG_Ultimate = self:GetSkillWidgetLuaObject()
  if not c_UMG_Ultimate then
    return
  end
  c_UMG_Ultimate:SetEasyModeIconVisible(bEasyMode)
end

function s_CSM_CSUI_CharacterSkillButton:IsAdaptiveSystemEnable()
  local BattleCommonSubModule = self:GetOtherSubModule("BattleCommon")
  if not BattleCommonSubModule then
    return false
  end
  local AdaptiveDifficultySystem = BattleCommonSubModule:GetAdaptiveDifficultySystem()
  if not AdaptiveDifficultySystem then
    return false
  end
  return AdaptiveDifficultySystem:IsSystemEnabled()
end

return s_CSM_CSUI_CharacterSkillButton
