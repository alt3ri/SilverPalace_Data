local s_CSM_P_RevivePopupSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_RevivePopupSystem:OnConstruct(waitingList)
end

function s_CSM_P_RevivePopupSystem:OnInitialize(waitingList)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if Controller then
    self.SystemFunctionControllerHandle = Controller:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.PopupReviveTips)
    self.SystemFunctionControllerHandle:RegisterOnSystemFunctionActive(self, self.OnShowReviveTips)
    self.SystemFunctionControllerHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  self.isTickTime = false
  self.curTimeEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.curTimeTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.curTimeTimer:Bind(self, self.OnTickCurTime)
end

function s_CSM_P_RevivePopupSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_RevivePopupSystem:RegisterItemCDChanged(lua_object, callback, ...)
  return self.curTimeEvent:Register(lua_object, callback, ...)
end

function s_CSM_P_RevivePopupSystem:UnRegisterItemCDChanged(bindID)
  return self.curTimeEvent:UnRegister(bindID)
end

function s_CSM_P_RevivePopupSystem:OnActive()
end

function s_CSM_P_RevivePopupSystem:OnClear(waitingList)
end

function s_CSM_P_RevivePopupSystem:OnTickCurTime()
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogError("c_UMG_StaminaCurrency_Mobile : OnShowCurStaminaTime : IsServerTimeValid is nil")
    return
  end
  local nowTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  self.curTimeEvent:Broadcast(nowTime)
end

function s_CSM_P_RevivePopupSystem:OnCoreTick(DeltaTime)
  if self.isTickTime and self.curTimeTimer then
    self.curTimeTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_P_RevivePopupSystem:OnGetCurTime()
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogError("c_UMG_StaminaCurrency_Mobile : OnShowCurStaminaTime : IsServerTimeValid is nil")
    return
  end
  local nowTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  return nowTime
end

function s_CSM_P_RevivePopupSystem:OnSetIsTickTime(bool)
  self.isTickTime = bool
  if self.curTimeTimer then
    if self.isTickTime then
      self.curTimeTimer:Start(true, 1)
    else
      self.curTimeTimer:Reset()
    end
  end
end

function s_CSM_P_RevivePopupSystem:OnNeedOpenReviveWidget(Index)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_P_RevivePopupSystem:OnNeedOpenReviveWidget PlayerDetailDataModule is nil")
    return
  end
  local teamList = self.PlayerDetailDataModule:GetCurrentTeamInstIDList()
  local characterID = teamList[Index]
  local TeamData = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not TeamData then
    _SP.Logger.LogError("s_CSM_RoleManager_CharacterOperator:ChangeCharacterByShortcut TeamDataSystem is nil")
    return
  end
  local CharacterIndex = TeamData:GetCurrentCharacterSlotToIndex(Index)
  if 0 ~= characterID then
    local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    if not CharacterInfo then
      _SP.Logger.LogWarn(string.format("c_UMG_BagConsumeItemPop:OnCacheRoleInfo CharacterInfo is nil"))
      return
    end
    local bHas, curHealth, maxHealth = CharacterInfo:GetCharacterHealthInfo(CharacterIndex - 1)
    if bHas and curHealth <= 0 then
      local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
      if WorldState == UE.EWorldState.EWS_Normal then
        self:OnShowReviveTipsWidget(characterID)
      elseif WorldState == UE.EWorldState.EWS_PreFight or WorldState == UE.EWorldState.EWS_Fight or WorldState == UE.EWorldState.EWS_PostFight then
        self:GetOtherSubModule("Popup"):ShowToastWidgetByID(1010700123)
      end
    end
  end
end

function s_CSM_P_RevivePopupSystem:OnSystemFunctionDeActive()
  self.ParentSubModule:GetViewModel():CloseWidget("UMG_Popup_ReviveTips")
end

function s_CSM_P_RevivePopupSystem:OnShowReviveTipsWidget(CharacterID)
  local reviveItemList = self.PlayerDetailDataModule:GetReviveItemList()
  if not reviveItemList or _SP.SPUtil.CountTableNum(reviveItemList) <= 0 then
    self:GetOtherSubModule("Popup"):ShowToastWidgetByID(1010700124)
    return
  end
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if Controller then
    Controller:SwitchDependentGroup("PopupReviveTips", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "PopupReviveTips", CharacterID)
  else
    self:OnShowReviveTips(CharacterID)
  end
end

function s_CSM_P_RevivePopupSystem:OnShowReviveTips(CharacterID)
  local viewModel = self.ParentSubModule:GetViewModel()
  local popupDialogWidget = viewModel:GetWidgetLuaObject("UMG_Popup_ReviveTips")
  popupDialogWidget:OnSetCharacterID(CharacterID)
  viewModel:OpenWidget("UMG_Popup_ReviveTips")
  _SP.AudioUtil.PlayAudioAt2DSync(14029)
end

function s_CSM_P_RevivePopupSystem:OnUnInitialize()
  if self.SystemFunctionControllerHandle ~= nil then
    self.SystemFunctionControllerHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionControllerHandle:UnRegisterOnSystemFunctionDeActive()
  end
end

return s_CSM_P_RevivePopupSystem
