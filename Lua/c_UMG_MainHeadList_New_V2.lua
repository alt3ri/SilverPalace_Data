local c_UMG_MainHeadList_New_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MainHeadList_New_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_Head01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Head04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailModule then
    self.BindTeamRoleCreatedID = self.PlayerDetailModule:RegisterOnTeamRoleCreated(self, self.OnTeamRoleCreated)
    self.TeamDataSystem = self.PlayerDetailModule:GetSubModuleSystem("TeamData")
    if self.TeamDataSystem then
      self.OnActiveTeamChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnActiveTeamChange)
    else
      _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2 : TeamDataSystem is nil")
    end
    self.OnCharacterOverrideApplyHandle = self.PlayerDetailModule:RegisterCharacterOverrideApplyDelegate(self, self.OnCharacterOverrideApply)
    self.OnCharacterSkinChangedHandle = self.PlayerDetailModule:RegisterCharacterSkinChangedDelegate(self, self.OnCharacterSkinChanged)
  else
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2 : PlayerDetailModule is nil")
  end
  self.ReactorSystem = self.ParentSubModule.SubSystems.ReactorSystem
  if self.ReactorSystem then
    self.ReactorSystem:RegisterOnReactorActiveChange(self, self.OnReactorActiveChange)
  end
  self.bIsWantedPoster = _SP.ModuleManager.CurrentModule and _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.WantedPoster
  self.WantedPosterGemSystemModule = nil
  self.WantedPosterGameplayModule = nil
  self.MaxGemNumList = {}
  self.MaxGemNumListLoaded = false
  self.OnTmpTeamGemDataChangeHandle = nil
  if self.bIsWantedPoster then
    self.WantedPosterGemSystemModule = self:GetOtherSubModule("WantedPosterGemSystem")
    self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
    if self.PlayerDetailModule then
      self.OnTmpTeamGemDataChangeHandle = self.PlayerDetailModule:RegisterOnTmpTeamGemDataChange(self, self.OnTmpTeamGemDataChange)
    end
  end
  self:InitHeadController()
  self:InitGemSlotController()
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
    if self.CharacterOperatorSystem then
      self.CharacterOperatorSystem.OnEventRoleChanged:Bind(self, self.OnChangeRoleCD)
      self.OnRoleChangedHandle = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnRoleChanged)
    else
      _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2 : CharacterOperatorSystem is nil")
    end
  else
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2 : RoleManagerModule is nil")
  end
  self.AttributeSystem = self.ParentSubModule.SubSystems.AttributeSystem
  if self.AttributeSystem then
    self.AttributeSystem.OnHpChange:Bind(self, self.OnHPChange)
    self.OnHPPercentChangedHandle = self.AttributeSystem.OnHPPercentChanged:Register(self, self.OnHPPercentChanged)
  else
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2 : AttributeSystem is nil")
  end
  self.RoleWeaponSystem = self.ParentSubModule.SubSystems.RoleWeapon
  if self.RoleWeaponSystem then
    self.RoleWeaponSystem.OnWeaponUltimateCD:Bind(self, self.OnWeaponUltimateCD)
    self.BindWeaponAdmisChangeID = self.RoleWeaponSystem:RegisterWeaponAdmisChange(self, self.UpdateAdmissionState)
  else
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2 : RoleWeaponSystem is nil")
  end
  self.GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  if not self.GameSettingSubModule then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2 : GameSettingSubModule is nil")
  end
  self.CharacterInfoSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RoleIndexToSlotIndexMap = {}
  self.RoleSlotList = {}
  self.CurSlotIndex = -1
  self.CanAdmis = false
  self.BannedList = {}
  self.Bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.SystemHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SwitchCharacter)
  if nil ~= self.SystemHandle then
    self.OnSwitchCharacterEnableHandle = self.SystemHandle:RegisterOnSystemFunctionEnable(self, self.OnSwitchCharacterEnable)
    self.OnSwitchCharacterDisableHandle = self.SystemHandle:RegisterOnSystemFunctionDisable(self, self.OnSwitchCharacterDisable)
  end
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RegisterAbsorbStateChangedEvent()
  _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:OnInitialize")
end

