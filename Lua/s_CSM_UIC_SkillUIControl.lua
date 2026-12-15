local s_CSM_UIC_SkillUIControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local UINameTypeByRoleId = {
  [0] = "UISkillDefault",
  [1001] = "UISkillMunin",
  [1002] = "UISkillMunin",
  [1502] = "UISkillGratia",
  [1003] = "UISkillFirtho",
  [1006] = "UISkillLorin",
  [1007] = "UISkillArgos",
  [1004] = "UISkillAlf",
  [1505] = "UISkillCynthia",
  [1005] = "UISkillGrimm",
  [1503] = "UISkillRex",
  [1504] = "UISkillRosy"
}
local CharacterWeaponTable = {
  [0] = 0,
  [1001] = 4,
  [1002] = 4,
  [1502] = 1,
  [1003] = 0,
  [1006] = 0,
  [1007] = 0,
  [1004] = 0,
  [1505] = 0,
  [1005] = 0,
  [1504] = 0
}
local StateShowTab = {
  [UE.EWorldState.EWS_Min] = 0,
  [UE.EWorldState.EWS_Normal] = 0,
  [UE.EWorldState.EWS_Focus] = 0,
  [UE.EWorldState.EWS_Interrogate] = 0,
  [UE.EWorldState.EWS_PreFight] = 0,
  [UE.EWorldState.EWS_Fight] = 1,
  [UE.EWorldState.EWS_PostFight] = 0,
  [UE.EWorldState.EWS_Dialogue] = 0,
  [UE.EWorldState.EWS_Die] = 0,
  [UE.EWorldState.EWS_Max] = 0
}
local WidgetNameByRoleId = {
  [0] = "UMG_SkillPDefault",
  [1001] = "UMG_SkillPMunin",
  [1002] = "UMG_SkillPMunin",
  [1003] = "UMG_SkillPFirtho",
  [1006] = "UMG_SkillPLorin",
  [1007] = "UMG_SkillPArgos",
  [1004] = "UMG_SkillPAlf",
  [1505] = "UMG_SkillPCynthia",
  [1005] = "UMG_SkillPGrimm",
  [1503] = "UMG_SkillPRex",
  [1504] = "UMG_SkillPRosy"
}

function s_CSM_UIC_SkillUIControl:InitAllSkillStatusBar()
  local StatusBar = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_StatusBar")
  for RoleID, BarWidgetName in pairs(WidgetNameByRoleId) do
    local SubModuleName = UINameTypeByRoleId[RoleID]
    local SubModule = self:GetOtherSubModule(SubModuleName)
    if SubModule then
      local Widget = SubModule:GetViewModel():GetWidgetBlueprintObject(BarWidgetName)
      if Widget then
        StatusBar:AddBarWidget(Widget)
        SubModule:GetViewModel():CloseWidget(BarWidgetName)
      else
        _SP.Logger.LogWarn("s_CSM_UIC_SkillUIControl:InitAllSkillStatusBar Widget is nil, BarWidgetName: %s", BarWidgetName)
      end
    else
      _SP.Logger.LogWarn("s_CSM_UIC_SkillUIControl:InitAllSkillStatusBar SubModule is nil, SubModuleName: %s", SubModuleName)
    end
  end
end

function s_CSM_UIC_SkillUIControl:OnConstruct(waitingList)
  self.curRoleID = 0
  self.IsRoleSelfUI = nil
  self.UMG_SkillSubModule = nil
  self.UMG_SkillBtnSubModule = nil
  self.CurSkillSubModuleName = nil
  self.CrosshairHitOpacity = nil
  self.ShowCrosshairHitTime = 1
  self.WorldState = -1
  self.CharacterIDsList = {}
  self.CharacterUMGList = {}
  self.RoleSkillActivateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnForegroundHeroSkillActivate, self, self.OnRoleSkillActivate)
end