function c_UMG_MainHeadList_New_V2:OnUnInitialize()
  _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:OnUnInitialize")
  if self.TeamDataSystem then
    self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self.OnActiveTeamChangeHandle)
  end
  if self.AttributeSystem then
    self.AttributeSystem.OnHpChange:UnBind()
    self.AttributeSystem.OnHPPercentChanged:UnRegister(self.OnHPPercentChangedHandle)
  end
  if self.CharacterOperatorSystem then
    self.CharacterOperatorSystem.OnEventRoleChanged:UnBind()
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.OnRoleChangedHandle)
  end
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  if nil ~= self.SystemHandle then
    self.SystemHandle:UnRegisterOnSystemFunctionEnable(self.OnSwitchCharacterEnableHandle)
    self.SystemHandle:UnRegisterOnSystemFunctionDisable(self.OnSwitchCharacterDisableHandle)
    self.SystemHandle = nil
    self.OnSwitchCharacterEnableHandle = nil
    self.OnSwitchCharacterDisableHandle = nil
  end
  if self.Bindid_EnterState then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.Bindid_EnterState)
  end
  if self.RoleWeaponSystem then
    self.RoleWeaponSystem.OnWeaponUltimateCD:UnBind()
    if self.BindWeaponAdmisChangeID then
      self.RoleWeaponSystem:UnRegisterWeaponAdmisChange(self.BindWeaponAdmisChangeID)
      self.BindWeaponAdmisChangeID = nil
    end
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.PlayerDetailModule then
    self.PlayerDetailModule:UnRegisterOnTeamRoleCreated(self.BindTeamRoleCreatedID)
    self.BindTeamRoleCreatedID = nil
    if self.OnCharacterOverrideApplyHandle then
      self.PlayerDetailModule:UnRegisterCharacterOverrideApplyDelegate(self.OnCharacterOverrideApplyHandle)
      self.OnCharacterOverrideApplyHandle = nil
    end
  end
  if self.ReactorSystem then
    self.ReactorSystem:UnRegisterOnReactorActiveChange()
  end
  self:UnRegisterAbsorbStateChangedEvent()
  if self.OnTmpTeamGemDataChangeHandle and self.PlayerDetailModule then
    self.PlayerDetailModule:UnRegisterOnTmpTeamGemDataChange(self.OnTmpTeamGemDataChangeHandle)
    self.OnTmpTeamGemDataChangeHandle = nil
  end
  self:UnInitGemSlotController()
  self:OnUnInitHeadController()
end

function c_UMG_MainHeadList_New_V2:OnShow()
  _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:OnShow")
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if WorldState == UE.EWorldState.EWS_Fight then
    self.CanAdmis = true
  end
  self:OnUpdateReactorActive()
  self:SetRoleTeamData()
  self:RefreshAdmissionState()
end

function c_UMG_MainHeadList_New_V2:OnHidden()
  _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:OnHidden")
end

function c_UMG_MainHeadList_New_V2:InitHeadController()
  self:CreateRoleListAndMap()
  self.HeadControllerList = {}
  for i = 1, 4 do
    if not self.HeadControllerList[i] then
      local Widget = self.WidgetBP[table.concat({
        "HeadListItem0",
        i
      })]
      self.HeadControllerList[i] = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/Controller/Battle/lt_Common_MainHead").New(self, Widget, i)
    end
  end
end

function c_UMG_MainHeadList_New_V2:OnUnInitHeadController()
  if not self.HeadControllerList then
    return
  end
  for _, Controller in pairs(self.HeadControllerList) do
    Controller:OnDestroy()
  end
  self.HeadControllerList = nil
end

function c_UMG_MainHeadList_New_V2:CreateRoleListAndMap()
  self.RoleSlotList = {}
  self.RoleIndexToSlotIndexMap = {}
  local currentTeamList = {}
  if self.bIsWantedPoster then
    local WantedPosterID = self.WantedPosterGameplayModule and self.WantedPosterGameplayModule:GetWantedPosterID() or 0
    currentTeamList = self.PlayerDetailModule and self.PlayerDetailModule:GetCurrentCharacterTeamIDsConst_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, WantedPosterID) or {}
  else
    currentTeamList = self.PlayerDetailModule and self.PlayerDetailModule:GetCurrentTeamList() or {}
  end
  if not currentTeamList or 0 == _SP.SPUtil.CountTableNum(currentTeamList) then
    _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:CreateRoleListAndMap currentTeamList is nil")
    return
  end
  local RealIndex = 0
  for SlotIndex = 1, 4 do
    local RoleID = currentTeamList[SlotIndex]
    if RoleID and 0 ~= RoleID then
      RealIndex = RealIndex + 1
      self.RoleIndexToSlotIndexMap[RealIndex] = SlotIndex
      self.RoleSlotList[SlotIndex] = {RoleID, RealIndex}
    else
      self.RoleSlotList[SlotIndex] = {0, -1}
    end
  end
end

function c_UMG_MainHeadList_New_V2:SetRoleTeamData()
  self:CreateRoleListAndMap()
  self.CurSlotIndex = self:GetCurSlotIndex()
  for Index, HeadController in pairs(self.HeadControllerList) do
    local SlotInfo = self.RoleSlotList[Index]
    if SlotInfo then
      local RoleID = SlotInfo[1]
      local RealIndex = SlotInfo[2]
      local Isbanned = self.BannedList[Index]
      HeadController:SetRoleID(RoleID, RealIndex, Isbanned)
      HeadController:SetSelectedIndex(self.CurSlotIndex)
    end
  end
  if self.CharacterOperatorSystem then
    self:OnRoleChanged(self.CharacterOperatorSystem:GetCurRoleIndex())
  end
  self:CheckHPIncreaseEvent()
  self:RefreshWantedPosterGemData()
end

function c_UMG_MainHeadList_New_V2:OnSwitchCharacterEnable()
  self:OnSwitchCharacterChanged(false)
end

function c_UMG_MainHeadList_New_V2:OnSwitchCharacterDisable()
  self:OnSwitchCharacterChanged(true)
end

function c_UMG_MainHeadList_New_V2:OnSwitchCharacterChanged(bDisable)
end

function c_UMG_MainHeadList_New_V2:OnWeaponUltimateCD(curCD, maxCD, RoleIndex)
  local SlotIndex = self:GetCurSlotByRoleID(RoleIndex, "OnWeaponUltimateCD")
  if not SlotIndex then
    _SP.Logger.Log("c_UMG_MainHeadList_New_V2:OnWeaponUltimateCD SlotIndex is nil, RoleIndex %s", RoleIndex)
    return
  end
  local HeadController = self:GetHeadController(SlotIndex)
  if HeadController then
    HeadController:UpdateUltimateCD(curCD, maxCD)
  end
end

function c_UMG_MainHeadList_New_V2:OnUpdateReactorActive()
end

function c_UMG_MainHeadList_New_V2:OnReactorActiveChange(bReactive)
end

function c_UMG_MainHeadList_New_V2:IsValueMax(Value, MaxValue)
  return math.abs(Value - MaxValue) <= 1.0E-4
end

function c_UMG_MainHeadList_New_V2:RefreshAdmissionState()
  if not self.RoleWeaponSystem then
    return
  end
  local CanAdmis, canAdmisList = self.RoleWeaponSystem:GetCurCanAdmis()
  self:UpdateAdmissionState(CanAdmis, canAdmisList)
end

function c_UMG_MainHeadList_New_V2:UpdateAdmissionState(bcanAdmis, canAdmisList)
  if canAdmisList then
    self:UpdateAdmissionStateWantedPoster(bcanAdmis, canAdmisList)
  else
    self:UpdateAdmissionStateNormal(bcanAdmis)
  end
end

function c_UMG_MainHeadList_New_V2:UpdateAdmissionStateNormal(bcanAdmis)
  local CurSlotIndex = self:GetCurSlotIndex()
  local IsSingleRole = 1 == self:CountActiveRoleNum()
  local IsCanShow = false
  for _, SlotIndex in pairs(self.RoleIndexToSlotIndexMap) do
    local HeadController = self:GetHeadController(SlotIndex)
    local bShowChange = false
    if bcanAdmis then
      bShowChange = SlotIndex ~= CurSlotIndex or IsSingleRole
    end
    if HeadController then
      HeadController:UpdateImageChangeShow(bShowChange and IsCanShow)
    end
  end