function s_CSM_UIC_SkillUIControl:OnInitialize(waitingList)
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if self.CharacterOperatorSystem then
      self.OnRoleIdChangeEventHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleIdChange)
    else
      _SP.Logger.LogWarn("s_CSM_UIC_SkillUIControl : CharacterOperatorSystem is nil")
    end
  else
    _SP.Logger.LogWarn("s_CSM_UIC_SkillUIControl : RoleManagerModule is nil")
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_UIC_SkillUIControl : PlayerDetailDataModule not found !")
    return
  end
  self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if not self.CommonUISubModule then
    _SP.Logger.LogError("s_CSM_UIC_SkillUIControl: CommonUISubModule is nil")
    return
  end
  self.TeamDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.LogError("s_CSM_UIC_SkillUIControl : TeamDataSystem is nil")
    return
  end
  self.StatusBarProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterStatusBar,
    WidgetName = "UMG_StatusBar"
  })
  self.BattleOutReactorProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BattleOutReactorUI,
    WidgetName = "UMG_Reactor_BattleOutside"
  })
  self.BattleReactorProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BattleReactorUI,
    WidgetName = "UMG_ReactorWidget"
  })
  self.ProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.MainHeadList,
    WidgetName = "UMG_MainHeadList"
  })
  self.BattleHealthProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BattleHealthUI,
    WidgetName = "UMG_HealthBar"
  })
  self.OnActiveTeamChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnActiveTeamChange)
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self.UMG_SkillBtnSubModule = self.ParentSubModule:GetOtherSubModule("UISkillButton")
  if self.UMG_SkillBtnSubModule == nil then
    _SP.Logger.LogError("s_CSM_UIC_SkillUIControl : UMG_SkillBtnSubModule is nil")
    return
  end
end

function s_CSM_UIC_SkillUIControl:OnUnInitialize()
  if self.TeamDataSystem then
    self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self.OnActiveTeamChangeHandle)
  end
  if self.OnRoleIdChangeEventHandle then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.OnRoleIdChangeEventHandle)
    self.OnRoleIdChangeEventHandle = nil
  end
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
  self.CrosshairHitOpacity = nil
  self.ShowCrosshairHitTime = 1
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.RoleSkillActivateEventID)
  self.RoleSkillActivateEventID = nil
end

function s_CSM_UIC_SkillUIControl:OnActive()
  self:OnActiveTeamChange()
  self:OnRoleIdChange()
end

function s_CSM_UIC_SkillUIControl:OnClear(waitingList)
end

function s_CSM_UIC_SkillUIControl:OnCoreTick(DeltaTime)
  if self.WorldState == UE.EWorldState.EWS_Fight then
    self:RefreshSkillUI(DeltaTime)
  end
end

function s_CSM_UIC_SkillUIControl:RefreshSkillUI(TickDeltaTime)
  if not self.UMG_SkillBtnSubModule then
    return
  end
  if not self.PlayerDetailDataModule then
    return
  end
  local RoleList = self.PlayerDetailDataModule:GetCurrentTeamList()
  if not RoleList or 0 == #RoleList then
    return
  end
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfo then
    return
  end
  self.UMG_SkillBtnSubModule:SetSkillButtonBannedState(CharacterInfo)
  local ReturnOK, IsShowExecutionBtn = CharacterInfo:GetCurrentHasExecuteTarget_CPP()
  if ReturnOK then
    self.UMG_SkillBtnSubModule:SetShowExecutionBtn(IsShowExecutionBtn)
  end
  local ExecutionCD = CharacterInfo:GetPursuitCooldownPercent()
  self.UMG_SkillBtnSubModule:UpdateExecutionPercent(ExecutionCD)
  local UltimateValueMax, UltimateValueCur
  if self.UMG_SkillSubModule and self.UMG_SkillSubModule.OverrideUltSkillPer then
    UltimateValueMax, UltimateValueCur = self.UMG_SkillSubModule:OverrideUltSkillPer(CharacterInfo)
  else
    UltimateValueMax, UltimateValueCur = CharacterInfo:GetUltimateAmmoDepot_CPP()
  end
  if UltimateValueMax and UltimateValueCur then
    self.UMG_SkillBtnSubModule:UpdateUltimateBarPercent(UltimateValueCur, UltimateValueMax)
  end
  local UltSkillDepotID, UltSkillWeaponIndex = 99, 0
  local bHasAmmoUltSkillEnergy, UltimateCDCur, UltimateCDMax = false, 0, 0
  if self.UMG_SkillSubModule and self.UMG_SkillSubModule.OverrideUltSkillCD then
    bHasAmmoUltSkillEnergy, UltimateCDCur, UltimateCDMax = self.UMG_SkillSubModule:OverrideUltSkillCD(CharacterInfo)
  else
    bHasAmmoUltSkillEnergy, UltimateCDCur, UltimateCDMax = CharacterInfo:GetWeaponDepotAllBulletEnergy_CPP(UltSkillDepotID, UltSkillWeaponIndex)
  end
  if bHasAmmoUltSkillEnergy then
    local CDNum = UltimateCDMax - UltimateCDCur
    local UltimateCDTime = string.format("%.1f", CDNum)
    self.UMG_SkillBtnSubModule:UpdateUltimateCD(UltimateCDMax, UltimateCDCur, UltimateCDTime)
  end
  if self.UMG_SkillSubModule then
    self.UMG_SkillSubModule:UpdateEnergyInfoByTick(CharacterInfo, TickDeltaTime)
    local bHas, IsStrafeMode = CharacterInfo:GetStrafeMode_CPP()
    local IsChargingState = CharacterInfo:IsCurrentWeaponInChargingState()
    if self.UMG_SkillSubModule.UpdateChargingState then
      self.UMG_SkillSubModule:UpdateChargingState(IsChargingState)
    end
    self.UMG_SkillSubModule:ShowCrosshair(bHas, IsStrafeMode or IsChargingState)
    if bHas and (IsStrafeMode or IsChargingState) then
      self.UMG_SkillSubModule:UpdateCrosshairInfoByTick(CharacterInfo)
    end
  end