end

function c_UMG_MainHeadList_New_V2:UpdateAdmissionStateWantedPoster(bcanAdmis, canAdmisList)
  local IsSingleRole = 1 == self:CountActiveRoleNum()
  local CurSlotIndex = self:GetCurSlotIndex()
  for RoleIndex, SlotIndex in pairs(self.RoleIndexToSlotIndexMap) do
    local HeadController = self:GetHeadController(SlotIndex)
    local bShowChange = false
    if bcanAdmis and canAdmisList[RoleIndex] then
      bShowChange = SlotIndex ~= CurSlotIndex or IsSingleRole
    end
    if HeadController then
      HeadController:UpdateImageChangeShow(bShowChange)
    end
  end
end

function c_UMG_MainHeadList_New_V2:OnChangeRoleCD(time, maxTime)
  for _, HeadController in pairs(self.HeadControllerList) do
    HeadController:UpdateChangeRoleCD(time, maxTime)
  end
end

function c_UMG_MainHeadList_New_V2:OnHPChange(RoleIndex, HP, MAXHP, LastHP)
  local SlotIndex = self:GetCurSlotByRoleID(RoleIndex, "OnHPChange")
  if not SlotIndex then
    _SP.Logger.Log("c_UMG_MainHeadList_New_V2:OnHPChange SlotIndex is nil, RoleIndex %s", RoleIndex)
    return
  end
  local HeadController = self:GetHeadController(SlotIndex)
  if HeadController then
    HeadController:UpdateHealth(HP, MAXHP, LastHP, false)
  end
end

function c_UMG_MainHeadList_New_V2:OnHPPercentChanged()
  self:CheckHPIncreaseEvent()
end

function c_UMG_MainHeadList_New_V2:CheckHPIncreaseEvent()
  if not self.bIsShow then
    return
  end
  local inst_id_list = self.PlayerDetailModule and self.PlayerDetailModule:GetCurrentTeamInstIDList()
  if type(inst_id_list) ~= "table" then
    return
  end
  if self.AttributeSystem then
    self.AttributeSystem:ClearHPPercentDiff()
  end
end

function c_UMG_MainHeadList_New_V2:OnRoleChanged(RoleIndex)
  if nil == RoleIndex then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2:OnRoleChanged RoleIndex is nil")
    return
  end
  local SlotIndex = self:GetCurSlotByRoleID(RoleIndex, "OnRoleChanged")
  if nil == SlotIndex then
    _SP.Logger.Log("c_UMG_MainHeadList_New_V2:OnRoleChanged SlotIndex is nil, RoleIndex: %s", RoleIndex)
    return
  end
  _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:OnRoleChanged SlotIndex: %s, CurSlotIndex: %s, RoleIndex: %s", SlotIndex, self.CurSlotIndex, RoleIndex)
  if self.CurSlotIndex and self.CurSlotIndex > 0 then
    local LastController = self:GetHeadController(self.CurSlotIndex)
    if LastController then
      LastController:SetSelectedIndex(SlotIndex)
    end
  end
  local CurController = self:GetHeadController(SlotIndex)
  if CurController then
    CurController:SetSelectedIndex(SlotIndex)
  end
  self.CurSlotIndex = SlotIndex
  self:RefreshAdmissionState()
end

function c_UMG_MainHeadList_New_V2:OnActiveTeamChange()
  self:SetRoleTeamData()
end

function c_UMG_MainHeadList_New_V2:OnTeamRoleCreated()
  self:SetRoleTeamData()
end

function c_UMG_MainHeadList_New_V2:OnCharacterOverrideApply()
  self:SetRoleTeamData()
end

function c_UMG_MainHeadList_New_V2:OnCharacterSkinChanged(inst_id, old_skin_id, new_skin_id)
  for Index, HeadController in pairs(self.HeadControllerList) do
    if HeadController.RoleID == inst_id then
      HeadController:UpdateHeadIcon()
    end
  end
end

function c_UMG_MainHeadList_New_V2:OnClickedHeadItem(SlotIndex)
  if not self.CharacterOperatorSystem then
    _SP.Logger.LogError("c_UMG_MainHeadList_New_V2 : CharacterOperatorSystem is nil")
    return
  end
  local CurRoleSlot = self.RoleSlotList[SlotIndex]
  if CurRoleSlot then
    self.CharacterOperatorSystem:ChangeCharacterByShortcut(SlotIndex)
  end
end

function c_UMG_MainHeadList_New_V2:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(fromState.EWS, toState.EWS)
end

function c_UMG_MainHeadList_New_V2:ShowByWorldState(FromWorldState, WorldState)
  local showAdmission = {
    [UE.EWorldState.EWS_Fight] = 1,
    [UE.EWorldState.EWS_PostFight] = 1
  }
  local CanAdmis = 1 == showAdmission[WorldState]
  if self.CanAdmis ~= CanAdmis then
    self.CanAdmis = CanAdmis
    self:OnUpdateReactorActive()
    for i = 1, 4 do
      local HeadController = self.HeadControllerList and self.HeadControllerList[i] or nil
      if HeadController then
        HeadController:UpdateOverlayChangeShow()
        HeadController:SetEmptyRenderOpacity(CanAdmis)
        HeadController:UpdateUltimateVisbility(CanAdmis)
      end
    end
  end
  self:RefreshWantedPosterGemData()
end

function c_UMG_MainHeadList_New_V2:RefreshBindKeyState()
  if not self.GameSettingSubModule then
    _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:RefreshBindKeyState GameSettingSubModule is nil")
    return
  end
  for i = 1, 4 do
    local HeadController = self.HeadControllerList[i]
    if HeadController then
      HeadController:UpdateKeySetting()
    end
  end
end

function c_UMG_MainHeadList_New_V2:ShowHeadListByBannedList(BannedList)
  self.BannedList = BannedList or {}
  self:SetRoleTeamData()
end

function c_UMG_MainHeadList_New_V2:CountActiveRoleNum()
  if not self.CharacterInfoSystem then
    return 0
  end
  local ActiveRoleNum = 0
  local Len = #self.RoleSlotList
  for i = 1, Len do
    local bHas, curHealth, maxHealth = self.CharacterInfoSystem:GetCharacterHealthInfo(i - 1)
    if bHas and curHealth and curHealth >= 1 then
      ActiveRoleNum = ActiveRoleNum + 1
    end
  end
  return ActiveRoleNum
end

function c_UMG_MainHeadList_New_V2:GetCurSlotIndex()
  local RoleIndex = self.CharacterOperatorSystem and self.CharacterOperatorSystem:GetCurRoleIndex()
  return self:GetCurSlotByRoleID(RoleIndex, "GetCurSlotIndex")
end

function c_UMG_MainHeadList_New_V2:GetCurSlotByRoleID(RoleIndex, Source)
  local SlotIndex = self.RoleIndexToSlotIndexMap[RoleIndex]
  if not SlotIndex then
    if self.TeamDataSystem then
      local CurTeamIndex = self.TeamDataSystem:GetCurTeamID()
      SlotIndex = self.TeamDataSystem:GetCharacterIndexToSlot(CurTeamIndex, RoleIndex)
    else
      SlotIndex = self.RoleIndexToSlotIndexMap[1]
    end
  end
  return SlotIndex
end

function c_UMG_MainHeadList_New_V2:GetHeadController(SlotIndex)
  local HeadController = self.HeadControllerList[SlotIndex]
  if not HeadController then
    _SP.Logger.LogError("c_UMG_MainHeadList_New_V2:GetHeadController HeadController is nil, SlotIndex: %s", SlotIndex)
    return
  end
  return HeadController
end

function c_UMG_MainHeadList_New_V2:RegisterAbsorbStateChangedEvent()
  local FocusModule = self:GetOtherSubModule("FocusSubModule")
  if FocusModule then
    self.OnAbsorbStateChangeHandle = FocusModule:RegisterOnAbsorbStateChanged(self, self.OnAbsorbStateChanged)
    self.OnCaptureStateChangedHandle = FocusModule:RegisterOnCaptureStateChanged(self, self.OnCaptureStateChanged)
  end
  local SubModule_InputHubSystem = self:GetOtherSubModule("InputSystem")
  if not SubModule_InputHubSystem then
    return
  end
  self.Handle_InputStateChanged = SubModule_InputHubSystem:RegisterOnInputStateChanged(self, self.OnInputStateChanged)