end

function s_CSM_UIC_SkillUIControl:OnRoleIdChange()
  if self.CharacterOperatorSystem then
    self.curRoleID = self.CharacterOperatorSystem:GetCurRoleID()
  else
    self.curRoleID = 0
  end
  local IsRoleSelfUI = self:ChangeSkillUI()
  if self.IsRoleSelfUI ~= IsRoleSelfUI then
    self.IsRoleSelfUI = IsRoleSelfUI
  end
end

function s_CSM_UIC_SkillUIControl:ChangeSkillUI()
  if not self.PlayerDetailDataModule then
    _SP.Logger.Log("s_CSM_UIC_SkillUIControl:ChangeSkillUI PlayerDetailDataModule is nil")
    return
  end
  if not self.CurSkillSubModuleName then
    self.CurSkillSubModuleName = UINameTypeByRoleId[0]
  end
  if self.curRoleID ~= nil then
    if self.UMG_SkillSubModule then
      self.UMG_SkillSubModule:SetUIOpen(false)
    end
    local curCharacterData = self.PlayerDetailDataModule:GetCharacterData(self.curRoleID)
    local SkillUINameKeyStr = nil ~= curCharacterData and UINameTypeByRoleId[curCharacterData.character_id] or nil
    if nil ~= SkillUINameKeyStr then
      self.CurSkillSubModuleName = SkillUINameKeyStr
    else
      self.CurSkillSubModuleName = UINameTypeByRoleId[0]
      _SP.Logger.Log(string.format("s_CSM_UIC_SkillUIControl:ChangeSkillUI Use Default SkillSubMOdule"))
    end
  end
  self.UMG_SkillSubModule = self.ParentSubModule:GetOtherSubModule(self.CurSkillSubModuleName)
  if nil == self.UMG_SkillSubModule then
    _SP.Logger.LogWarn(string.format("s_CSM_UIC_SkillUIControl:ChangeSkillUI Get UMG_SkillSubModule is nil"))
    return false
  end
  if self.UMG_SkillBtnSubModule then
    self.UMG_SkillBtnSubModule:OnRoleChange()
  end
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self:ShowByWorldState(WorldState)
  return true
end

function s_CSM_UIC_SkillUIControl:ShowByWorldState(WorldState)
  if self.UMG_SkillSubModule == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_UIC_SkillUIControl:ShowByWorldState UMG_SkillSubModule is nil   WorldState:%s", WorldState))
    return
  end
  if nil == self.UMG_SkillBtnSubModule then
    _SP.Logger.LogWarn(string.format("s_CSM_UIC_SkillUIControl:ShowByWorldState UMG_SkillBtnSubModule is nil   WorldState:%s", WorldState))
    return
  end
  if 1 == StateShowTab[WorldState] then
    self.WorldState = WorldState
    self:RefreshSkillUI(nil)
    _SP.Logger.Log(string.format("s_CSM_UIC_SkillUIControl:ShowByWorldState UMG_SkillSubModule Open UI "))
    self.UMG_SkillSubModule:SetUIOpen(true)
    self.UMG_SkillBtnSubModule:SetUIOpen(true)
  else
    self.WorldState = WorldState
    _SP.Logger.Log(string.format("s_CSM_UIC_SkillUIControl:ShowByWorldState UMG_SkillSubModule Close All UI   WorldState:%s", WorldState))
    self.UMG_SkillSubModule:SetUIOpen(false)
    self.UMG_SkillBtnSubModule:SetUIOpen(false)
  end