end

function c_UMG_MainHeadList_New_V2:UnRegisterAbsorbStateChangedEvent()
  local FocusModule = self:GetOtherSubModule("FocusSubModule")
  if FocusModule then
    if self.OnAbsorbStateChangeHandle then
      FocusModule:UnRegisterOnAbsorbStateChanged(self.OnAbsorbStateChangeHandle)
      self.OnAbsorbStateChangeHandle = nil
    end
    if self.OnCaptureStateChangedHandle then
      FocusModule:UnRegisterOnCaptureStateChanged(self.OnCaptureStateChangedHandle)
      self.OnCaptureStateChangedHandle = nil
    end
  end
  local SubModule_InputHubSystem = self:GetOtherSubModule("InputSystem")
  if nil ~= self.Handle_InputStateChanged and nil ~= SubModule_InputHubSystem then
    SubModule_InputHubSystem:UnRegisterOnInputStateChanged(self.Handle_InputStateChanged)
    self.Handle_InputStateChanged = nil
  end
end

function c_UMG_MainHeadList_New_V2:OnAbsorbStateChanged(bInAbsorbState)
  local IsGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:OnAbsorbStateChanged bInAbsorbState: %s, IsGamepad: %s", tostring(bInAbsorbState), tostring(IsGamepad))
  for i = 1, 4 do
    local HeadController = self.HeadControllerList[i]
    if HeadController then
      if bInAbsorbState and IsGamepad then
        HeadController:HideInputKey()
      else
        HeadController:ShowInputKey()
      end
    end
  end
end

function c_UMG_MainHeadList_New_V2:OnCaptureStateChanged(bInCaptureState)
  local IsGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:OnCaptureStateChanged bInCaptureState: %s, IsGamepad: %s", tostring(bInCaptureState), tostring(IsGamepad))
  for i = 1, 4 do
    local HeadController = self.HeadControllerList[i]
    if HeadController then
      if bInCaptureState and IsGamepad then
        HeadController:HideInputKey()
      else
        HeadController:ShowInputKey()
      end
    end
  end
end

function c_UMG_MainHeadList_New_V2:OnInputStateChanged(InputType)
  _SP.Logger.LogFormat("c_UMG_MainHeadList_New_V2:OnInputStateChanged InputType: %s", tostring(InputType))
  self:RefreshBindKeyState()
end

function c_UMG_MainHeadList_New_V2:InitGemSlotController()
  self.GemSlotControllerList = {}
  self.GemSlotWidgetList = {}
  if not self.bIsWantedPoster then
    return
  end
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if not PlatformUIModule then
    return
  end
  local GemSlotContainer = self.WidgetBP and self.WidgetBP.ActivatorItem
  for SlotIndex = 1, 4 do
    local SlotControllerList = {}
    local SlotWidgetList = {}
    for GemIndex = 1, 3 do
      local GemWidget = GemSlotContainer and GemSlotContainer["ActivatorItem_0" .. SlotIndex .. "_0" .. GemIndex]
      if GemWidget then
        local GemSlotController = PlatformUIModule:GetWidgetController("UMG_WP_HilbertActivatorItem", GemWidget)
        if GemSlotController then
          GemSlotController:SetIsMainCharacter(1 == SlotIndex)
          GemSlotController:BindClickedEvent(self, self.OnGemSlotClicked)
          SlotControllerList[GemIndex] = GemSlotController
          SlotWidgetList[GemIndex] = GemWidget
        end
      end
    end
    self.GemSlotControllerList[SlotIndex] = SlotControllerList
    self.GemSlotWidgetList[SlotIndex] = SlotWidgetList
  end
end

function c_UMG_MainHeadList_New_V2:UnInitGemSlotController()
  if not self.GemSlotControllerList then
    return
  end
  for _, SlotControllerList in pairs(self.GemSlotControllerList) do
    for _, GemSlotController in pairs(SlotControllerList) do
      if GemSlotController then
        GemSlotController:UnBindClickedEvent()
        GemSlotController:Release()
      end
    end
  end
  self.GemSlotControllerList = nil
  self.GemSlotWidgetList = nil
end

function c_UMG_MainHeadList_New_V2:RefreshWantedPosterGemData()
  if not self.bIsWantedPoster then
    return
  end
  if not self.MaxGemNumListLoaded then
    self.MaxGemNumListLoaded = true
    if self.WantedPosterGameplayModule then
      local WantedPosterID = self.WantedPosterGameplayModule:GetWantedPosterID() or 0
      if WantedPosterID > 0 then
        local Data = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, WantedPosterID)
        if Data and Data.WantedPosterID then
          local teamData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, Data.WantedPosterID)
          if teamData and teamData.GemLimit then
            self.MaxGemNumList = teamData.GemLimit
          end
        end
      end
    end
  end
  local bShowGem = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal
  local GemSlotContainer = self.WidgetBP and self.WidgetBP.ActivatorItem
  if GemSlotContainer then
    GemSlotContainer:SetVisibility(bShowGem and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  local TeamGemData = self.WantedPosterGemSystemModule and self.WantedPosterGemSystemModule:GetTmpTeamGemData_WantedPoster()
  for SlotIndex = 1, 4 do
    local HeadListItemWidget = self.WidgetBP and self.WidgetBP["HeadListItem0" .. SlotIndex]
    if HeadListItemWidget then
      if HeadListItemWidget.UMG_InputPrompt then
        HeadListItemWidget.UMG_InputPrompt:SetVisibility(bShowGem and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      end
      if HeadListItemWidget.HealthBar then
        HeadListItemWidget.HealthBar:SetVisibility(bShowGem and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    local GemData = TeamGemData and TeamGemData[SlotIndex] or nil
    local MaxGemNum = self.MaxGemNumList and self.MaxGemNumList[SlotIndex] or 0
    local SlotControllerList = self.GemSlotControllerList and self.GemSlotControllerList[SlotIndex]
    local SlotWidgetList = self.GemSlotWidgetList and self.GemSlotWidgetList[SlotIndex]
    for GemIndex = 1, 3 do
      local GemSlotController = SlotControllerList and SlotControllerList[GemIndex]
      if GemSlotController then
        local GemWidget = SlotWidgetList and SlotWidgetList[GemIndex]
        if GemIndex <= MaxGemNum then
          if GemWidget then
            GemWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          end
          local GemID
          if GemData and GemData[GemIndex] and GemData[GemIndex].GemID and GemData[GemIndex].GemID > 0 then
            GemID = GemData[GemIndex].GemID
          end
          GemSlotController:SetGemID(GemID)
        else
          if GemWidget then
            GemWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
          end
          GemSlotController:SetGemID(nil)
        end
      end
    end
  end
end

function c_UMG_MainHeadList_New_V2:OnTmpTeamGemDataChange()
  self:RefreshWantedPosterGemData()
end

function c_UMG_MainHeadList_New_V2:OnGemSlotClicked()
  _SP.SystemFunctionController:SwitchMutexGroup("HilbertActivatorBagUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {BagType = 1}, false)
end

function c_UMG_MainHeadList_New_V2:FindMobileHeadBySlotIndex(SlotIndex)
  return self.WidgetBP and self.WidgetBP["HeadBtn0" .. SlotIndex] or nil
end

function c_UMG_MainHeadList_New_V2:FindPCHeadBySlotIndex(SlotIndex)
  return self.WidgetBP and self.WidgetBP["Overlay_Head0" .. SlotIndex] or nil
end

function c_UMG_MainHeadList_New_V2:AddBarWidget(Widget, TeamIndex)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2:AddBarWidget Widget is nil")
    return
  end
  local HeadItem = self.WidgetBP["HeadListItem0" .. TeamIndex]
  if not HeadItem then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2:AddBarWidget HeadItem is nil, TeamIndex: %s", tostring(TeamIndex))
  end
  local SkillContainer = HeadItem["Overlay_Skill_0" .. TeamIndex] or nil
  if not SkillContainer then
    _SP.Logger.LogWarn("c_UMG_MainHeadList_New_V2:AddBarWidget SkillContainer is nil, TeamIndex: %s", tostring(TeamIndex))
    return
  end
  SkillContainer:AddChild(Widget)
end

return c_UMG_MainHeadList_New_V2