end

function s_CSM_UIC_SkillUIControl:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function s_CSM_UIC_SkillUIControl:ShowCrosshair(bHas, bSame)
  self.UMG_SkillSubModule:ShowCrosshair(bHas, bSame)
end

function s_CSM_UIC_SkillUIControl:SetShowVX_LeftKey(IsShow, IsPlayAnimEndTime)
  if not self.UMG_SkillBtnSubModule then
    return
  end
  self.UMG_SkillBtnSubModule:SetShowVX_LeftKey(IsShow, IsPlayAnimEndTime)
end

function s_CSM_UIC_SkillUIControl:RefreshBindKeyState()
  if self.UMG_SkillBtnSubModule then
    self.UMG_SkillBtnSubModule:RefreshBindKeyState()
  end
end

function s_CSM_UIC_SkillUIControl:ShowSkillButtonByState(SkillButtonStateInfo)
  if not self.UMG_SkillBtnSubModule then
    return
  end
  self.UMG_SkillBtnSubModule:ShowSkillButtonByState(SkillButtonStateInfo)
end

function s_CSM_UIC_SkillUIControl:OnRoleSkillActivate(SkillID)
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  local findGroup, SkillGroupID = CharacterInfo:FindSkillGroupID(SkillID)
  if findGroup then
    self.UMG_SkillBtnSubModule:UpdateCastSkillState(SkillGroupID)
  else
    _SP.Logger.LogFormat("s_CSM_UIC_SkillUIControl:OnRoleSkillActivate not find SkillGroupID with SkillID:", SkillID)
  end
end

function s_CSM_UIC_SkillUIControl:OnActiveTeamChange()
  if not self.PlayerDetailDataModule then
    _SP.Logger.Log("s_CSM_UIC_SkillUIControl:OnActiveTeamChange PlayerDetailDataModule is nil")
    return
  end
  local currentTeamList = self.PlayerDetailDataModule:GetCurrentTeamList()
  if not currentTeamList or 0 == #currentTeamList then
    _SP.Logger.LogWarn(string.format("s_CSM_UIC_SkillUIControl:OnActiveTeamChange GetCurrentTeamList is nil"))
    return
  end
  local curCharacterIDsList = {}
  local addCharacterIDsList = {}
  local removeCharacterIDsList = {}
  for k, v in pairs(currentTeamList) do
    if v and 0 ~= v then
      local roleBaseInfo = self.PlayerDetailDataModule:GetCharacterData(v)
      if roleBaseInfo then
        local characterID = roleBaseInfo.character_id
        local needLoad = true
        for k, v in pairs(self.CharacterIDsList) do
          if v == characterID then
            curCharacterIDsList[#curCharacterIDsList + 1] = v
            table.remove(self.CharacterIDsList, k)
            needLoad = false
            break
          end
        end
        if needLoad then
          addCharacterIDsList[#addCharacterIDsList + 1] = characterID
        end
      end
    end
  end
  removeCharacterIDsList = self.CharacterIDsList
  self.CharacterIDsList = curCharacterIDsList
  self:OnLoadCharacterWidget(addCharacterIDsList, removeCharacterIDsList)
end

function s_CSM_UIC_SkillUIControl:OnLoadCharacterWidget(addCharacterIDsList, removeCharacterIDsList)
  for k, v in pairs(addCharacterIDsList) do
    if UINameTypeByRoleId[v] then
      local curSkillSubModule = self.ParentSubModule:GetOtherSubModule(UINameTypeByRoleId[v])
      if curSkillSubModule then
        curSkillSubModule:OnLoadSkillsWidget(UINameTypeByRoleId[v])
        self.CharacterIDsList[#self.CharacterIDsList + 1] = v
      end
    end
  end
  for k, v in pairs(removeCharacterIDsList) do
    if UINameTypeByRoleId[v] then
      local curSkillSubModule = self.ParentSubModule:GetOtherSubModule(UINameTypeByRoleId[v])
      if curSkillSubModule then
        curSkillSubModule:OnDestroySKillsWidget()
      end
    end
  end
end

return s_CSM_UIC_SkillUIControl
